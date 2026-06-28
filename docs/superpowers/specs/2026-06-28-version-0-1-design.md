# Version 0.1 Design: SO-ARM101 LeRobot Reproduction Baselines

## Objective

Build a reproduction-first project structure for running a real SO-ARM101/SO-101 imitation learning pipeline with LeRobot. The project should guide the user from hardware readiness through teleoperation, dataset collection, ACT training, real-robot evaluation, and result presentation.

## Scope

Version 0.1 focuses on one task: cube pick-and-place into a fixed box. The required model is ACT. Diffusion Policy is a preferred optional second model after confirming local LeRobot support.

## Non-Goals

- No new algorithm.
- No RL fine-tuning.
- No SmolVLA/VLA requirement.
- No automatic failure recovery.
- No multi-task benchmark.

## Repository Architecture

- `README.md`: public project overview, status table, quick start, result table.
- `docs/`: operational documentation for setup, data collection, evaluation, troubleshooting, and references.
- `configs/`: experiment configuration templates for ACT-20, ACT-50, and optional Diffusion-50.
- `scripts/`: shell wrappers around LeRobot commands. They default to `DRY_RUN=1` for safety.
- `results/`: CSV templates and summary tables.
- `media/`: index for photos, GIFs, and video links.
- `report/`: project report outline.

## Data Flow

1. User calibrates SO-ARM101 and confirms teleoperation.
2. User collects `dataset_v0_20_fixed`.
3. User trains ACT-20 and evaluates 20 real trials.
4. User collects or extends to `dataset_v1_50_fixed`.
5. User trains ACT-50 and evaluates with the same protocol.
6. User runs light generalization evaluation.
7. Optional: user confirms Diffusion Policy support and trains/evaluates Diffusion-50.
8. User fills result tables and prepares demo/report.

## Safety

All scripts print their commands by default. Learned policies should only be run after calibration and teleoperation pass the documented gates. Real-robot rollout must stop immediately on unsafe motion.

## Success Criteria

- The repository contains enough structure for the user to execute Version 0.1 without inventing the process again.
- The planned files avoid hardcoded local absolute paths.
- The data and evaluation CSVs enforce consistent logging.
- The project explicitly separates required ACT reproduction from optional Diffusion comparison.
