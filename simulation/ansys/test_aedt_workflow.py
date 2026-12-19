"""Offline checks for registered tool schemas and AEDT adapter behavior."""

from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

from aedt_workflow_mcp import AedtWorkflow, TOOL_NAMES, create_server, load_pyaedt


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name).resolve()
        self.attach = Mock()
        self.application = Mock()
        self.workflow = AedtWorkflow(self.root, "2024.1", 50051, self.attach, self.application)

    def test_real_fastmcp_tool_schemas(self):
        server = create_server(self.workflow)
        registered = {tool.name: tool for tool in server.local_provider._components.values()}
        self.assertEqual(set(registered), set(TOOL_NAMES))
        box = registered["create_box"].parameters
        self.assertEqual(set(box["required"]), {"project", "design", "name", "origin", "size"})
        self.assertEqual(box["properties"]["origin"]["minItems"], 3)
        export = registered["export_static_field"].parameters
        self.assertEqual(export["properties"]["sample_points_m"]["minItems"], 1)
        self.assertEqual(export["properties"]["sample_points_m"]["maxItems"], 10000)

    def test_installed_pyaedt_backend_imports(self):
        attach, get_app = load_pyaedt()
        self.assertTrue(callable(attach))
        self.assertTrue(callable(get_app))

    def test_port_error_prevents_attach(self):
        with patch("aedt_workflow_mcp.check_port", return_value={"reachable": False, "error": "test block"}):
            with self.assertRaisesRegex(RuntimeError, "test block"):
                self.workflow.connect_aedt()
        self.attach.assert_not_called()

    def test_attach_and_release_keep_aedt_open(self):
        self.attach.return_value.odesktop.GetVersion.return_value = "2024.1.0"
        with patch("aedt_workflow_mcp.check_port", return_value={"reachable": True}):
            self.assertTrue(self.workflow.connect_aedt()["connected"])
            self.assertTrue(self.workflow.connect_aedt()["connected"])
        self.attach.assert_called_once_with("2024.1", 50051, False, False)
        self.assertFalse(self.workflow.disconnect_aedt()["connected"])
        self.attach.return_value.release_desktop.assert_called_once_with(close_projects=False, close_on_exit=False)

    def test_workspace_paths_and_project_collision(self):
        owned = self.root / "owned.aedt"
        owned.write_bytes(b"existing")
        self.workflow.desktop = Mock()
        self.workflow.desktop.odesktop.GetProjectList.return_value = []
        with self.assertRaises(FileExistsError):
            self.workflow.new_project("owned")
        with self.assertRaises(ValueError):
            self.workflow.open_project("../owned.aedt")
        with self.assertRaises(ValueError):
            self.workflow.open_project(str(owned))
        self.workflow.desktop.odesktop.NewProject.assert_not_called()
        self.assertEqual(owned.read_bytes(), b"existing")

    def test_same_named_external_project_is_not_saved(self):
        self.workflow.desktop = Mock()
        native = self.workflow.desktop.odesktop
        native.GetProjectList.return_value = ["shared"]
        project = native.SetActiveProject.return_value
        project.GetName.return_value = "shared"
        project.GetPath.return_value = str(self.root / "outside_scope")
        self.workflow.managed_projects["shared"] = self.root / "shared.aedt"
        with self.assertRaisesRegex(ValueError, "before writing"):
            self.workflow.save_project("shared")
        project.Save.assert_not_called()

    def test_maxwell_insert_failure_reports_aedt_message(self):
        self.workflow.desktop = Mock()
        native = self.workflow.desktop.odesktop
        native.GetProjectList.return_value = ["managed"]
        native.GetMessages.return_value = ["test Maxwell license error"]
        project = native.SetActiveProject.return_value
        project.GetName.return_value = "managed"
        project.GetPath.return_value = str(self.root)
        project.GetTopDesignList.return_value = []
        self.workflow.managed_projects["managed"] = self.root / "managed.aedt"
        with self.assertRaisesRegex(RuntimeError, "test Maxwell license error"):
            self.workflow.create_design("managed", "Static")
        project.InsertDesign.assert_called_once_with("Maxwell 3D", "Static", "Magnetostatic", "")

    def test_current_targets_face_and_keeps_direction(self):
        app = self.application.return_value
        app.excitation_names = []
        app.modeler.get_object_from_name.return_value = SimpleNamespace(faces=[SimpleNamespace(id=42)])
        app.modeler.get_faceid_from_position.return_value = 42
        app.assign_current.return_value.name = "CurrentOut"
        with patch.object(self.workflow, "_app", return_value=app):
            result = self.workflow.assign_face_current("Project", "Static", "CurrentOut", "Copper",
                                                       ("0mm", "0mm", "20mm"), "Idrive", outward=True)
            app.modeler.get_faceid_from_position.return_value = 84
            with self.assertRaises(ValueError):
                self.workflow.assign_face_current("Project", "Static", "WrongFace", "Copper", (1, 2, 3), 1)
        self.assertEqual(result["face_id"], 42)
        app.assign_current.assert_called_once_with([42], amplitude="Idrive", swap_direction=True, name="CurrentOut")

    def test_export_converts_metres_and_preserves_existing_output(self):
        app = self.application.return_value
        app.setup_names = ["Setup1"]
        app.get_setup.return_value.is_solved = True
        app.existing_analysis_sweeps = ["Setup1 : LastAdaptive"]

        def export(quantity, **kwargs):
            self.assertEqual(quantity, "B")
            self.assertTrue(kwargs["export_in_si_system"])
            self.assertEqual(Path(kwargs["sample_points_file"]).read_text(), expected)
            Path(kwargs["output_file"]).write_bytes(data)
            return True

        app.post.export_field_file.side_effect = export
        with patch.object(self.workflow, "_app", return_value=app):
            data = b'Vector data "<Bx,By,Bz>"\n0.003 0.0 0.01 1e-4 2e-4 0\n'
            for unit, coords in [("mm", "3.0 0.0 10.0"), ("meter", "0.003 0.0 0.01"),
                                 ("cm", "0.3 0.0 1.0"), ("m", "0.003 0.0 0.01")]:
                app.modeler.model_units = unit
                expected = f"Unit={unit}\n{coords}\n"
                args = ("Project", "Static", "Setup1", f"{unit}.fld", [(0.003, 0.0, 0.01)])
                result = self.workflow.export_static_field(*args)
                with self.assertRaises(FileExistsError):
                    self.workflow.export_static_field(*args)
                self.assertEqual((self.root / f"{unit}.fld").read_bytes(), data)
            for data in [b"3e-6 0 1e-5 1 2 3", b"0.003 0 0.01 NaN 0 0", b"# empty"]:
                with self.assertRaises(RuntimeError):
                    self.workflow.export_static_field(*args[:3], "bad.fld", args[4])
                self.assertFalse((self.root / "bad.fld").exists())
            app.modeler.model_units = "unsupported"
            with self.assertRaises(ValueError):
                self.workflow.export_static_field(*args[:3], "bad.fld", args[4])
        self.assertEqual(result["sample_points"], 1)
        self.assertEqual(list(self.root.glob("aedt_export_*")), [])


if __name__ == "__main__":
    unittest.main()
