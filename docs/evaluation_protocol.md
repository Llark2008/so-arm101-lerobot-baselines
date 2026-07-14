# Evaluation Protocol

## Purpose

Evaluation must answer whether the learned policy actually completes the real task, not whether it looks good in one selected demo.

## Success Definition

A trial is successful if:

- The robot grasps the object.
- The object is placed inside the target box.
- The object remains inside the box at the end of the episode.
- No human intervention is required.
- No unsafe collision occurs.

## Primary Evaluation Conditions

| Model | Dataset | Trials |
|---|---|---:|
| ACT | 20 fixed demos | 20 |
| ACT | 50 position-varied demos | 20 |
| Diffusion Policy | 50 position-varied demos | 20 optional |

Use these condition labels in result CSVs:

| Condition | Meaning |
|---|---|
| `fixed` | initial object and box layout closely match the original narrow setup |
| `varied_initial_pose` | evaluation starts include varied cube orientation and minor setup variation already covered by the protocol |
| `left_shift`, `right_shift`, `front_back_shift` | separately controlled shifted-position benchmark conditions |
| `color_change`, `light_change` | separately controlled visual robustness conditions |

The ACT-50 result in `results/act_50_eval.csv` uses `varied_initial_pose`. It should not be described as a separate out-of-distribution shifted-position benchmark unless a new evaluation is run with explicit shifted-condition groups.

## Light Generalization Evaluation

Optional. Run this only if a stricter out-of-distribution benchmark is needed after the primary ACT-50 result.

| Condition | Trials | Description |
|---|---:|---|
| fixed | 20 | original object and position |
| left_shift | 10 | object left by 2-3 cm |
| right_shift | 10 | object right by 2-3 cm |
| front_back_shift | 10 | object forward/back by 2-3 cm |
| color_change | 10 | same size, different color |
| light_change | 10 | small lighting change |

## Failure Taxonomy

Use exactly one primary failure type per failed trial.

| Failure Type | Meaning |
|---|---|
| `missed_grasp` | gripper closes without securing the object |
| `dropped_object` | object is grasped but falls before placement |
| `wrong_placement` | object is moved but does not end in the target box |
| `collision_or_unsafe_motion` | table/box collision or unstable motion makes the trial unsafe |
| `camera_occlusion` | camera view becomes unusable |
| `hardware_or_latency_issue` | device lag, motor issue, disconnect, or command delay |
| `other` | anything not covered above |

## Trial Logging

Fill the relevant CSV:

- `results/act_20_eval.csv`
- `results/act_50_eval.csv`
- `results/diffusion_50_eval.csv`
- `results/generalization_eval.csv`

Required columns:

```text
trial_id,date,model,dataset,condition,success,failure_type,intervention,notes,video_path
```

## Reporting

Report:

- success rate
- trial count
- primary failure counts
- qualitative notes
- representative success and failure clips

Do not report a success rate without the trial count.

## Real-Robot Evaluation Command

For real SO-ARM101 evaluation, use `scripts/evaluate_policy.sh`. The script runs `lerobot-record` with `--policy.path`, not simulation `lerobot-eval`.

Dry-run:

```bash
POLICY_PATH=checkpoints/act_20demos/pretrained_model ./scripts/evaluate_policy.sh act_20_eval
```

One-trial smoke evaluation:

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_20demos/pretrained_model \
EVAL_TRIALS=1 \
EVAL_DATASET_REPO_ID=Llark/eval_act_20_smoke \
./scripts/evaluate_policy.sh act_20_smoke
```

Full ACT-20 fixed-position evaluation:

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_20demos/pretrained_model \
EVAL_TRIALS=20 \
EVAL_RESET_TIME_S=20 \
EVAL_USE_TELEOP_RESET=true \
EVAL_DATASET_REPO_ID=Llark/eval_act_20_eval \
./scripts/evaluate_policy.sh act_20_eval
```

The evaluation dataset repo id must start with `eval_` after the slash because LeRobot uses that naming convention when a policy is provided.

When `EVAL_USE_TELEOP_RESET=true`, the policy controls the robot during recorded rollout episodes, and the leader teleop controls the robot during reset phases. Use the reset phase to move the follower arm back to the starting pose and reset the object position. If this is disabled, LeRobot has no action source during reset and the arm will remain at the last policy pose.
