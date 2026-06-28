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

## Required Fixed-Position Evaluation

| Model | Dataset | Trials |
|---|---|---:|
| ACT | 20 fixed demos | 20 |
| ACT | 50 fixed demos | 20 |
| Diffusion Policy | 50 fixed demos | 20 optional |

## Light Generalization Evaluation

Run this after ACT-50.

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
