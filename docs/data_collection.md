# Data Collection Protocol

## Task

Pick up a cube and place it into a fixed box.

## Dataset Versions

| Dataset | Target Episodes | Initial Positions | Purpose |
|---|---:|---|---|
| `dataset_v0_20_fixed` | 20 successful demos | fixed | first ACT baseline |
| `dataset_v1_50_fixed` | 50 successful demos | fixed | stable ACT baseline |
| `dataset_v1_50_position_varied` | 50 successful demos | controlled variation | address ACT-20 position sensitivity |
| `dataset_v2_optional_multi_position` | 50-100 demos | varied | Version 0.2 candidate |

## Episode Rules

- Start from the same home pose.
- Put the object at the marked initial position.
- Keep the box fixed.
- Keep the camera fixed.
- Keep lighting as stable as possible.
- Stop and reset if the object leaves the intended workspace.

## Recording Commands

Start a new dataset:

```bash
DRY_RUN=0 DATASET_REPO_ID=Llark/so-arm101-pick-place-v0-20 ./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

Continue an existing partial dataset:

```bash
DRY_RUN=0 PLAY_SOUNDS=false RESUME=true DATASET_REPO_ID=Llark/so-arm101-pick-place-v0-20 ./scripts/record_dataset.sh dataset_v0_20_fixed 17
```

When `RESUME=true`, the number at the end is the number of additional episodes to record in that run. If 3 episodes are already saved and the target is 20, record 17 more.

Voice prompts are disabled by default because macOS `say` can overlap when an episode ends before the previous prompt finishes. Use the terminal log as the source of truth for `Recording episode`, `Reset the environment`, and keypress messages.

Recommended next dataset after ACT-20 evaluation:

```bash
DRY_RUN=0 \
DATASET_REPO_ID=Llark/so-arm101-pick-place-v1-50-varied \
EPISODE_TIME_S=35 \
RESET_TIME_S=15 \
PLAY_SOUNDS=false \
./scripts/record_dataset.sh dataset_v1_50_position_varied 50
```

For this dataset, collect successful demonstrations with this target mix:

| Group | Episodes | Content |
|---|---:|---|
| Fixed reference | 10 | Same setup as `dataset_v0_20_fixed` |
| Cube position variation | 25 | Center, left, right, front, back, and small diagonals |
| Box position variation | 5 | Small box shifts, about 1 cm, while keeping the target reachable |
| Recovery demonstrations | 10 | Near-miss or imperfect alignment, then lift, re-align, grasp, lift, and place |

The recovery pattern should explicitly include lifting before re-aligning. Do not demonstrate dragging the gripper at low height toward the box after a missed grasp.

## What Counts as a Successful Demo

A demo is successful if:

- The gripper makes a controlled grasp.
- The object is lifted from the table.
- The object is placed inside the target box.
- The robot does not collide with the table or box in an unsafe way.

## What to Log

Fill `results/data_log.csv` for each episode.

Required columns:

```text
episode_id,dataset,success,object_position,lighting,camera_ok,gripper_issue,collision,slip_or_drop,notes,video_path
```

## Failure Notes

Failed demonstrations are not required for Version 0.1 training, but they are valuable for analysis.

Use these labels:

- `missed_grasp`
- `dropped_object`
- `wrong_placement`
- `collision_or_unsafe_motion`
- `camera_occlusion`
- `hardware_or_latency_issue`
- `other`

## Data Quality Checklist

- [ ] No accidental camera movement during a dataset.
- [ ] No large lighting changes inside the same dataset.
- [ ] Successful episodes are actually successful on video review.
- [ ] Episode length is consistent.
- [ ] Dataset name and result log rows match.
- [ ] Any known hardware issue is written in the notes.
