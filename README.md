# SO-ARM101 LeRobot Baselines

Version 0.1: real-robot imitation learning reproduction and baseline study on SO-ARM101 / SO-101.

This project reproduces a LeRobot-style end-to-end robot learning pipeline on a real low-cost arm:

```text
hardware calibration -> teleoperation -> dataset collection -> policy training -> real deployment -> repeated evaluation -> result presentation
```

The project is intentionally reproduction-first. It does not propose a new algorithm. The main result is a data-centric baseline finding: increasing demonstration coverage, especially initial pose/orientation and recovery examples, substantially improved ACT policy reliability on the real robot.

## Headline Result

| Policy | Training Data | Evaluation Condition | Trials | Success | Main Failure Mode |
|---|---|---|---:|---:|---|
| ACT | 20 narrow fixed-position demos | fixed-position rollout | 20 | 7/20 (35%) | position-sensitive missed grasp |
| ACT | 50 position-varied demos | varied initial pose/orientation rollout | 20 | 20/20 (100%) | none observed |

Interpretation:

- ACT-20 could complete the task, but failed frequently when the cube or box was not aligned closely with the narrow training setup.
- ACT-50 was trained on demonstrations with varied cube poses, small setup changes, and recovery behavior. In the reviewed 20-trial real-robot evaluation, every rollout ended with the object in the target box.
- This supports the working conclusion that the first bottleneck was data coverage, not the ACT model family itself.

## Media Previews

![Workspace setup](media/workspace_setup.jpg)

![ACT result comparison](media/generated/result_comparison.png)

| ACT-20 narrow data | ACT-50 varied data |
|---|---|
| ![ACT-20 missed grasp](media/generated/act20_missed_grasp_trial01.gif) | ![ACT-50 success](media/generated/act50_success_trial01.gif) |

![Version 0.1 summary demo thumbnail](media/generated/v0_1_summary_thumbnail.jpg)

[Watch the Version 0.1 summary demo](https://github.com/Llark2008/so-arm101-lerobot-baselines/releases/download/v0.1.0/v0_1_summary_demo.mp4)

Local summary demo video:

```bash
./scripts/build_summary_video.sh
```

This writes `media/generated/v0_1_summary_demo.mp4`, a 2:52 silent summary video assembled from the current workspace photo, demonstration clip, ACT-20 failure clip, ACT-50 success clips, and result graphic. MP4 files are intentionally ignored by Git; upload the video to a GitHub Release or video host for public sharing.

Additional generated clips are listed in [media/README.md](media/README.md).

## Task

The task is a single tabletop pick-and-place routine:

```text
Pick up a cube and place it into a fixed red box/tray.
```

The setup uses:

- Robot: SO-ARM101 / SO-101 follower arm with SO-101 leader teleoperation.
- Camera: one fixed OpenCV RGB camera, `640x360`, 30 FPS.
- Action/state space: 6 DoF motor positions including gripper.
- Policy: ACT, with ResNet-18 visual backbone and action chunking.

## Dataset Summary

| Dataset | Repo ID | Episodes | Frames | Purpose |
|---|---|---:|---:|---|
| ACT-20 narrow dataset | `Llark/so-arm101-pick-place-v0-20` | 20 | 7,572 | first baseline on narrow fixed-position data |
| ACT-50 varied dataset | `Llark/so-arm101-pick-place-v1-50-varied` | 50 | 23,401 | position-varied and recovery-aware baseline |

The 50-demo dataset includes varied cube orientations and initial settings. Some episodes also demonstrate recovery behavior, where the gripper lifts, re-aligns, grasps again, and then places the object.

## Evaluation Summary

| Result File | Policy | Condition | Trials | Success | Notes |
|---|---|---|---:|---:|---|
| `results/act_20_eval.csv` | ACT-20 | `fixed` | 20 | 7/20 | 13 missed-grasp failures |
| `results/act_50_eval.csv` | ACT-50 | `varied_initial_pose` | 20 | 20/20 | first frames include varied cube orientations and initial settings |

The ACT-50 result is not claimed as a separate out-of-distribution shifted-position benchmark. It is a primary evaluation with in-protocol variation: the evaluation starts already include different cube orientations and setup variation relative to the earlier narrow baseline.

## Failure Analysis

The ACT-20 policy mainly failed through position-sensitive missed grasps:

- The gripper often approached slightly off-center.
- The gripper side pressed the cube rather than enclosing it.
- After a first miss, some rollouts continued from a low pose toward the box, risking collision with the target box/tray.

The ACT-50 policy did not show these failure modes in the reviewed 20-trial primary evaluation.

See [docs/failure_analysis_act20.md](docs/failure_analysis_act20.md) and [results/summary_table.md](results/summary_table.md).

## Current Status

| Area | Status |
|---|---|
| Repo scaffold | Done |
| Hardware setup | Done |
| SO-ARM101 follower calibration | Done |
| SO-101 leader calibration | Done |
| Teleoperation smoke test | Done |
| Dataset v0: 20 fixed demos | Done |
| ACT-20 training | Done |
| ACT-20 real evaluation | Done: 7/20 |
| Dataset v1: 50 position-varied demos | Done |
| ACT-50 training | Done |
| ACT-50 real evaluation | Done: 20/20 |
| Version 0.1 README/report/media package | Done |
| Version 0.1 summary demo draft | Done: 2:52 local MP4 |
| Separate shifted-position benchmark | Not run |
| Diffusion Policy comparison | Optional next step |

## Reproduction Commands

The scripts load local `.env` values for robot ports, camera settings, and LeRobot command paths. They print commands by default; set `DRY_RUN=0` only when ready to touch hardware or launch training.

Record demonstrations:

```bash
DRY_RUN=0 \
DATASET_REPO_ID=Llark/so-arm101-pick-place-v1-50-varied \
EPISODE_TIME_S=35 \
RESET_TIME_S=15 \
PLAY_SOUNDS=false \
./scripts/record_dataset.sh dataset_v1_50_position_varied 50
```

Train ACT-50 on Mac Studio or another training machine:

```bash
HF_LEROBOT_HOME="$PWD/datasets/lerobot" \
ACT50_DATASET_REPO_ID=Llark/so-arm101-pick-place-v1-50-varied \
OUTPUT_DIR="$HOME/lerobot_runs/so-arm101" \
TRAIN_DEVICE=mps \
DRY_RUN=0 \
./scripts/train_act.sh act_50demos
```

Evaluate ACT-50 on the real robot:

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_50demos/pretrained_model \
EVAL_TRIALS=20 \
EVAL_RESET_TIME_S=20 \
EVAL_USE_TELEOP_RESET=true \
EVAL_DATASET_REPO_ID=Llark/eval_act_50_eval \
./scripts/evaluate_policy.sh act_50_eval
```

## Repository Structure

```text
.
├── README.md
├── docs/
│   ├── setup.md
│   ├── experiment_plan.md
│   ├── step_by_step_guide.md
│   ├── step_by_step_guide_zh.md
│   ├── mac_studio_training_handoff_zh.md
│   ├── teleoperation_smoke_test_zh.md
│   ├── data_collection.md
│   ├── evaluation_protocol.md
│   ├── failure_analysis_act20.md
│   ├── v0_1_release_checklist.md
│   ├── troubleshooting.md
│   └── references.md
├── configs/
│   ├── act_20demos.yaml
│   ├── act_50demos.yaml
│   └── diffusion_50demos.yaml
├── scripts/
│   ├── common.sh
│   ├── calibrate_so101.sh
│   ├── teleoperate_smoke_test.sh
│   ├── record_dataset.sh
│   ├── train_act.sh
│   ├── train_diffusion.sh
│   ├── build_summary_video.sh
│   └── evaluate_policy.sh
├── results/
│   ├── data_log.csv
│   ├── act_20_eval.csv
│   ├── act_50_eval.csv
│   ├── diffusion_50_eval.csv
│   ├── generalization_eval.csv
│   └── summary_table.md
├── media/
│   └── README.md
└── report/
    ├── project_report.md
    └── project_report_outline.md
```

## Data And Model Storage

Keep Git small:

- Put code, configs, notes, result CSVs, and short media previews in GitHub.
- Keep full LeRobot datasets under local cache, Hugging Face Hub, release artifacts, or synced storage.
- Keep trained checkpoints under `checkpoints/` locally or as release/model artifacts.
- Put MP4 videos on YouTube, Bilibili, Google Drive, or GitHub Releases. The local summary demo is generated at `media/generated/v0_1_summary_demo.mp4` but is ignored by Git.

## References

See [docs/references.md](docs/references.md).
