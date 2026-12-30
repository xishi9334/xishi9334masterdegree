"""Build or reopen the Figure 11 curve replay in Simcenter Amesim."""

import csv
import json
import os
import sys
from pathlib import Path

import ame_apy as api


MODEL = "Hao2024_Fig11_Kinematics"
SIGNAL_LIBRARY = "$AME/libsig/submodels"
CASES = ("before", "after")


def build_branch(case, y):
    table = "speed_" + case
    distance = "distance_" + case
    sink = "sink_" + case
    api.AMEAddComponent("dynamic_time_table", table, (60, y))
    api.AMEAddComponent("integrator", distance, (210, y))
    api.AMEAddComponent("signalsink", sink, (360, y))
    for alias, submodel in [(table, "SIGUDA01"), (distance, "INT0"), (sink, "SSINK")]:
        api.AMEChangeSubmodel(alias, submodel, SIGNAL_LIBRARY)
    api.AMEConnectTwoPorts(table, 0, distance, 1)
    api.AMEConnectTwoPorts(distance, 0, sink, 0)
    api.AMESetParameterValue(f"filename@{table}", f"velocity_{case}.data")
    api.AMESetParameterValue(f"lmode@{table}", "2")
    api.AMESetParameterValue(f"output@{distance}", "0")


def export_results(folder, metrics):
    traces = {
        case: api.AMEGetVariableValues(f"output@distance_{case}")
        for case in CASES
    }
    for case, series in traces.items():
        if len(series) < 100 or abs(series[0][0]) > 1e-8 or abs(series[-1][0] - 4) > 1e-8:
            raise ValueError(f"Unexpected {case} time series: {len(series)} samples")
        expected = metrics["digitized_figure_11"][case]["stop_distance_m"]
        if abs(series[-1][1] - expected) > 0.01:
            raise ValueError(f"{case}: expected {expected}, Amesim returned {series[-1][1]}")
    before, after = (traces[case] for case in CASES)
    if len(before) != len(after) or any(abs(b[0] - a[0]) > 1e-8 for b, a in zip(before, after)):
        raise ValueError("Amesim traces use different time grids")
    destination = folder / "amesim_distance.csv"
    with destination.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(("time_s", "distance_before_m", "distance_after_m"))
        writer.writerows((b[0], b[1], a[1]) for b, a in zip(before, after))
    metrics["amesim"] = {
        case: {"sample_count": len(traces[case]), "stop_distance_m": traces[case][-1][1]}
        for case in CASES
    }
    payload = json.dumps(metrics, indent=2) + "\n"
    (folder / "metrics.json").write_text(payload, encoding="utf-8")
    print(payload, end="")


def main():
    folder = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent
    metrics = json.loads((folder / "metrics.json").read_text(encoding="utf-8"))
    os.chdir(folder)
    model_path = folder / (MODEL + ".ame")
    api.AMEInitAPI(False)
    opened = False
    try:
        if model_path.exists():
            api.AMEOpenAmeFile(str(model_path))
            opened = True
        else:
            api.AMECreateCircuit(MODEL)
            opened = True
            build_branch("before", 80)
            build_branch("after", 190)
        api.AMESetRunParameter("stop_time_s", "4")
        api.AMESetRunParameter("interval_s", "0.01")
        api.AMEGenerateCode()
        api.AMERunSimulation()
        export_results(folder, metrics)
        api.AMESaveCircuit()
    finally:
        try:
            if opened:
                api.AMECloseCircuit(False)
        finally:
            api.AMECloseAPI()


if __name__ == "__main__":
    main()
