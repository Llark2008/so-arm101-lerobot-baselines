# SO-ARM101 LeRobot Baselines

Version 0.1: SO-ARM101 real-robot imitation learning reproduction and baseline comparison.

This project is a reproduction-first study. The goal is not to propose a new algorithm, but to complete and document a modern robot learning pipeline on a real SO-ARM101/SO-101 arm:

```text
hardware calibration -> teleoperation -> dataset collection -> policy training -> real deployment -> repeated evaluation -> result presentation
```

## Scope

The first milestone uses one simple tabletop task:

> Pick up a cube and place it into a fixed box.

The required baseline is ACT. Diffusion Policy is treated as a preferred second-model candidate after confirming support in the installed LeRobot version.

## Current Status

| Area | Status |
|---|---|
| Repo scaffold | Created |
| Hardware setup | TODO |
| SO-ARM101 calibration | TODO |
| Teleoperation smoke test | TODO |
| Dataset v0: 20 fixed demos | TODO |
| ACT-20 training | TODO |
| ACT-20 real evaluation | TODO |
| Dataset v1: 50 fixed demos | TODO |
| ACT-50 training | TODO |
| Generalization evaluation | TODO |
| Diffusion Policy check | TODO |

## Planned Results

| Policy | Demos | Fixed Success | Shifted Success | Main Failure Mode | Notes |
|---|---:|---:|---:|---|---|
| ACT | 20 | TODO | TODO | TODO | initial baseline |
| ACT | 50 | TODO | TODO | TODO | main reproduction baseline |
| Diffusion Policy | 50 | TODO | TODO | TODO | optional second model |

## Repository Structure

```text
.
├── README.md
├── docs/
│   ├── setup.md
│   ├── experiment_plan.md
│   ├── step_by_step_guide.md
│   ├── step_by_step_guide_zh.md
│   ├── teleoperation_smoke_test_zh.md
│   ├── data_collection.md
│   ├── evaluation_protocol.md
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
    └── project_report_outline.md
```

## Quick Start

1. Copy `.env.example` to `.env` and fill in robot ports, IDs, Hugging Face repo IDs, and camera settings.
2. Read [docs/setup.md](docs/setup.md) and complete the hardware/software checklist.
3. Run the script templates in dry-run mode first:

```bash
./scripts/calibrate_so101.sh
./scripts/teleoperate_smoke_test.sh
./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

4. When the printed commands look correct, run with `DRY_RUN=0`.

```bash
DRY_RUN=0 ./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

5. Follow [docs/step_by_step_guide.md](docs/step_by_step_guide.md) week by week. 中文版见 [docs/step_by_step_guide_zh.md](docs/step_by_step_guide_zh.md)。

## Minimum Completion Standard

- SO-ARM101 can be calibrated and teleoperated reliably.
- One cube pick-and-place task is completed.
- At least 50 successful demonstrations are collected.
- ACT is trained and evaluated on the real robot.
- At least 20 real evaluation trials are recorded.
- 20-demo vs 50-demo ACT comparison is reported.
- Success rates, failure taxonomy, README, and demo videos are prepared.

## Data and Model Storage

Keep this repository small:

- Put code, configs, notes, result CSVs, and short media previews in GitHub.
- Put full datasets and trained model checkpoints on Hugging Face Hub or a release artifact.
- Put long videos on YouTube, Bilibili, Google Drive, or GitHub Releases.

## References

See [docs/references.md](docs/references.md).
