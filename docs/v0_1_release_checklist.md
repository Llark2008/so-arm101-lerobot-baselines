# Version 0.1 Release Checklist

This checklist closes Version 0.1 as a reproduction and baseline study, before choosing the next technical direction.

## Release Claim

Version 0.1 reproduces an end-to-end LeRobot-style imitation learning pipeline on SO-ARM101:

```text
hardware calibration -> teleoperation -> dataset collection -> ACT training -> real deployment -> repeated evaluation -> result presentation
```

The main finding is data-centric: expanding from 20 narrow demonstrations to 50 position-varied demonstrations improved real-robot ACT evaluation from 7/20 to 20/20 in the reviewed primary evaluations.

## Evidence Files

| Evidence | File |
|---|---|
| Main project README | `README.md` |
| Report draft | `report/project_report.md` |
| ACT-20 trial log | `results/act_20_eval.csv` |
| ACT-50 trial log | `results/act_50_eval.csv` |
| Result summary | `results/summary_table.md` |
| ACT-20 failure analysis | `docs/failure_analysis_act20.md` |
| Media index | `media/README.md` |

## Media Package

| Asset | Path | Git Policy |
|---|---|---|
| Workspace setup photo | `media/workspace_setup.jpg` | commit |
| Result comparison graphic | `media/generated/result_comparison.png` | commit |
| Short GIF previews | `media/generated/*.gif` | commit if size is acceptable |
| Summary demo thumbnail | `media/generated/v0_1_summary_thumbnail.jpg` | commit |
| Summary demo video | `media/generated/v0_1_summary_demo.mp4` | 2:52, 14MB; keep local or upload to Release/video host |
| Raw source media | `media/source/` and local LeRobot cache | do not commit |

## Pre-Publish Checks

- [x] README headline result matches `results/summary_table.md`.
- [x] Report result table matches `results/act_20_eval.csv` and `results/act_50_eval.csv`.
- [x] Media links render locally.
- [x] MP4 files are not staged into Git by accident.
- [x] `datasets/`, `outputs/`, `checkpoints/`, and Hugging Face cache artifacts are not staged.
- [x] The README states the ACT-50 evaluation is varied-initial-pose, not a separate OOD shifted-position benchmark.
- [x] The limitation section clearly says this is not a new algorithmic contribution.

## Verification Performed On 2026-07-04

| Check | Result |
|---|---|
| Summary demo generated | `media/generated/v0_1_summary_demo.mp4`, 171.7s, about 14MB |
| Summary thumbnail generated | `media/generated/v0_1_summary_thumbnail.jpg`, 1280x720 |
| Summary demo visual spot check | contact sheet contains workspace, data demo, ACT-20 contrast, ACT-50 success, result table, and limitation slide |
| MP4 Git policy | `*.mp4` ignores the local summary demo and generated MP4 clips |
| Raw media policy | `media/source/` is ignored |
| Local notes policy | `.obsidian/` is ignored |
| Large workspace files | only ignored/local artifacts exceed 10MB |

## Video Layout Fix On 2026-07-05

The first generated summary demo had overflowing text on long slide lines. The root cause was that `ffmpeg drawtext` does not automatically wrap text, so long lines could produce a negative centered `x` coordinate and be clipped by the 1280x720 frame.

The video builder now uses smaller slide text and manual line breaks for long slides. Verification frames were extracted from the title, pipeline, takeaway, and limitation slides, and a 3x3 contact sheet was generated to confirm the updated text stays inside the frame.

## Current Version 0.1 Scope

Included:

- SO-ARM101 follower and SO-101 leader calibration.
- Real teleoperation data collection.
- ACT training on 20-demo and 50-demo datasets.
- Real robot evaluation for both policies.
- Failure analysis for the narrow-data ACT-20 baseline.
- Workspace photo, short clips, result graphic, and summary demo draft.

Deferred:

- Diffusion Policy baseline.
- SmolVLA or VLA experiments.
- Separate left/right/front/back out-of-distribution shifted-position benchmark.
- Failure recovery mechanism.
- Larger multi-task dataset.
