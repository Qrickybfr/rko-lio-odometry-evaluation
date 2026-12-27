#!/usr/bin/env python3
"""Draw the three voxel-size runs against ground truth."""
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
gt_file = os.environ.get("GT", os.path.expanduser(
    "~/spires/sequences/2024-03-12-keble-college-02/processed/trajectory/gt-tum.txt"))
g = np.loadtxt(gt_file)


def align(v):
    """SE(3)-align one run to the ground truth; return time, positions, error."""
    e = np.loadtxt(f"{here}/trajectories/v{v}_tum.txt")
    t = e[:, 0]
    m = (t >= g[0, 0]) & (t <= g[-1, 0])
    a = e[m, 1:4]
    b = np.column_stack([np.interp(t[m], g[:, 0], g[:, i]) for i in (1, 2, 3)])
    U, _, Vt = np.linalg.svd((a - a.mean(0)).T @ (b - b.mean(0)))
    R = (U @ np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))]) @ Vt).T
    p = (a - a.mean(0)) @ R.T + b.mean(0)
    return t[m] - t[m][0], p, np.linalg.norm(p - b, axis=1)


fig, ax = plt.subplots(2, 1, figsize=(7, 9), gridspec_kw={"height_ratios": [2.4, 1]})
ax[0].plot(g[:, 1], g[:, 2], "k--", lw=1.6, label="Ground truth")
for v, c in [("0.5", "#2a78d6"), ("1.0", "#1baf7a"), ("2.0", "#e34948")]:
    t, p, err = align(v)
    ax[0].plot(p[:, 0], p[:, 1], color=c, lw=1, label=f"voxel {v} m")
    ax[1].semilogy(t, err, color=c, lw=1, label=f"voxel {v} m")
ax[0].set(xlabel="x [m]", ylabel="y [m]", title="Trajectory, Keble College 02 (SE(3)-aligned)")
ax[0].axis("equal")
ax[0].legend()
ax[1].set(xlabel="time [s]", ylabel="position error [m]", title="Absolute position error over time")
ax[1].grid(alpha=0.3)
ax[1].legend()
plt.tight_layout()
out_dir = f"{here}/plots/trajectories"
os.makedirs(out_dir, exist_ok=True)
plt.savefig(f"{out_dir}/compare_voxel_sizes.png", dpi=200)
