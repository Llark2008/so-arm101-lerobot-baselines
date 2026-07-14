# Results Summary

## Main Results

| Model | Demos | Primary Eval Trials | Primary Eval Success | Unseen Shift Trials | Unseen Shift Success | Main Failure Mode | Notes |
|---|---:|---:|---:|---:|---:|---|---|
| ACT | 20 | 20 | 7/20 (35%) | TODO | TODO | position-sensitive missed grasp | initial baseline; recovery succeeded in trials 3, 4, and 15 after an initial miss |
| ACT | 50 | 20 | 20/20 (100%) | not run | not run | none observed in varied-initial-pose evaluation | trained on 50 position-varied demos; evaluation first frames include varied cube orientations and initial settings |
| Diffusion Policy | 50 | TODO | TODO | TODO | TODO | TODO | optional |

## Failure Type Summary

| Failure Type | ACT-20 Count | ACT-50 Count | Diffusion-50 Count | Typical Cause |
|---|---:|---:|---:|---|
| missed_grasp | 13 | 0 | TODO | gripper does not center on the cube when object or box position shifts slightly from the training setup |
| dropped_object | 0 | 0 | TODO | TODO |
| wrong_placement | 0 | 0 | TODO | TODO |
| collision_or_unsafe_motion | 0 primary / observed as secondary | 0 | TODO | after a miss, low recovery motion can collide with and move the box |
| camera_occlusion | 0 | 0 | TODO | TODO |
| hardware_or_latency_issue | 0 | 0 | TODO | TODO |
| other | 0 | 0 | TODO | TODO |

## Key Takeaways

1. ACT trained on 20 fixed-position demonstrations can complete the nominal task, but the measured fixed-position success rate is only 7/20 (35%).
2. The dominant failure is spatial sensitivity: small cube or box placement changes cause the gripper to press the cube from the side instead of grasping it.
3. Training on 50 position-varied demonstrations improved the primary evaluation result to 20/20, with the reviewed first frames already covering varied cube orientations and initial settings.

## Known Limitations

- Single task.
- Single camera.
- Small dataset.
- Limited trial count.
- ACT-50 has shown within-protocol variation robustness, but a separate out-of-distribution shifted-position benchmark was not run.
- Real-robot execution can be affected by hardware and lighting conditions.
