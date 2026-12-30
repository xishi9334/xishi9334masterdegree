"""Plot the two Amesim MR brake bench simulations."""

import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def main():
    folder = Path(__file__).resolve().parent
    metadata = json.loads((folder / "mr_bench_metrics.json").read_text(encoding="utf-8"))
    cases = (
        ("Fixed", "Fixed excitation", "#35556f", "-"),
        ("PID", "PID", "#b64420", "--"),
    )
    arrays = {
        case: np.genfromtxt(folder / f"mr_bench_{case.lower()}.csv", delimiter=",", names=True)
        for case, _, _, _ in cases
    }
    config = (
        ("speed_mps", "Sled speed (m/s)"),
        ("distance_m", "Sled travel (m)"),
        ("deceleration_mps2", "Deceleration (m/s²)"),
        ("excitation", "Applied excitation"),
    )
    with plt.rc_context({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False}):
        figure, axes = plt.subplots(2, 2, figsize=(10, 6.4), sharex=True, layout="constrained")
        for axis, (signal, title) in zip(axes.flat, config):
            for case, label, color, style in cases:
                trace = arrays[case]
                axis.plot(trace["time_s"], trace[signal], label=label,
                          color=color, linestyle=style, linewidth=2)
            axis.set(ylabel=title, xlim=(0, 1.4), ylim=(0, None))
            axis.grid(alpha=0.21)
            axis.set_axisbelow(True)
        for case, _, color, _ in cases:
            metrics = metadata["results"][case]
            axes[0, 1].scatter(metrics["stop_time_s"], metrics["stop_distance_m"],
                               color=color, s=24, zorder=4)
        axes[0, 0].legend(frameon=False, loc="upper right")
        for axis in axes[1]:
            axis.set_xlabel("Time (s)")
        figure.suptitle("Low-energy magnetorheological brake bench")
        figure.savefig(folder / "mr_bench_comparison.png", dpi=200, facecolor="white")
        plt.close(figure)


if __name__ == "__main__":
    main()
