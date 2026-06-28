# Version 0.1 Experiment Plan

## Project Definition

**Version 0.1: SO-ARM101 上的 LeRobot 真实机械臂模仿学习复现与基线对比**

This phase is a reproduction and baseline study. It should prove that a complete real-robot imitation learning pipeline can be run on the local SO-ARM101/SO-101 setup.

## Main Question

Can we reliably complete this end-to-end loop?

```text
hardware calibration -> teleoperation -> dataset collection -> ACT training -> real rollout -> repeated evaluation -> result reporting
```

## Non-Goals

- No new algorithm claim.
- No RL fine-tuning.
- No multi-task VLA benchmark in Version 0.1.
- No automatic failure recovery.
- No complex manipulation benchmark.

## Required Task

Pick-and-place:

- Object: one cube, small block, or sponge block.
- Goal: one fixed box or bowl.
- Initial state: one fixed position for the first dataset.
- Camera: one fixed RGB camera.
- Episode length: 10-20 seconds.

## Week-by-Week Plan

| Week | Goal | Deliverables |
|---|---|---|
| 0 | Confirm the robot can be controlled reliably | setup notes, calibration record, 30s teleoperation video, workspace photo |
| 1 | Define the task and collect 20 successful demos | `dataset_v0_20_fixed`, `results/data_log.csv`, collection video, failure examples |
| 2 | Train and evaluate first ACT baseline | ACT-20 checkpoint, 20 real trials, `results/act_20_eval.csv`, demo video |
| 3 | Expand to 50 demos and retrain ACT | `dataset_v1_50_fixed`, ACT-50 checkpoint, ACT-20 vs ACT-50 comparison |
| 4 | Test light generalization | `results/generalization_eval.csv`, shifted-position success table, failure taxonomy |
| 5 | Try second policy if feasible | Diffusion Policy feasibility note, optional policy checkpoint and eval CSV |
| 6 | Organize first public result | README update, summary table, demo clips, report draft |
| 7-8 | Reproducibility and release cleanup | finalized configs, troubleshooting notes, dataset/model release links |

## Minimum Completion Standard

- Stable calibration and teleoperation.
- At least 50 successful demonstrations.
- ACT trained on 20 demos and 50 demos.
- At least 20 real evaluation trials for ACT.
- At least one comparison: 20 demos vs 50 demos.
- Success rate table.
- Failure type table.
- README and demo videos.

## Better Completion Standard

- ACT vs Diffusion Policy under the same protocol.
- Fixed-position and lightly shifted-position evaluation.
- 50-100 demonstrations.
- At least 30 trials per model.
- 4-6 page PDF report.
- Dataset and model published to Hugging Face Hub or GitHub Release.

## Decision Gates

### Gate 0: Hardware Ready

Proceed only if:

- The arm can move through the workspace without collision.
- The camera image is stable.
- Teleoperation can complete 5 consecutive successful pick-and-place attempts.

### Gate 1: Dataset Format Ready

Proceed only if:

- Episodes are saved consistently.
- Each episode has a matching row in `results/data_log.csv`.
- Video review confirms the collected demonstrations match the intended task.

### Gate 2: ACT Baseline Ready

Proceed only if:

- The ACT policy can be loaded for real-robot rollout.
- At least 20 trials are recorded with success/failure labels.
- Failure cases are saved or linked.

### Gate 3: Public Result Ready

Proceed only if:

- README result tables are filled.
- Configs and scripts no longer contain local-only absolute paths.
- Limitations are written honestly.
