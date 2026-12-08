#!/usr/bin/env python3
"""Write synthetic single-animal DLC-format CSV files for smoke tests (numpy only).

Each file has the three DLC header rows (scorer, bodyparts, coords) and x/y/likelihood per bodypart.
The animal is a rigid chain walking a smooth random path, so PCA and the AR-HMM have structure to fit.
Seeded, so a rerun with the same arguments writes identical files. For testing code paths only; the data
carry no behavioural meaning.

Example:
    python make_synthetic_dlc.py --out-dir dlc_test --n-recordings 6 --n-frames 1500
"""
import argparse
from pathlib import Path

import numpy as np

DEFAULT_PARTS = ["nose", "head", "spine1", "spine2", "spine3"]


def make_recording(rng, n_frames, n_parts, spacing=12.0):
    """Return an (n_frames, n_parts, 2) array of pixel coordinates."""
    speed = np.clip(np.convolve(rng.normal(2.0, 1.5, n_frames), np.ones(30) / 30, "same"), 0.0, None)
    heading = np.cumsum(np.convolve(rng.normal(0.0, 0.15, n_frames), np.ones(15) / 15, "same"))
    centre = np.cumsum(np.c_[speed * np.cos(heading), speed * np.sin(heading)], axis=0) + 320.0
    bend = np.convolve(rng.normal(0.0, 0.3, n_frames), np.ones(20) / 20, "same")
    offsets = (np.arange(n_parts) - (n_parts - 1) / 2.0) * spacing
    angle = heading[:, None] + bend[:, None] * np.linspace(-1, 1, n_parts)[None, :]
    xy = np.stack([centre[:, 0:1] + offsets * np.cos(angle), centre[:, 1:2] + offsets * np.sin(angle)], axis=-1)
    return xy + rng.normal(0.0, 0.3, xy.shape)


def write_csv(path, xy, parts, rng, scorer="synthetic"):
    n_frames, n_parts, _ = xy.shape
    lik = 0.99 - np.abs(rng.normal(0.0, 0.01, (n_frames, n_parts)))
    cols = []
    for j in range(n_parts):
        cols += [xy[:, j, 0], xy[:, j, 1], lik[:, j]]
    data = np.column_stack(cols)
    with open(path, "w", newline="") as fh:
        fh.write("scorer," + ",".join([scorer] * 3 * n_parts) + "\n")
        fh.write("bodyparts," + ",".join(p for p in parts for _ in range(3)) + "\n")
        fh.write("coords," + ",".join(["x", "y", "likelihood"] * n_parts) + "\n")
        for i, row in enumerate(data):
            fh.write(str(i) + "," + ",".join(f"{v:.4f}" for v in row) + "\n")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--out-dir", required=True)
    p.add_argument("--n-recordings", type=int, default=6)
    p.add_argument("--n-frames", type=int, default=1500)
    p.add_argument("--bodyparts", nargs="+", default=DEFAULT_PARTS)
    p.add_argument("--seed", type=int, default=0)
    a = p.parse_args()
    out = Path(a.out_dir)
    out.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(a.seed)
    for k in range(a.n_recordings):
        xy = make_recording(rng, a.n_frames, len(a.bodyparts))
        write_csv(out / f"rec{k + 1:02d}DLC_synthetic.csv", xy, a.bodyparts, rng)
    print(f"wrote {a.n_recordings} files x {a.n_frames} frames x {len(a.bodyparts)} bodyparts to {out}")


if __name__ == "__main__":
    main()
