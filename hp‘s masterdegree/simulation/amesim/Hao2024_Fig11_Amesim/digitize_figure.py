"""Digitize the published traces in Figure 11 and audit Table 3."""

import argparse
import json
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
from PIL import Image


SOURCE_METRICS = {
    "before": {"stop_time_s": 2.39, "stop_distance_m": 41.80, "peak_deceleration_mps2": 33.76},
    "after": {"stop_time_s": 2.07, "stop_distance_m": 41.57, "peak_deceleration_mps2": 29.03},
}

# Pixel anchors in the 480 dpi crop. The guides only select the region around
# each trace, including the parts where the solid and dashed lines overlap.
VELOCITY_GUIDES = {
    "before": ([137, 151, 200, 250, 300, 350, 400, 450, 500, 550, 600, 650, 700, 745, 800],
               [139, 143, 228, 296, 379, 454, 525, 587, 641, 688, 728, 761, 791, 809, 814]),
    "after": ([137, 151, 180, 200, 250, 300, 350, 400, 450, 500, 550, 600, 650, 700, 800],
              [139, 150, 185, 221, 303, 373, 433, 503, 569, 628, 689, 749, 805, 815, 820]),
}


def crop_pdf(pdf, page, box, output):
    x, y, width, height = box
    subprocess.run(
        ["pdftoppm", "-f", str(page), "-l", str(page), "-singlefile", "-r", "480",
         "-x", str(x), "-y", str(y), "-W", str(width), "-H", str(height),
         "-png", str(pdf), str(output)],
        check=True,
    )
    with Image.open(output.with_suffix(".png")) as image:
        return np.asarray(image.convert("RGB"), dtype=np.int16)


def trace_mask(rgb, case):
    red, green, blue = np.moveaxis(rgb, 2, 0)
    if case == "before":
        return (red < 110) & (green < 110) & (blue < 110)
    return (red - green > 28) & (red - blue > 18)


def velocity_samples(rgb, case):
    mask = trace_mask(rgb, case)
    points = [(0.0, 40.0), ((142 - 112) / 260, 40.0)]
    guide_x, guide_y = VELOCITY_GUIDES[case]
    for x in range(146, 801, 3):
        expected_y = np.interp(x, guide_x, guide_y)
        rows = np.flatnonzero(mask[:, x - 1:x + 2].sum(axis=1) >= 2)
        rows = rows[abs(rows - expected_y) <= 15]
        if len(rows) == 0:
            continue
        t = (x - 112) / 260
        v = (810 - np.median(rows)) * 10 / 168
        points.append((t, v))
    points = np.asarray(points)
    hits = np.flatnonzero((points[:, 0] > 1.8) & (points[:, 1] <= 0))
    if not len(hits):
        raise ValueError(f"No zero-speed crossing detected for {case}")
    end = int(hits[0])
    t0, v0 = points[end - 1]
    t1, v1 = points[end]
    t_stop = t0 + (t1 - t0) * v0 / (v0 - v1)
    return np.vstack([points[:end], [t_stop, 0.0], [4.0, 0.0]])


def peak_deceleration(rgb, case):
    # Peak region excludes the legend and focuses on the first visible trough.
    mask = trace_mask(rgb, case)[610:790, 167:200]
    rows = np.flatnonzero(mask.sum(axis=1) >= 2) + 610
    if not len(rows):
        raise ValueError(f"No first acceleration trough detected for {case}")
    # A short stroke has several pixels of width. Use the centre of the endpoint.
    y_peak = float(rows[-1]) - 2
    return (y_peak - 144) * 10 / 185.5


def improvement(before, after):
    return {key: 100 * (before[key] - after[key]) / before[key] for key in before}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parent)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="fig11-") as folder:
        folder = Path(folder)
        velocity = crop_pdf(args.pdf.resolve(), 6, (2260, 3890, 1220, 970), folder / "v")
        acceleration = crop_pdf(args.pdf.resolve(), 7, (680, 590, 1220, 980), folder / "a")

    results = {}
    for case in SOURCE_METRICS:
        data = velocity_samples(velocity, case)
        np.savetxt(args.output / f"velocity_{case}.data", data, fmt="%.10f")
        trapezoids = np.diff(data[:, 0]) * (data[:-1, 1] + data[1:, 1]) / 2
        results[case] = {
            "stop_time_s": float(data[-2, 0]),
            "stop_distance_m": float(trapezoids.sum()),
            "peak_deceleration_mps2": peak_deceleration(acceleration, case),
            "input_samples": len(data),
        }
    payload = {
        "table_3": SOURCE_METRICS,
        "table_3_improvement_percent": improvement(SOURCE_METRICS["before"], SOURCE_METRICS["after"]),
        "digitized_figure_11": results,
    }
    json_text = json.dumps(payload, indent=2) + "\n"
    (args.output / "metrics.json").write_text(json_text, encoding="utf-8")
    print(json_text, end="")


if __name__ == "__main__":
    main()
