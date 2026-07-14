# ACT-20 Failure Analysis

Date: 2026-06-30

## Evaluation Summary

| Item | Value |
|---|---:|
| Policy | ACT |
| Training data | `Llark/so-arm101-pick-place-v0-20` |
| Evaluation dataset | `Llark/eval_act_20_eval` |
| Trials | 20 |
| Successes | 7 |
| Success rate | 35% |

Successful trials: 3, 4, 6, 8, 9, 15, 18.

Trials 3, 4, and 15 first missed, then recovered on a second attempt and placed the cube into the box.

## Main Observed Failure Modes

1. Position-sensitive missed grasp.

   When the cube or box starts from a position that is not very close to the training setup, the gripper often fails to center on the cube. In the observed failures, the side of the gripper presses on the red cube instead of enclosing it, so the cube is pushed rather than grasped.

2. Unsafe low recovery after a failed first grasp.

   After an initial miss, the policy sometimes continues from a low pose and moves toward the red box without first lifting the gripper. This can collide with the box and move it, which makes the remaining rollout harder and less repeatable.

## Working Diagnosis

The current ACT-20 model is likely overfitting to the narrow data distribution in `dataset_v0_20_fixed`. The demonstrations mainly cover one fixed cube position, one fixed box position, and one stable lighting/workspace layout. The model therefore learns a useful nominal trajectory, but has weak spatial robustness when the cube or box is shifted slightly.

This is a data coverage issue before it is a model-family issue. The next experiment should improve the demonstration distribution before moving to Diffusion Policy.

## Next Data Collection Target

Collect `dataset_v1_50_position_varied` as a new 50-episode dataset with controlled variation:

| Group | Episodes | Content |
|---|---:|---|
| Fixed reference | 10 | Same setup as `dataset_v0_20_fixed` |
| Cube position variation | 25 | Center, left, right, front, back, and small diagonals |
| Box position variation | 5 | Small box shifts, about 1 cm, while keeping the target reachable |
| Recovery demonstrations | 10 | Start from imperfect alignment or a near-miss, then lift, re-align, grasp, lift, and place |

During recovery demonstrations, the important pattern is:

```text
miss or near-miss -> lift gripper -> re-align above cube -> grasp -> lift -> place
```

Do not teach the robot to drag the gripper at low height toward the box after a failed grasp.
