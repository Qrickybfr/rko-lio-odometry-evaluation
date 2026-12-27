# RKO-LIO Evaluation on Oxford Spires: Keble College 02

**Name:** Manuhe Habtamu Mekonnen  
**Student ID:** UGR/2808/16  
**Combination:** 12 (RKO-LIO, FAST-LIVO2)  
**Course:** Introduction to Robotics and Intelligent Systems (SECT-4301)  
**Institution:** Addis Ababa University  
**Academic Year:** 2026

## 1. Project Overview

This repository contains the experimental replication and evaluation of **RKO-LIO**, a LiDAR-Inertial Odometry method, using the Oxford Spires dataset.

The main experiment evaluates RKO-LIO on the Keble College 02 sequence. An additional voxel-size sensitivity analysis investigates how changing the voxel size affects odometry accuracy and processing time.

The selected methods for Combination 12 are:

- **RKO-LIO:** Replicated and evaluated in this repository.
- **FAST-LIVO2:** Selected as the second method for the assignment's comparative method analysis. It is not replicated in this repository.

## 2. Experimental Environment

The experiment was conducted using the following environment:

| Component | Specification |
|---|---|
| CPU | Intel Core i5-1345U |
| RAM | 7.6 GiB |
| Processing | CPU only |
| Operating System | Ubuntu 24.04.5 LTS |
| ROS 2 | Jazzy |
| RKO-LIO | 0.4.2 (`ros-jazzy-rko-lio`) |
| Evaluation Tool | evo 1.38.3 |
| Dataset | Oxford Spires |
| Sequence | 2024-03-12-keble-college-02 |

### Dataset and Topics

The experiment uses the Oxford Spires dataset, specifically the Keble College 02 sequence.

| Data | Topic / File | Rate |
|---|---|---:|
| LiDAR | `/hesai/pandar` | 10 Hz |
| IMU | `/alphasense_driver_ros/imu` | 400 Hz |
| Ground Truth | `gt-tum.txt` | — |

The sequence duration is approximately 300 seconds, with a ground-truth trajectory length of 293.7 m.

## 3. Experimental Procedure

### 3.1 Main Experiment

The main experiment replicated RKO-LIO using the default voxel size of **1.0 m**.

The procedure involved:

1. Preparing the Ubuntu and ROS 2 Jazzy environment.
2. Installing and configuring RKO-LIO.
3. Downloading and preparing the Oxford Spires dataset.
4. Configuring the LiDAR and IMU topics.
5. Setting the required sensor-to-base transformations.
6. Running RKO-LIO in offline mode on the selected sequence.
7. Visualizing the estimated trajectory and local map using RViz.
8. Saving the estimated trajectory for evaluation.

### RViz Visualization

The following screenshots show the mapping and trajectory estimation during the main experiment.

**Local Map**

![RKO-LIO local map](results/rviz/step4_v1.0_map.png)

**Estimated Path**

![RKO-LIO estimated path](results/rviz/step4_v1.0_path.png)

**Top-Down View**

![RKO-LIO top-down view](results/rviz/step4_v1.0_topdown.png)

### 3.2 Additional Analysis: Voxel-Size Sensitivity

The additional experiment investigates the effect of voxel size on RKO-LIO performance.

Three configurations were evaluated:

- **0.5 m**
- **1.0 m** (default)
- **2.0 m**

The voxel size was the intended configuration variable between the three experiments. Each configuration was evaluated using the same dataset sequence and sensor topics.

RViz was disabled during these additional runs to reduce visualization overhead when measuring processing time. Additional mid-run visual snapshots are stored in `results/rviz/rviz_v0.5.png`, `results/rviz/rviz_v1.0.png`, and `results/rviz/rviz_v2.0.png`.

## 4. Evaluation Method

The estimated trajectories were compared against the provided ground-truth trajectory using the **evo** evaluation toolkit.

Two main metrics were used:

- **Absolute Pose Error (APE):** Measures the global difference between the estimated trajectory and ground truth after trajectory alignment. The reported value is translation RMSE in meters.
- **Relative Pose Error (RPE):** Measures relative translational error over different travelled distances. The reported average is the mean percentage across seven evaluated distances: 1, 2, 5, 10, 20, 50, and 100 meters.

Processing time represents the measured RKO-LIO node processing time for each run. Runtime measurements were taken without RViz.

## 5. Results

### 5.1 Voxel-Size Comparison

| Voxel Size (m) | ATE RMSE (m) | RPE Average (%) | Processing Time (s) |
|---:|---:|---:|---:|
| 0.5 | **0.058060** | **1.512** | 157 |
| 1.0 (Default) | 0.082977 | 2.213 | 47 |
| 2.0 | 24.914694 | 46.750 | **31** |

### 5.2 Results Interpretation

**0.5 m voxel size**

This configuration achieved the best accuracy, with an ATE RMSE of approximately 0.058 m and an average RPE of 1.512%. However, it required the longest processing time of 157 seconds.

**1.0 m voxel size**

The default configuration achieved an ATE RMSE of approximately 0.083 m and an average RPE of 2.213% with a processing time of 47 seconds. It provided a reasonable balance between accuracy and processing time.

**2.0 m voxel size**

This configuration had the shortest processing time at 31 seconds, but its accuracy degraded considerably. The ATE RMSE increased to approximately 24.915 m, indicating substantial trajectory drift.

### 5.3 Main Observation

The results show that voxel size affects both computational performance and odometry accuracy.

A smaller voxel size produced better trajectory accuracy but required more processing time. A larger voxel size reduced processing time but resulted in substantial accuracy degradation.

Among the tested configurations, **0.5 m achieved the best accuracy**, while **1.0 m provided a more balanced result**. The 2.0 m configuration was the fastest but produced significantly poorer trajectory estimates.

## 6. Evaluation Plots

### 6.1 Trajectory Comparison

![Voxel-size trajectory comparison](results/plots/trajectories/compare_voxel_sizes.png)

### 6.2 APE Results

**0.5 m Configuration**

![APE 0.5 aligned](results/plots/APE/ape_v0.5_map.png)

![APE 0.5 raw](results/plots/APE/ape_v0.5_raw.png)

**1.0 m Configuration**

![APE 1.0 aligned](results/plots/APE/ape_v1.0_map.png)

![APE 1.0 raw](results/plots/APE/ape_v1.0_raw.png)

**2.0 m Configuration**

![APE 2.0 aligned](results/plots/APE/ape_v2.0_map.png)

![APE 2.0 raw](results/plots/APE/ape_v2.0_raw.png)

### 6.3 Additional Trajectory Analysis

The repository also includes trajectory plots for each configuration:

- XYZ position plots
- Roll, pitch, and yaw plots
- Speed plots
- Estimated trajectory plots

These are available under `results/plots/trajectories/`.

## 7. Issues and Limitations

Several practical considerations were encountered during the experiment:

- **Topic configuration:** The LiDAR and IMU topic names needed to match the dataset's actual ROS 2 topics.
- **Sensor transformations:** The sensor-to-base transformations had to be configured correctly.
- **Visualization overhead:** RViz was disabled during the additional timing runs to avoid including visualization overhead in processing-time measurements.
- **Hardware limitations:** The experiments were performed using CPU-only processing on a laptop with 7.6 GiB RAM.
- **Dataset scope:** The evaluation uses one Oxford Spires sequence, so the results should not be treated as a general performance guarantee across all environments.
- **Method scope:** This repository contains the RKO-LIO replication and sensitivity analysis, not a FAST-LIVO2 implementation or experimental evaluation.

## 8. Repository Structure

```text
rko-lio-odometry-evaluation/
│
├── README.md
├── .gitattributes
├── .gitignore
│
├── config/
│   ├── v0.5.yaml
│   ├── v1.0.yaml
│   └── v2.0.yaml
│
├── results/
│   ├── evaluation/
│   │   ├── eval_v0.5.txt
│   │   ├── eval_v1.0.txt
│   │   └── eval_v2.0.txt
│   │
│   ├── plots/
│   │   ├── APE/
│   │   │   ├── ape_v0.5_map.png
│   │   │   ├── ape_v0.5_raw.png
│   │   │   ├── ape_v1.0_map.png
│   │   │   ├── ape_v1.0_raw.png
│   │   │   ├── ape_v2.0_map.png
│   │   │   └── ape_v2.0_raw.png
│   │   │
│   │   └── trajectories/
│   │       ├── compare_voxel_sizes.png
│   │       ├── traj_v0.5_rpy.png
│   │       ├── traj_v0.5_speeds.png
│   │       ├── traj_v0.5_trajectories.png
│   │       ├── traj_v0.5_xyz.png
│   │       ├── traj_v1.0_rpy.png
│   │       ├── traj_v1.0_speeds.png
│   │       ├── traj_v1.0_trajectories.png
│   │       ├── traj_v1.0_xyz.png
│   │       ├── traj_v2.0_rpy.png
│   │       ├── traj_v2.0_speeds.png
│   │       ├── traj_v2.0_trajectories.png
│   │       └── traj_v2.0_xyz.png
│   │
│   ├── rviz/
│   │   ├── rviz_v0.5.png
│   │   ├── rviz_v1.0.png
│   │   ├── rviz_v2.0.png
│   │   ├── step4_v1.0_map.png
│   │   ├── step4_v1.0_path.png
│   │   └── step4_v1.0_topdown.png
│   │
│   └── trajectories/
│       ├── v0.5_tum.txt
│       ├── v1.0_tum.txt
│       └── v2.0_tum.txt
│
└── scripts/
    ├── eval.sh
    └── plot.py
```

## 9. Reproducing the Experiment

### Prerequisites

- Ubuntu 24.04
- ROS 2 Jazzy
- RKO-LIO 0.4.2
- evo 1.38.3
- Python 3 with NumPy and Matplotlib (for `scripts/plot.py`)
- Oxford Spires dataset (`gt-tum.txt` for evaluation; full ROS 2 bag for rerunning RKO-LIO)

### Configuration

The three configuration files are located in `config/`:

- `v0.5.yaml`
- `v1.0.yaml`
- `v2.0.yaml`

Each file specifies the corresponding voxel-size configuration (`extrinsic_imu2base_quat_xyzw_xyz`, `extrinsic_lidar2base_quat_xyzw_xyz`, `initialization_phase`, and `voxel_size`).

### Reproducing the Evaluation (from Committed Trajectories)

The evaluation and plotting scripts are located in `scripts/`. They reproduce the metrics and plots directly from the committed trajectory files in `results/trajectories/`, requiring only the ground-truth file `gt-tum.txt`.

By default, both scripts look for the ground-truth file at:

`~/spires/sequences/2024-03-12-keble-college-02/processed/trajectory/gt-tum.txt`

Override this location with the `GT` environment variable:

```bash
export GT=/path/to/gt-tum.txt
```

Run the evaluation script for each configuration:

```bash
bash scripts/eval.sh 0.5
bash scripts/eval.sh 1.0
bash scripts/eval.sh 2.0
```

Generate the trajectory comparison plot:

```bash
python3 scripts/plot.py
```

The trajectory files, evaluation reports, and plots are stored in the corresponding `results/` directories.

### Reproducing the Complete Experiment (from the Oxford Spires Dataset)

To regenerate the estimated trajectories from the original Keble College 02 ROS 2 bag, run RKO-LIO in offline mode with the corresponding configuration file, topics, and base frame:

```bash
BAG=$HOME/spires/sequences/2024-03-12-keble-college-02/raw/ros2bag/1710255615_2024-03-12-15-00-16_0
ros2 launch rko_lio odometry.launch.py mode:=offline autodetect:=false rviz:=false \
  lidar_topic:=/hesai/pandar imu_topic:=/alphasense_driver_ros/imu base_frame:=base \
  config_file:=$PWD/config/v1.0.yaml bag_path:=$BAG \
  dump_results:=true results_dir:=$PWD/rerun run_name:=v1.0
cp rerun/v1.0_0/v1.0_tum_0.txt results/trajectories/v1.0_tum.txt
```

Replace `v1.0.yaml` with `v0.5.yaml` or `v2.0.yaml` for the other voxel-size runs, and change `run_name` and the copied file names (`rerun/v1.0_0/v1.0_tum_0.txt` and `results/trajectories/v1.0_tum.txt`) to match. Use `rviz:=false` when measuring processing time without visualization overhead (and verify exact launch arguments for your installed package version with `ros2 launch rko_lio odometry.launch.py -s`).

Then run the evaluation commands above.

**Note:** The Oxford Spires dataset is not included in this repository.

## 10. Experiment Recording

The video demonstrates the RKO-LIO experimental setup, LiDAR and IMU processing, and mapping and trajectory visualization using RViz.

[![RKO-LIO Experiment Recording](https://img.youtube.com/vi/uos2eSWymBg/maxresdefault.jpg)](https://youtu.be/uos2eSWymBg)

[Watch the experiment recording](https://youtu.be/uos2eSWymBg)

---

**Project:** RKO-LIO Replication and Voxel-Size Sensitivity Analysis  
**Combination:** 12
