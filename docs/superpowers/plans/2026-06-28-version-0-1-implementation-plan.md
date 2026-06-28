# Version 0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and execute the Version 0.1 SO-ARM101 LeRobot reproduction baseline project.

**Architecture:** The repo separates public-facing documentation, operational instructions, command templates, experiment configs, result logs, media links, and report material. Robot-running scripts are safe by default through `DRY_RUN=1`.

**Tech Stack:** LeRobot, SO-ARM101/SO-101, shell scripts, YAML configs, CSV result logs, Hugging Face Hub for optional dataset/model storage.

---

### Task 1: Local Setup and Safety Gate

**Files:**
- Modify: `.env`
- Modify: `docs/setup.md`
- Use: `scripts/calibrate_so101.sh`
- Use: `scripts/teleoperate_smoke_test.sh`

- [ ] **Step 1: Create local environment file**

Run:

```bash
cp .env.example .env
```

Expected: `.env` exists and is ignored by Git.

- [ ] **Step 2: Fill hardware variables**

Edit `.env` with robot ports, teleoperation ports, IDs, device, and Hugging Face repo IDs.

- [ ] **Step 3: Dry-run calibration command**

Run:

```bash
./scripts/calibrate_so101.sh
```

Expected: command is printed and not executed.

- [ ] **Step 4: Run calibration**

Run only after checking the printed command:

```bash
DRY_RUN=0 ./scripts/calibrate_so101.sh
```

Expected: robot calibration completes.

- [ ] **Step 5: Run teleoperation smoke test**

Run:

```bash
DRY_RUN=0 ./scripts/teleoperate_smoke_test.sh
```

Expected: 5 consecutive teleoperated pick-and-place attempts succeed.

- [ ] **Step 6: Update setup notes**

Fill hardware, software, port, calibration, and workspace sections in `docs/setup.md`.

### Task 2: Dataset v0 Collection

**Files:**
- Use: `scripts/record_dataset.sh`
- Modify: `results/data_log.csv`
- Modify: `media/README.md`

- [ ] **Step 1: Dry-run dataset recording**

Run:

```bash
./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

Expected: LeRobot record command is printed.

- [ ] **Step 2: Record 20 successful demos**

Run:

```bash
DRY_RUN=0 ./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

Expected: 20 successful demonstrations are collected.

- [ ] **Step 3: Log every episode**

Update `results/data_log.csv` with one row per episode.

- [ ] **Step 4: Add media links**

Update `media/README.md` with data collection and failure-case video links.

### Task 3: ACT-20 Training and Evaluation

**Files:**
- Use: `configs/act_20demos.yaml`
- Use: `scripts/train_act.sh`
- Use: `scripts/evaluate_policy.sh`
- Modify: `results/act_20_eval.csv`

- [ ] **Step 1: Dry-run ACT-20 training**

Run:

```bash
./scripts/train_act.sh act_20demos
```

Expected: ACT training command is printed.

- [ ] **Step 2: Train ACT-20**

Run:

```bash
DRY_RUN=0 ./scripts/train_act.sh act_20demos
```

Expected: checkpoint is written under `outputs/act_20demos/`.

- [ ] **Step 3: Dry-run ACT-20 evaluation**

Run:

```bash
POLICY_PATH=outputs/act_20demos/checkpoints/last/pretrained_model ./scripts/evaluate_policy.sh act_20_eval
```

Expected: evaluation command is printed.

- [ ] **Step 4: Run 20 real trials**

Run with `DRY_RUN=0` only after safety review.

- [ ] **Step 5: Log trial outcomes**

Fill `results/act_20_eval.csv`.

### Task 4: ACT-50 Dataset, Training, and Evaluation

**Files:**
- Use: `configs/act_50demos.yaml`
- Use: `scripts/record_dataset.sh`
- Use: `scripts/train_act.sh`
- Use: `scripts/evaluate_policy.sh`
- Modify: `results/data_log.csv`
- Modify: `results/act_50_eval.csv`
- Modify: `results/summary_table.md`

- [ ] **Step 1: Collect or assemble 50-demo dataset**

Run the recording script as needed and log all episodes.

- [ ] **Step 2: Train ACT-50**

Run:

```bash
DRY_RUN=0 ./scripts/train_act.sh act_50demos
```

Expected: checkpoint is written under `outputs/act_50demos/`.

- [ ] **Step 3: Evaluate ACT-50**

Run 20 real trials with the same protocol as ACT-20.

- [ ] **Step 4: Compare ACT-20 and ACT-50**

Update `results/summary_table.md` with success rates and failure counts.

### Task 5: Generalization Evaluation

**Files:**
- Use: `docs/evaluation_protocol.md`
- Use: `scripts/evaluate_policy.sh`
- Modify: `results/generalization_eval.csv`
- Modify: `results/summary_table.md`

- [ ] **Step 1: Select best ACT checkpoint**

Usually ACT-50 unless ACT-20 unexpectedly performs better.

- [ ] **Step 2: Evaluate all generalization conditions**

Run fixed, shifted, color-change, and light-change trials as documented.

- [ ] **Step 3: Log trial outcomes**

Fill `results/generalization_eval.csv`.

- [ ] **Step 4: Summarize drop-off**

Update `results/summary_table.md` with fixed vs shifted success rates.

### Task 6: Optional Diffusion Policy Comparison

**Files:**
- Use: `configs/diffusion_50demos.yaml`
- Use: `scripts/train_diffusion.sh`
- Use: `scripts/evaluate_policy.sh`
- Modify: `results/diffusion_50_eval.csv`
- Modify: `results/summary_table.md`

- [ ] **Step 1: Confirm local LeRobot support**

Run LeRobot help/version commands and confirm `policy.type=diffusion` is available.

- [ ] **Step 2: Train Diffusion-50 if supported**

Run:

```bash
DRY_RUN=0 ./scripts/train_diffusion.sh
```

- [ ] **Step 3: Evaluate with the same protocol**

Run 20 fixed-position trials and log results.

- [ ] **Step 4: Document blocker if unsupported**

If unsupported, write the blocker in `results/summary_table.md` and keep this as Version 0.2 work.

### Task 7: Public Result Packaging

**Files:**
- Modify: `README.md`
- Modify: `media/README.md`
- Modify: `report/project_report_outline.md`
- Modify: `docs/troubleshooting.md`

- [ ] **Step 1: Fill README status and result tables**

Replace TODO values with final results.

- [ ] **Step 2: Add media links**

Add workspace, teleoperation, success, and failure videos.

- [ ] **Step 3: Draft project report**

Use `report/project_report_outline.md` to write a 4-6 page report.

- [ ] **Step 4: Final reproducibility check**

Confirm no local absolute paths, large raw videos, or private credentials are committed.
