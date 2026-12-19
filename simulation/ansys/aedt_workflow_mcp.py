"""Local, structured MCP tools for Ansys Electronics Desktop and Maxwell 3D."""

import argparse
import asyncio
from concurrent.futures import ThreadPoolExecutor
from contextlib import asynccontextmanager, redirect_stdout
from functools import wraps
from importlib.metadata import PackageNotFoundError, version
import json
import logging
import math
import os
from pathlib import Path
import socket
import sys
from tempfile import TemporaryDirectory
from typing import Annotated, Literal

from pydantic import Field, StringConstraints


HOST = "127.0.0.1"
DEFAULT_VERSION = "2024.2"
DEFAULT_PORT = 50051
LOG = logging.getLogger(__name__)

Identifier = Annotated[str, Field(pattern=r"^[A-Za-z][A-Za-z0-9_]{0,63}$")]
Port = Annotated[int, Field(ge=1, le=65535)]
Finite = Annotated[float, Field(allow_inf_nan=False)]
Positive = Annotated[float, Field(gt=0, allow_inf_nan=False)]
Expression = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=240)]
Dimension = Expression | Finite
Vector = tuple[Dimension, Dimension, Dimension]
Point = tuple[Finite, Finite, Finite]
SamplePoints = Annotated[list[Point], Field(min_length=1, max_length=10000)]
Padding = Annotated[float, Field(ge=0, allow_inf_nan=False)]
DesignType = Literal["Maxwell 3D", "HFSS"]
SolutionType = Literal["Magnetostatic", "EddyCurrent", "Transient", "DrivenModal"]


def check_port(port):
    try:
        with socket.create_connection((HOST, port), timeout=1):
            return {"reachable": True}
    except OSError as error:
        return {"reachable": False, "error_code": getattr(error, "winerror", None) or error.errno,
                "error": str(error)}


def check_loopback():
    try:
        with socket.socket() as listener, socket.socket() as client:
            listener.settimeout(1)
            client.settimeout(1)
            listener.bind((HOST, 0))
            listener.listen(1)
            client.connect(listener.getsockname())
            connection, _ = listener.accept()
            connection.close()
        return {"available": True}
    except OSError as error:
        return {"available": False, "error_code": getattr(error, "winerror", None) or error.errno,
                "error": str(error)}


def diagnose(aedt_version, port):
    root = os.environ.get("ANSYSEM_ROOT" + aedt_version[2:].replace(".", ""))
    executable = Path(root) / "ansysedt.exe" if root else None
    packages = {}
    for package in ("pyaedt", "fastmcp", "pydantic"):
        try:
            packages[package] = version(package)
        except PackageNotFoundError:
            packages[package] = None
    return {
        "python": sys.version.split()[0], "packages": packages, "version": aedt_version,
        "environment_executable": str(executable) if executable else None,
        "environment_executable_found": bool(executable and executable.is_file()),
        "host": HOST, "port": port, "endpoint": check_port(port), "event_loop_socket": check_loopback(),
    }


def load_pyaedt():
    os.environ.setdefault("PYAEDT_USE_PRE_GRPC_ARGS", "True")
    with redirect_stdout(sys.stderr):
        from ansys.aedt.core import Desktop, get_pyaedt_app, settings
        from ansys.aedt.core.generic.general_methods import active_sessions

    settings.enable_screen_logs = False
    settings.grpc_secure_mode = False
    settings.grpc_local = True
    settings.grpc_listen_all = False

    def attach(aedt_version, port, non_graphical, student_version):
        sessions = active_sessions(version=aedt_version, student_version=student_version)
        candidates = [pid for pid, session_port in sessions.items() if session_port == port]
        if len(candidates) != 1:
            raise RuntimeError(f"Port {port} does not identify one running AEDT {aedt_version} process. "
                               "Start the matching AEDT release with -grpcsrv and check the edition.")
        desktop = Desktop(version=aedt_version, machine=HOST, port=port, new_desktop=False,
                          close_on_exit=False, non_graphical=non_graphical, student_version=student_version)
        try:
            actual_pid = desktop.odesktop.GetProcessID()
            actual_version = str(desktop.odesktop.GetVersion())
            if actual_pid != candidates[0] or actual_version.split(".")[:2] != aedt_version.split("."):
                raise RuntimeError(f"AEDT returned an unexpected session: PID {actual_pid}, version {actual_version}.")
        except Exception:
            desktop.release_desktop(close_projects=False, close_on_exit=False)
            raise
        return desktop

    return attach, get_pyaedt_app


def require_file(path):
    if not path.is_file() or not path.stat().st_size:
        raise RuntimeError(f"AEDT did not produce a nonempty file at {path}.")
    return {"file": str(path), "bytes": path.stat().st_size}


def verify_field_points(path, requested):
    """Check SI coordinates before publishing the staged vector field."""
    count = 0
    with path.open(encoding="utf-8-sig") as stream:
        for line in stream:
            line = line.strip()
            if not line or line.startswith(("Vector data", "#", "Unit=")):
                continue
            try:
                row = tuple(map(float, line.split()))
            except ValueError as exc:
                raise RuntimeError(f"Invalid field data at sample {count + 1}.") from exc
            if len(row) != 6 or not all(map(math.isfinite, row)):
                raise RuntimeError(f"Expected XYZ and a finite vector at sample {count + 1}.")
            if count >= len(requested) or not all(
                math.isclose(a, b, rel_tol=1e-9, abs_tol=1e-15)
                for a, b in zip(row[:3], requested[count])
            ):
                raise RuntimeError(f"Unexpected field coordinates at sample {count + 1}: {row[:3]} m.")
            count += 1
    if count != len(requested):
        raise RuntimeError(f"Expected {len(requested)} field samples, received {count}.")


class AedtWorkflow:
    def __init__(self, workspace, aedt_version, default_port, attach, application):
        self.workspace = Path(workspace).resolve()
        self.version = aedt_version
        self.default_port = default_port
        self.attach = attach
        self.application = application
        self.desktop = None
        self.port = None
        self.managed_projects = {}

    def _native(self):
        if self.desktop is None:
            raise RuntimeError("Connect to AEDT first with connect_aedt.")
        return self.desktop.odesktop

    def _path(self, relative_path, suffix):
        path = Path(relative_path)
        if path.anchor or ".." in path.parts or ":" in relative_path:
            raise ValueError("Supply a workspace-relative path without '..'.")
        target = (self.workspace / path).resolve()
        if not target.is_relative_to(self.workspace) or target.suffix.lower() != suffix:
            raise ValueError(f"Supply a {suffix} path within the workspace.")
        if target.is_reserved():
            raise ValueError("Reserved device names cannot be used as output paths.")
        return target

    def _project(self, name, writable=False):
        desktop = self._native()
        if name not in desktop.GetProjectList():
            raise ValueError(f"Project {name!r} is not open.")
        project = desktop.SetActiveProject(name)
        if not project or project.GetName() != name:
            raise RuntimeError(f"AEDT could not activate project {name!r}.")
        if writable:
            expected_path = self.managed_projects.get(name)
            folder = project.GetPath()
            actual_path = (Path(folder) / f"{name}.aedt").resolve() if folder else None
            if expected_path is None or actual_path != expected_path:
                raise ValueError("Use new_project or open_project in this MCP session before writing to the project.")
        return project

    @staticmethod
    def _design_names(project):
        return [entry.rsplit(";", 1)[-1] for entry in project.GetTopDesignList()]

    def _design(self, project, name):
        if name not in self._design_names(project):
            raise ValueError(f"Design {name!r} is not open in project {project.GetName()!r}.")
        design = project.SetActiveDesign(name)
        if not design or design.GetName().rsplit(";", 1)[-1] != name:
            raise RuntimeError(f"AEDT could not activate design {name!r}.")
        return design

    def _app(self, project, design, *, writable=False, maxwell_only=False):
        native = self._design(self._project(project, writable=writable), design)
        if maxwell_only and (native.GetDesignType(), native.GetSolutionType()) != ("Maxwell 3D", "Magnetostatic"):
            raise ValueError("This operation requires a Maxwell 3D Magnetostatic design.")
        app = self.application(project_name=project, design_name=design, desktop=self.desktop)
        if not app:
            raise RuntimeError(f"PyAEDT could not resolve the application for {design!r}.")
        return app

    def _error(self, message, project, design=""):
        try:
            errors = list(self._native().GetMessages(project, design, 2))[-5:]
        except Exception:
            LOG.debug("Could not read AEDT messages", exc_info=True)
            errors = []
        return RuntimeError("\n".join([message, *(str(error) for error in errors)]))

    def status(self) -> dict:
        """Read the connection status and the configured workspace."""
        return {"connected": self.desktop is not None, "version": self.version,
                "host": HOST, "port": self.port or self.default_port, "workspace": str(self.workspace),
                "managed_projects": sorted(self.managed_projects)}

    def connect_aedt(self, port: Port | None = None, non_graphical: bool = False,
                     student_version: bool = False) -> dict:
        """Attach to an existing local AEDT gRPC session on the specified port."""
        port = port if port is not None else self.default_port
        if self.desktop is not None:
            if port != self.port:
                raise RuntimeError("Disconnect before connecting to a different port.")
            self._native().GetVersion()
            return self.status()
        endpoint = check_port(port)
        if not endpoint["reachable"]:
            raise RuntimeError(f"Cannot reach AEDT at {HOST}:{port}. {endpoint['error']}")
        self.desktop = self.attach(self.version, port, non_graphical, student_version)
        self.port = port
        return self.status()

    def disconnect_aedt(self) -> dict:
        """Release the PyAEDT session and leave AEDT and its projects open."""
        if self.desktop is not None:
            if self.desktop.release_desktop(close_projects=False, close_on_exit=False) is False:
                raise RuntimeError("PyAEDT could not release the session.")
            self.desktop = None
            self.port = None
            self.managed_projects.clear()
        return self.status()

    def list_projects(self) -> list[str]:
        """List all open AEDT project names."""
        return list(self._native().GetProjectList())

    def list_designs(self, project: str) -> list[dict]:
        """List design names, products, and solution types in an open AEDT project."""
        native_project = self._project(project)
        active = native_project.GetActiveDesign()
        original_name = active.GetName().rsplit(";", 1)[-1] if active else None
        designs = []
        try:
            for name in self._design_names(native_project):
                design = self._design(native_project, name)
                designs.append({"name": name, "type": design.GetDesignType(), "solution": design.GetSolutionType()})
        finally:
            if original_name is not None:
                native_project.SetActiveDesign(original_name)
        return designs

    def new_project(self, name: Identifier) -> dict:
        """Create and save a new .aedt project without overwriting any existing file."""
        desktop = self._native()
        target = self._path(f"{name}.aedt", ".aedt")
        opened = set(desktop.GetProjectList())
        if target.exists() or name in opened:
            raise FileExistsError(f"Project or file {name!r} already exists.")
        target.parent.mkdir(parents=True, exist_ok=True)
        desktop.NewProject()
        new_names = set(desktop.GetProjectList()) - opened
        if len(new_names) != 1:
            raise RuntimeError("AEDT did not return exactly one new project.")
        native = self._project(new_names.pop())
        native.SaveAs(str(target), False)
        result = require_file(target)
        if native.GetName() != name:
            raise RuntimeError(f"AEDT saved the file but returned unexpected project name {native.GetName()!r}.")
        self.managed_projects[name] = target
        return {"project": name, **result}

    def open_project(self, relative_path: str) -> dict:
        """Open an existing workspace .aedt file and allow edits to that file in this session."""
        desktop = self._native()
        target = self._path(relative_path, ".aedt")
        result = require_file(target)
        name = target.stem
        if name not in desktop.GetProjectList():
            desktop.OpenProject(str(target))
        project = self._project(name)
        folder = project.GetPath()
        if not folder or (Path(folder) / f"{project.GetName()}.aedt").resolve() != target:
            raise RuntimeError(f"The open project {name!r} belongs to a different path.")
        self.managed_projects[name] = target
        return {"project": name, **result}

    def save_project(self, project: str) -> dict:
        """Save a project previously opened or created with this MCP."""
        self._project(project, writable=True).Save()
        return {"project": project, **require_file(self.managed_projects[project])}

    def create_design(self, project: str, name: Identifier, product: DesignType = "Maxwell 3D",
                      solution: SolutionType = "Magnetostatic") -> dict:
        """Insert a named Maxwell 3D or HFSS design and verify its type in AEDT."""
        if (product == "HFSS") != (solution == "DrivenModal"):
            raise ValueError("Use DrivenModal for HFSS and a Maxwell solution type for Maxwell 3D.")
        native = self._project(project, writable=True)
        if name in self._design_names(native):
            raise FileExistsError(f"Design {name!r} already exists.")
        try:
            native_solution = "HFSS Modal Network" if product == "HFSS" and self.version >= "2021.2" else solution
            native.InsertDesign(product, name, native_solution, "")
            design = self._design(native, name)
            actual = (design.GetDesignType(), design.GetSolutionType())
            valid_solutions = {native_solution, solution, "Modal"} if product == "HFSS" else {solution}
            if actual[0] != product or actual[1] not in valid_solutions:
                raise RuntimeError(f"AEDT returned design type and solution {actual!r}.")
        except Exception as error:
            raise self._error(f"InsertDesign failed for {product}/{solution}: {error}", project, name) from error
        return {"project": project, "design": name, "type": actual[0], "solution": actual[1]}

    def inspect_design(self, project: str, design: str) -> dict:
        """Read geometry, design variables, excitations, and analysis setups from a design."""
        app = self._app(project, design)
        modeler = app.modeler
        return {"project": project, "design": design, "type": app.design_type, "solution": app.solution_type,
                "model_units": modeler.model_units, "objects": list(modeler.object_names),
                "variables": {name: str(item.expression) for name, item in app.variable_manager.design_variables.items()},
                "excitations": list(app.excitation_names), "setups": list(app.setup_names),
                "solution_names": list(app.existing_analysis_sweeps)}

    def set_variable(self, project: str, design: str, name: Identifier, expression: Expression) -> dict:
        """Create or update a design variable using an AEDT expression such as 10mm."""
        app = self._app(project, design, writable=True)
        if not app.variable_manager.set_variable(name, expression=expression, overwrite=True):
            raise RuntimeError(f"AEDT could not set variable {name!r}.")
        return {"name": name, "expression": str(app.variable_manager[name].expression)}

    def create_box(self, project: str, design: str, name: Identifier, origin: Vector, size: Vector,
                   material: Expression = "vacuum") -> dict:
        """Create a named box with a library material. Numbers use the model length unit."""
        if any(isinstance(value, (int, float)) and value <= 0 for value in size):
            raise ValueError("Numeric box dimensions must be positive.")
        app = self._app(project, design, writable=True)
        self._check_object_name(app, name)
        obj = app.modeler.create_box(list(origin), list(size), name=name, material=material)
        return self._read_object(app, obj, name, material)

    def create_cylinder(self, project: str, design: str, name: Identifier, axis: Literal["X", "Y", "Z"],
                        origin: Vector, radius: Dimension, height: Dimension,
                        material: Expression = "vacuum") -> dict:
        """Create a named cylinder with a library material and an X, Y, or Z axis."""
        if any(isinstance(value, (int, float)) and value <= 0 for value in (radius, height)):
            raise ValueError("Numeric radius and height must be positive.")
        app = self._app(project, design, writable=True)
        self._check_object_name(app, name)
        obj = app.modeler.create_cylinder(axis, list(origin), radius, height, name=name, material=material)
        return self._read_object(app, obj, name, material)

    @staticmethod
    def _check_object_name(app, name):
        if app.modeler.does_object_exists(name):
            raise FileExistsError(f"Geometry {name!r} already exists.")

    @staticmethod
    def _read_object(app, obj, name, material=None):
        if not obj or obj.name != name or not app.modeler.does_object_exists(name):
            raise RuntimeError(f"AEDT did not create the requested geometry {name!r}.")
        actual = str(obj.material_name)
        if material is not None and actual.casefold() != material.casefold():
            raise RuntimeError(f"{name!r} was created with {actual!r} instead of {material!r}.")
        return {"object": name, "material": actual, "face_ids": [face.id for face in obj.faces]}

    def create_air_region(self, project: str, design: str,
                          padding_percent: tuple[Padding, Padding, Padding, Padding, Padding, Padding],
                          name: Identifier = "Region") -> dict:
        """Create the Maxwell air region. Padding order is +X, -X, +Y, -Y, +Z, -Z."""
        app = self._app(project, design, writable=True, maxwell_only=True)
        self._check_object_name(app, name)
        region = app.modeler.create_region(list(padding_percent), pad_type="Percentage Offset", name=name)
        return self._read_object(app, region, name)

    def assign_face_current(self, project: str, design: str, name: Identifier, object_name: str,
                            face_point: Vector, current: Dimension, outward: bool = False) -> dict:
        """Apply a Maxwell static face current. Select a face by a point on the named object.

        Numeric currents are in A. An AEDT expression such as 10A or Idrive is also accepted.
        """
        app = self._app(project, design, writable=True, maxwell_only=True)
        if name in app.excitation_names:
            raise FileExistsError(f"Excitation {name!r} already exists.")
        obj = app.modeler.get_object_from_name(object_name)
        if not obj:
            raise ValueError(f"Object {object_name!r} does not exist.")
        face_id = app.modeler.get_faceid_from_position(list(face_point), assignment=object_name)
        if face_id not in {face.id for face in obj.faces}:
            raise ValueError(f"No face of {object_name!r} matched the supplied point.")
        boundary = app.assign_current([face_id], amplitude=current, swap_direction=outward, name=name)
        if not boundary or boundary.name != name:
            raise self._error(f"Could not assign face current {name!r}.", project, design)
        return {"excitation": name, "object": object_name, "face_id": face_id, "outward": outward}

    def create_static_setup(self, project: str, design: str, name: Identifier = "Setup1",
                            maximum_passes: Annotated[int, Field(ge=2, le=50)] = 8,
                            percent_error: Positive = 1.0) -> dict:
        """Create a Maxwell Magnetostatic adaptive analysis setup."""
        app = self._app(project, design, writable=True, maxwell_only=True)
        if name in app.setup_names:
            raise FileExistsError(f"Setup {name!r} already exists.")
        setup = app.create_setup(name, MaximumPasses=maximum_passes, PercentError=percent_error)
        if not setup or name not in app.setup_names:
            raise self._error(f"Could not create analysis setup {name!r}.", project, design)
        return {"setup": name, "maximum_passes": setup.props["MaximumPasses"],
                "percent_error": setup.props["PercentError"]}

    def create_linear_sweep(self, project: str, design: str, name: Identifier, setup: Identifier,
                            variable: Identifier, start: Finite, stop: Finite, step: Positive) -> dict:
        """Create a linear Optimetrics sweep. Values use the chosen design variable's unit."""
        if stop <= start or step > stop - start:
            raise ValueError("Provide an increasing interval and a step no larger than its width.")
        app = self._app(project, design, writable=True, maxwell_only=True)
        if setup not in app.setup_names or variable not in app.variable_manager.design_variables:
            raise ValueError("Specify an existing analysis setup and independent design variable.")
        if variable not in app.variable_manager.independent_design_variables:
            raise ValueError("Optimetrics can only sweep an independent design variable.")
        if name in {item.name for item in app.parametrics.setups} or name in app.setup_names:
            raise FileExistsError(f"Setup {name!r} already exists.")
        sweep = app.parametrics.add(variable, start, stop, step, variation_type="LinearStep", solution=setup, name=name)
        if not sweep or sweep.name != name:
            raise self._error(f"Could not create parametric setup {name!r}.", project, design)
        return {"sweep": name, "analysis_setup": setup, "variable": variable,
                "unit": app.variable_manager[variable].units}

    def solve_setup(self, project: str, design: str, setup: str,
                    cores: Annotated[int, Field(ge=1, le=64)] = 1) -> dict:
        """Run a named analysis setup or Optimetrics sweep and wait for AEDT to finish."""
        app = self._app(project, design, writable=True)
        analysis = setup in app.setup_names
        if not analysis and setup not in {item.name for item in app.parametrics.setups}:
            raise ValueError(f"No analysis or Optimetrics setup named {setup!r} exists.")
        if not app.analyze_setup(setup, cores=cores, blocking=True):
            raise self._error(f"AEDT returned a solve failure for {setup!r}.", project, design)
        if analysis and not app.get_setup(setup).is_solved:
            raise self._error(f"AEDT returned from Analyze without readable results for {setup!r}.", project, design)
        return {"setup": setup, "kind": "analysis" if analysis else "parametric",
                "solve_returned_success": True, "nominal_solution_verified": analysis}

    def export_static_field(self, project: str, design: str, setup: str, relative_path: str,
                            sample_points_m: SamplePoints, quantity: Literal["B", "H"] = "B",
                            variations: dict[str, Expression] | None = None) -> dict:
        """Export B or H at XYZ sample points in metres to a new AEDT .fld file."""
        target = self._path(relative_path, ".fld")
        if target.exists():
            raise FileExistsError(f"Output {relative_path!r} already exists.")
        app = self._app(project, design, maxwell_only=True)
        if setup not in app.setup_names or not app.get_setup(setup).is_solved:
            raise ValueError(f"Setup {setup!r} has no verified solution.")
        solution = f"{setup} : LastAdaptive"
        if solution not in app.existing_analysis_sweeps:
            raise RuntimeError(f"AEDT did not expose {solution!r} as an available solution.")
        target.parent.mkdir(parents=True, exist_ok=True)
        # AEDT 2024 R2 interprets .pts numbers in model units even with a Unit=m header.
        from ansys.aedt.core.generic.constants import AEDT_UNITS
        unit = app.modeler.model_units
        scale = AEDT_UNITS["Length"].get("meter" if unit == "m" else unit)
        if not scale:
            raise ValueError(f"Unsupported AEDT model length unit: {unit!r}.")
        with TemporaryDirectory(prefix="aedt_export_", dir=target.parent) as staging:
            points_path = Path(staging) / "sample.pts"
            points = [" ".join(str(coordinate / scale) for coordinate in point) for point in sample_points_m]
            points_path.write_text("\n".join([f"Unit={unit}", *points, ""]), encoding="ascii")
            staged_result = Path(staging) / target.name
            if not app.post.export_field_file(quantity, solution=solution, variations=variations,
                                              output_file=str(staged_result), sample_points_file=str(points_path),
                                              export_in_si_system=True):
                raise self._error(f"Could not export field {quantity!r}.", project, design)
            require_file(staged_result)
            verify_field_points(staged_result, sample_points_m)
            if os.name == "nt":
                staged_result.rename(target)
            else:
                target.hardlink_to(staged_result)
        return {"quantity": quantity, "solution": solution, "sample_points": len(sample_points_m), **require_file(target)}


TOOL_NAMES = (
    "status", "connect_aedt", "disconnect_aedt", "list_projects", "list_designs", "new_project", "open_project",
    "save_project", "create_design", "inspect_design", "set_variable", "create_box", "create_cylinder",
    "create_air_region", "assign_face_current", "create_static_setup", "create_linear_sweep", "solve_setup",
    "export_static_field",
)


def create_server(workflow):
    from fastmcp import FastMCP

    worker = ThreadPoolExecutor(max_workers=1, thread_name_prefix="aedt")

    @asynccontextmanager
    async def lifespan(_server):
        try:
            yield
        finally:
            try:
                await asyncio.wrap_future(worker.submit(workflow.disconnect_aedt))
            finally:
                worker.shutdown(wait=True)

    server = FastMCP("AEDT Workflow MCP", version="0.1.0", lifespan=lifespan)

    def bind(method):
        @wraps(method)
        async def call(**arguments):
            return await asyncio.wrap_future(worker.submit(method, **arguments))
        return call

    for name in TOOL_NAMES:
        server.tool(bind(getattr(workflow, name)), name=name)
    return server


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", nargs="?", default="serve", choices=("serve", "doctor"))
    parser.add_argument("--workspace", type=Path, default=Path(__file__).resolve().parent / "workspace")
    parser.add_argument("--version", default=DEFAULT_VERSION, help="AEDT release, for example 2024.2")
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    args = parser.parse_args()
    if not 1 <= args.port <= 65535:
        parser.error("--port must be between 1 and 65535")
    if len(args.version) != 6 or not args.version[:4].isdigit() or args.version[4:] not in {".1", ".2"}:
        parser.error("--version must use YYYY.1 or YYYY.2")

    if args.mode == "doctor":
        print(json.dumps(diagnose(args.version, args.port), indent=2, ensure_ascii=False))
        return
    if sys.platform == "win32":
        loopback = check_loopback()
        if not loopback["available"]:
            raise SystemExit(f"MCP startup blocked by the Windows loopback socket: {loopback['error']}")
    os.environ.setdefault("FASTMCP_CHECK_FOR_UPDATES", "off")
    os.environ.setdefault("FASTMCP_SHOW_SERVER_BANNER", "false")
    attach, application = load_pyaedt()
    workflow = AedtWorkflow(args.workspace, args.version, args.port, attach, application)
    create_server(workflow).run(transport="stdio", show_banner=False)


if __name__ == "__main__":
    main()
