"""Plot the measured Figure 11 input and the Amesim-integrated distance."""

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def main():
    folder = Path(__file__).resolve().parent
    distance = np.loadtxt(folder / "amesim_distance.csv", delimiter=",", skiprows=1)
    config = {
        "before": ("Control off", "#344b60", "-", 1),
        "after": ("Control on", "#be4d24", "--", 2),
    }
    with plt.rc_context({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False}):
        figure, axes = plt.subplots(1, 2, figsize=(10.5, 4.3), sharex=True, layout="constrained")
        for case, (label, color, linestyle, column) in config.items():
            time, speed = np.loadtxt(folder / f"velocity_{case}.data", unpack=True)
            axes[0].plot(time, speed, color=color, linestyle=linestyle, lw=2, label=label)
            axes[1].plot(distance[:, 0], distance[:, column], color=color, linestyle=linestyle, lw=2)
        axes[0].set(title="Speed from Figure 11(b)", ylabel="Speed (m/s)")
        axes[1].set(title="Distance integrated in Amesim", ylabel="Distance (m)")
        for axis in axes:
            axis.set(xlabel="Time (s)", xlim=(0, 4), ylim=(0, 45))
            axis.grid(True, alpha=0.21)
            axis.set_axisbelow(True)
        axes[0].legend(frameon=False)
        figure.savefig(folder / "figure11_check.png", dpi=220, facecolor="white")
        plt.close(figure)


if __name__ == "__main__":
    main()
