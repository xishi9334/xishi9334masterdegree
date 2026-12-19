"""Run one isolated Maxwell magnetostatic smoke test through the stdio MCP."""

import argparse
import asyncio
import os
from pathlib import Path
import sys
from uuid import uuid4

from fastmcp import Client
from fastmcp.client.transports import StdioTransport

from aedt_workflow_mcp import DEFAULT_PORT, DEFAULT_VERSION, check_loopback


async def run_smoke(args):
    local = Path(__file__).resolve().parent
    transport = StdioTransport(command=sys.executable, args=[
        "-B", "-u", str(local / "aedt_workflow_mcp.py"), "serve", "--workspace", str(args.workspace.resolve()),
        "--version", args.version, "--port", str(args.port),
    ], env={key: value for key, value in os.environ.items()
            if key.startswith(("ANSYSEM_ROOT", "ANSYSEMSV_ROOT", "AWP_ROOT"))
            or key in {"ANSYSLMD_LICENSE_FILE", "ANSYSLI_SERVERS"}})
    async with Client(transport, timeout=900, init_timeout=45) as client:
        async def call(tool, **params):
            response = await client.call_tool(tool, params)
            print(tool, response.data, flush=True)
            return response.data

        tools = await client.list_tools()
        print(f"MCP handshake succeeded. Discovered {len(tools)} tools.", flush=True)
        if args.protocol_only:
            await call("status")
            return

        await call("connect_aedt", port=args.port, non_graphical=args.non_graphical,
                   student_version=args.student_version)
        project = "McpStatic_" + uuid4().hex[:8]
        context = {"project": project, "design": "CopperConductor"}
        try:
            await call("new_project", name=project)
            await call("create_design", project=project, name=context["design"])
            await call("set_variable", **context, name="Idrive", expression="10A")
            await call("create_cylinder", **context, name="Conductor", axis="Z", origin=["0mm", "0mm", "0mm"],
                       radius="2mm", height="20mm", material="copper")
            await call("create_air_region", **context, padding_percent=[200, 200, 200, 200, 0, 0])
            await call("assign_face_current", **context, name="CurrentIn", object_name="Conductor",
                       face_point=["0mm", "0mm", "0mm"], current="Idrive")
            await call("assign_face_current", **context, name="CurrentOut", object_name="Conductor",
                       face_point=["0mm", "0mm", "20mm"], current="Idrive", outward=True)
            await call("create_static_setup", **context, maximum_passes=6, percent_error=2)
            await call("inspect_design", **context)
            await call("save_project", project=project)
            if args.model_only:
                return
            await call("solve_setup", **context, setup="Setup1")
            await call("save_project", project=project)
            await call("export_static_field", **context, setup="Setup1", relative_path=f"{project}_B.fld",
                       sample_points_m=[[0.003, 0.0, 0.010], [0.005, 0.0, 0.010], [0.007, 0.0, 0.010]])
        finally:
            await call("disconnect_aedt")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workspace", type=Path, default=Path(__file__).resolve().parent / "workspace")
    parser.add_argument("--version", default=DEFAULT_VERSION)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--non-graphical", action="store_true")
    parser.add_argument("--student-version", action="store_true")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--protocol-only", action="store_true")
    modes.add_argument("--model-only", action="store_true")
    args = parser.parse_args()
    if sys.platform == "win32":
        loopback = check_loopback()
        if not loopback["available"]:
            raise SystemExit(f"The Windows loopback socket blocked the smoke test: {loopback['error']}")
    asyncio.run(run_smoke(args))
