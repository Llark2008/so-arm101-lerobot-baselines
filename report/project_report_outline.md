# Reproducing Real-World Imitation Learning Baselines on SO-ARM101

## 1. Introduction

- Motivation: low-cost real robot learning is more accessible, but a reliable end-to-end reproduction still requires careful systems work.
- Claim: this project reproduces a LeRobot-style real-world imitation learning pipeline on SO-ARM101.
- Non-claim: no new algorithm is proposed.

## 2. Hardware and Setup

- SO-ARM101 / SO-101 robot.
- Camera.
- Task objects.
- Workspace layout.
- Software versions.

## 3. Task and Dataset

- Cube pick-and-place.
- Dataset v0: 20 fixed-position demonstrations.
- Dataset v1: 50 fixed-position demonstrations.
- Episode format and data quality checks.

## 4. Policies

- ACT as the required baseline.
- Diffusion Policy as optional second policy if supported by the installed LeRobot version.

## 5. Evaluation Protocol

- Fixed-position evaluation.
- Light shifted-position generalization evaluation.
- Success definition.
- Failure taxonomy.

## 6. Results

- ACT-20 success rate.
- ACT-50 success rate.
- Optional Diffusion Policy comparison.
- Failure type summary.

## 7. Discussion

- Effect of more demonstrations.
- Main real-world deployment issues.
- Hardware, gripper, camera, and dataset quality observations.

## 8. Limitations and Next Steps

- Single camera.
- Small dataset.
- Simple tabletop task.
- No recovery policy.
- Next: data diversity, failure-targeted collection, SmolVLA/VLA, recovery-aware evaluation.
