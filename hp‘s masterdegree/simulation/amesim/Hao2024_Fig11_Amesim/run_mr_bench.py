"""Build, solve and verify a low-energy MR brake bench in Simcenter Amesim."""

import csv
import json
import math
import os
import sys
from pathlib import Path

import ame_apy as api


LIBRARY = "$AME/libsig/submodels"
ASSUMPTIONS = {
    "mass_kg": 2.0,
    "initial_speed_mps": 1.0,
    "initial_excitation": 0.32,
    "fixed_excitation": 0.45,
    "viscous_coefficient_ns_per_m": 0.8,
    "zero_field_force_n": 0.2,
    "controllable_force_span_n": 3.0,
    "speed_regularization_mps": 0.002,
    "stop_threshold_mps": 0.01,
    "actuator_time_constant_s": 0.04,
    "reference_deceleration_mps2": 1.02,
    "pid_kp_s2_per_m": 0.65,
    "pid_ki_s_per_m": 3.0,
    "pid_kd_s3_per_m": 0.005,
    "pid_derivative_filter_s": 0.04,
    "run_duration_s": 2.5,
    "output_interval_s": 0.001,
}
SIGNALS = {
    "speed_mps": "output@speed",
    "distance_m": "output@distance",
    "brake_force_n": "output@mr_force",
    "deceleration_mps2": "output@deceleration",
    "excitation": "output@actuator",
}


def component(icon, submodel, alias, x, y, **params):
    api.AMEAddComponent(icon, alias, (x, y))
    api.AMEChangeSubmodel(alias, submodel, LIBRARY)
    for name, value in params.items():
        api.AMESetParameterValue(f"{name}@{alias}", str(value))


def connect(alias1, port1, alias2, port2):
    api.AMEConnectTwoPorts(alias1, port1, alias2, port2)


def build(has_pid):
    p = ASSUMPTIONS
    # FXY0 x is sled speed, and y is the bounded excitation state.
    force = (
        f"{p['viscous_coefficient_ns_per_m']}*x"
        f"+({p['zero_field_force_n']}+{p['controllable_force_span_n']}*y)"
        f"*x/sqrt(x*x+{p['speed_regularization_mps'] ** 2:.12g})"
    )
    component("firstorderlag", "LAG1", "actuator", 260, 120,
              tau=p["actuator_time_constant_s"], initMode=1, output=p["initial_excitation"])
    component("fofxy", "FXY0", "mr_force", 420, 120, fstr=force, disc=1)
    component("gain", "GA00", "deceleration", 565, 120, k=1 / p["mass_kg"])
    component("signreverse", "SGN10", "negate", 755, 120)
    component("integrator", "INT0", "speed", 910, 120, output=p["initial_speed_mps"])
    component("splitter2p", "SPLT0", "speed_split", 1050, 120)
    component("integrator", "INT0", "distance", 1190, 120)
    component("signalsink", "SSINK", "sink", 1310, 120)

    connect("actuator", 0, "mr_force", 0)
    connect("mr_force", 1, "deceleration", 1)
    connect("negate", 0, "speed", 1)
    connect("speed", 0, "speed_split", 2)
    connect("speed_split", 0, "distance", 1)
    connect("speed_split", 1, "mr_force", 2)
    connect("distance", 0, "sink", 0)

    if has_pid:
        component("constant", "CONS00", "target_deceleration", 15, 15,
                  k=p["reference_deceleration_mps2"])
        component("fofxy", "FXY0", "error", 115, 15, fstr="x-y", disc=1)
        component("pid", "PID001", "acceleration_pid", 260, 15,
                  Kp=p["pid_kp_s2_per_m"], Ki=p["pid_ki_s_per_m"],
                  Kd=p["pid_kd_s3_per_m"], tau=p["pid_derivative_filter_s"],
                  outlim=2, outmin=0, outmax=1, antiwind=3)
        component("splitter2p", "SPLT0", "acceleration_split", 660, 120)
        connect("target_deceleration", 0, "error", 2)
        connect("deceleration", 0, "acceleration_split", 2)
        connect("acceleration_split", 0, "negate", 1)
        connect("acceleration_split", 1, "error", 0)
        connect("error", 1, "acceleration_pid", 1)
        connect("acceleration_pid", 0, "actuator", 1)
    else:
        component("constant", "CONS00", "fixed_excitation", 105, 120,
                  k=p["fixed_excitation"])
        connect("fixed_excitation", 0, "actuator", 1)
        connect("deceleration", 0, "negate", 1)


def read_samples():
    signals = [api.AMEGetVariableValues(path) for path in SIGNALS.values()]
    if not signals[0] or len({len(signal) for signal in signals}) != 1:
        raise RuntimeError("The solver did not return a common output time base.")
    rows = []
    for samples in zip(*signals):
        t = samples[0][0]
        if any(abs(sample[0] - t) > 1e-9 for sample in samples):
            raise RuntimeError("The outputs use different time bases.")
        rows.append((t, *(sample[1] for sample in samples)))
    return rows


def summarize(rows):
    p = ASSUMPTIONS
    threshold = p["stop_threshold_mps"]
    mass = p["mass_kg"]
    if not all(math.isfinite(v) for row in rows for v in row):
        raise ValueError("The solver output contains a nonfinite value.")
    if max(abs(row[3] / mass - row[4]) for row in rows) > 1e-8:
        raise ValueError("The deceleration does not match F/m.")
    if any(row[1] < -1e-7 or not -1e-7 <= row[5] <= 1 + 1e-7 for row in rows):
        raise ValueError("Sled speed or actuator excitation is outside its expected bounds.")
    if not math.isclose(rows[0][1], p["initial_speed_mps"], abs_tol=1e-8):
        raise ValueError("The initial speed is wrong.")
    if not math.isclose(rows[0][5], p["initial_excitation"], abs_tol=1e-8):
        raise ValueError("The initial excitation is wrong.")
    if not math.isclose(rows[-1][0], p["run_duration_s"], abs_tol=1e-8):
        raise ValueError("The run did not reach its final time.")

    work = 0.0
    stop = None
    for a, b in zip(rows, rows[1:]):
        work += 0.5 * (a[1] * a[3] + b[1] * b[3]) * (b[0] - a[0])
        if stop is None and a[1] > threshold >= b[1]:
            fraction = (a[1] - threshold) / (a[1] - b[1])
            stop = (a[0] + fraction * (b[0] - a[0]), a[2] + fraction * (b[2] - a[2]))

    if stop is None:
        raise ValueError("The sled did not reach the stop-speed threshold.")
    kinetic_energy_drop = 0.5 * mass * (rows[0][1] ** 2 - rows[-1][1] ** 2)
    if abs(work - kinetic_energy_drop) > 0.002:
        raise ValueError("Energy balance is outside the 2 mJ tolerance.")
    return {
        "stop_time_s": stop[0],
        "stop_distance_m": stop[1],
        "peak_deceleration_mps2": max(row[4] for row in rows),
        "peak_brake_force_n": max(row[3] for row in rows),
        "terminal_speed_mps": rows[-1][1],
        "brake_work_j": work,
        "kinetic_energy_drop_j": kinetic_energy_drop,
        "energy_balance_error_j": work - kinetic_energy_drop,
        "samples": len(rows),
    }


def run(folder, case):
    circuit = "MR_Bench_" + case
    model = folder / (circuit + ".ame")
    if model.exists():
        api.AMEOpenAmeFile(str(model))
    else:
        api.AMECreateCircuit(circuit)
        try:
            build(case == "PID")
        except Exception:
            api.AMECloseCircuit(False)
            raise
    try:
        api.AMESetRunParameter("stop_time_s", str(ASSUMPTIONS["run_duration_s"]))
        api.AMESetRunParameter("interval_s", str(ASSUMPTIONS["output_interval_s"]))
        api.AMEGenerateCode()
        api.AMERunSimulation()
        rows = read_samples()
        results = summarize(rows)
        with (folder / f"mr_bench_{case.lower()}.csv").open("w", newline="", encoding="utf-8") as handle:
            writer = csv.writer(handle)
            writer.writerow(["time_s", *SIGNALS])
            writer.writerows(rows)
        api.AMESaveCircuit()
        return results
    finally:
        api.AMECloseCircuit(False)


def main():
    folder = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent
    os.chdir(folder)
    api.AMEInitAPI(False)
    try:
        results = {case: run(folder, case) for case in ("Fixed", "PID")}
    finally:
        api.AMECloseAPI()
    metrics = ("stop_time_s", "stop_distance_m", "peak_deceleration_mps2")
    changes = {
        key: 100 * (results["Fixed"][key] - results["PID"][key]) / results["Fixed"][key]
        for key in metrics
    }
    payload = json.dumps({"assumptions": ASSUMPTIONS, "results": results,
                          "relative_reduction_percent": changes}, indent=2) + "\n"
    (folder / "mr_bench_metrics.json").write_text(payload, encoding="utf-8")
    print(payload, end="")


if __name__ == "__main__":
    main()
