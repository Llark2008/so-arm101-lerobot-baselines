# Step-by-Step Guide

This is the operational checklist for Version 0.1.

## 0. Before Moving the Robot

1. Clear the table.
2. Confirm the power supply is stable.
3. Confirm no cable is inside the robot workspace.
4. Fix the camera in one position.
5. Put the box and cube in their marked positions.
6. Keep one hand near the emergency stop or power switch.

Do not run a learned policy until manual teleoperation has been stable.

## 1. Fill Local Environment Variables

Copy `.env.example` to `.env` and fill:

- `ROBOT_PORT`
- `TELEOP_PORT`
- `ROBOT_ID`
- `TELEOP_ID`
- `DATASET_REPO_ID`
- `TRAIN_DEVICE`

Keep `DRY_RUN=1` until the printed commands look correct.

## 2. Calibrate

Run:

```bash
./scripts/calibrate_so101.sh
```

When the dry-run command is correct:

```bash
DRY_RUN=0 ./scripts/calibrate_so101.sh
```

Record calibration details in `docs/setup.md`.

## 3. Teleoperation Smoke Test

Run:

```bash
./scripts/teleoperate_smoke_test.sh
```

Pass condition:

- 5 consecutive successful teleoperated pick-and-place attempts.
- No table collision.
- No severe camera occlusion.
- No obvious action delay that makes control unsafe.

Save a 30-second video for the README/media section.

## 4. Collect Dataset v0: 20 Fixed Demos

Run:

```bash
./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

Then run with `DRY_RUN=0` when ready.

For every episode, fill one row in `results/data_log.csv`.

Only successful demos are required for Version 0.1 training. Failed attempts should still be saved or linked as failure evidence.

## 5. Train ACT-20

Run:

```bash
./scripts/train_act.sh act_20demos
```

Expected output:

- A trained ACT checkpoint under `outputs/act_20demos/`.
- Training logs or loss curves if available.

## 6. Evaluate ACT-20 on the Real Robot

Run:

```bash
POLICY_PATH=outputs/act_20demos/checkpoints/last/pretrained_model ./scripts/evaluate_policy.sh act_20_eval
```

Run 20 real trials. Fill `results/act_20_eval.csv`.

Each trial must have:

- success label
- failure type if failed
- notes
- optional video path

## 7. Collect Dataset v1: 50 Fixed Demos

Collect 30 more successful demos, or recollect a clean 50-demo dataset.

Recommended naming:

```text
dataset_v1_50_fixed
```

Update `results/data_log.csv`.

## 8. Train and Evaluate ACT-50

Run:

```bash
./scripts/train_act.sh act_50demos
POLICY_PATH=outputs/act_50demos/checkpoints/last/pretrained_model ./scripts/evaluate_policy.sh act_50_eval
```

Fill `results/act_50_eval.csv`.

Compare ACT-20 vs ACT-50 in `results/summary_table.md`.

## 9. Light Generalization Evaluation

Use the best ACT checkpoint so far.

Evaluate:

| Condition | Trials |
|---|---:|
| fixed position | 20 |
| left shift 2-3 cm | 10 |
| right shift 2-3 cm | 10 |
| front/back shift 2-3 cm | 10 |
| same-size color change | 10 |
| light change | 10 |

Fill `results/generalization_eval.csv`.

## 10. Second Policy Check

Only after ACT-50 is evaluated:

1. Check whether your installed LeRobot version supports Diffusion Policy training and evaluation.
2. If yes, run `./scripts/train_diffusion.sh diffusion_50demos`.
3. Evaluate with the same protocol as ACT-50.
4. If no, document the blocker in `results/summary_table.md` and keep Diffusion Policy as Version 0.2 work.

## 11. Prepare the First Public Result

Update:

- `README.md`
- `results/summary_table.md`
- `media/README.md`
- `report/project_report_outline.md`

Do not hide failures. A clear failure taxonomy makes the project more credible.
