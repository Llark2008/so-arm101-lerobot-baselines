# Reproducing Real-World Imitation Learning on SO-ARM101 with LeRobot

## Executive Summary

This project reproduces an end-to-end real-robot imitation learning pipeline on a low-cost SO-ARM101 / SO-101 robot arm using LeRobot. The pipeline covers hardware calibration, teleoperation, dataset collection, ACT policy training, real-robot deployment, repeated evaluation, and failure analysis.

The main result is data-centric. An ACT policy trained on 20 narrow fixed-position demonstrations achieved 7/20 success in real-robot evaluation. After collecting a 50-demonstration dataset with varied cube orientations, minor setup variation, and recovery-style demonstrations, the ACT policy achieved 20/20 success in the reviewed primary evaluation.

This does not establish a new algorithmic contribution. It shows that, for this SO-ARM101 pick-and-place task, early failures were largely caused by insufficient demonstration coverage rather than ACT being unusable for the task.

## 1. Introduction

Low-cost robot arms make real-world robot learning more accessible, but reproducing a modern imitation learning pipeline still requires careful systems work. The objective of Version 0.1 is therefore not to introduce a new model, but to complete a closed-loop reproduction:

```text
calibration -> teleoperation -> dataset -> training -> real deployment -> evaluation -> result reporting
```

The target task is a simple tabletop pick-and-place routine: pick up a cube and place it into a red box/tray. This task is intentionally simple enough to support repeated real-world evaluation and failure inspection.

## 2. Hardware And Setup

The real-robot setup uses:

| Component | Setup |
|---|---|
| Robot | SO-ARM101 / SO-101 follower arm |
| Teleoperation | SO-101 leader arm |
| Camera | fixed OpenCV RGB camera |
| Image resolution | 640x360 |
| Control/data frequency | 30 FPS |
| Task object | small cube/block |
| Target | fixed red box/tray |

![Workspace setup](../media/workspace_setup.jpg)

Both follower and leader arms were calibrated before data collection. The follower arm was controlled by the learned policy during rollout episodes. During evaluation reset phases, the leader arm was connected so the operator could return the robot and environment to the intended start state.

## 3. Task And Datasets

The task is:

```text
Pick up the cube and place it into the red box/tray.
```

Two datasets were collected:

| Dataset | Repo ID | Episodes | Frames | Purpose |
|---|---|---:|---:|---|
| ACT-20 narrow | `Llark/so-arm101-pick-place-v0-20` | 20 | 7,572 | first baseline on a narrow fixed-position setup |
| ACT-50 varied | `Llark/so-arm101-pick-place-v1-50-varied` | 50 | 23,401 | improved dataset with pose variation and recovery behavior |

The first dataset mostly covered one nominal configuration. The second dataset added varied cube orientations, minor setup variation, and demonstrations that included lifting and re-aligning after imperfect approach conditions. This was designed after the ACT-20 evaluation showed strong sensitivity to initial placement.

## 4. Policy

The baseline policy is ACT, Action Chunking Transformer. The policy takes one RGB camera observation and the robot state, then predicts a chunk of future low-level actions.

The trained ACT configuration used:

| Item | Value |
|---|---|
| Visual backbone | ResNet-18 |
| State dimension | 6 |
| Action dimension | 6 |
| Transformer model dimension | 512 |
| Action chunk size | 100 |
| VAE latent dimension | 32 |
| Training steps | 100,000 |
| Batch size | 8 |
| Approximate parameter/buffer count | 51.7M |

Training was performed on a Mac Studio using MPS acceleration. Deployment and evaluation were performed on the machine connected to the SO-ARM101 hardware.

## 5. Evaluation Protocol

A trial is counted as successful if:

- the robot grasps the object,
- the object is placed inside the target box/tray,
- the object remains inside the target at the end of the episode,
- no human intervention is required during the rollout,
- no unsafe collision invalidates the trial.

The ACT-20 evaluation used a fixed-position condition. The ACT-50 evaluation used `varied_initial_pose`: the first frames already contained different cube orientations and minor setup variation. A stricter separate out-of-distribution shifted-position benchmark was not run in Version 0.1.

## 6. Results

| Policy | Training Data | Evaluation Condition | Trials | Success |
|---|---|---|---:|---:|
| ACT | 20 narrow fixed-position demos | fixed | 20 | 7/20 (35%) |
| ACT | 50 position-varied demos | varied initial pose/orientation | 20 | 20/20 (100%) |

The ACT-20 model could sometimes complete the task, including a few rollouts where it recovered after an initial miss. However, most failures were missed grasps caused by poor centering on the cube.

The ACT-50 model succeeded in all 20 reviewed primary evaluation trials. In the keyframe review, each rollout ended with the object inside the red box/tray. No primary failure type was observed in this evaluation.

## 7. Failure Analysis

The main ACT-20 failure mode was position-sensitive missed grasp:

- Small changes in cube or box placement caused the gripper to approach off-center.
- The side of the gripper pressed the cube instead of enclosing it.
- After a first miss, some rollouts continued from a low pose toward the target, risking collision with the red box/tray.

This analysis motivated the ACT-50 dataset. The added demonstrations covered more initial pose variation and included recovery-style behavior where the gripper lifts, re-aligns, grasps, lifts again, and then places the object.

## 8. Discussion

The main lesson is that dataset coverage mattered more than simply selecting a more complex model. The ACT-20 result exposed a narrow-distribution failure: the model learned a nominal behavior but did not reliably center the gripper when the setup changed. The ACT-50 dataset directly addressed that gap, and the real-robot success rate improved from 35% to 100% in the reviewed primary evaluation.

This result is useful because it gives a concrete baseline for future work. Before adding new policies such as Diffusion Policy or SmolVLA, the project now has a working real-robot pipeline and a documented failure taxonomy.

## 9. Limitations

This Version 0.1 result has clear limits:

- The task is simple and single-object.
- The setup uses one fixed RGB camera.
- The ACT-50 evaluation includes in-protocol variation, but not a separately controlled out-of-distribution shifted-position benchmark.
- The dataset is still small by robot learning standards.
- The result depends on a stable physical setup, camera placement, lighting, and hardware calibration.
- Diffusion Policy and VLA baselines have not yet been run.

## 10. Version 0.1 Packaging Status

The current Version 0.1 result has been packaged into the repository:

1. The README highlights the headline result, workspace setup photo, GIF previews, and result graphic.
2. The report records the hardware setup, datasets, ACT configuration, evaluation protocol, results, failure analysis, and limitations.
3. The media package includes a workspace photo, ACT-20 failure preview, ACT-50 success preview, result graphic, and a locally generated 2:52 summary demo video.
4. The release checklist records what should be committed and what should remain local or be uploaded as a release/video artifact.

The next technical direction is intentionally deferred until after this Version 0.1 package is reviewed.

## Reproducibility Pointers

Important project files:

- Setup: `docs/setup.md`
- Data collection protocol: `docs/data_collection.md`
- Evaluation protocol: `docs/evaluation_protocol.md`
- ACT-20 failure analysis: `docs/failure_analysis_act20.md`
- Version 0.1 release checklist: `docs/v0_1_release_checklist.md`
- Result summary: `results/summary_table.md`
- ACT-20 trial log: `results/act_20_eval.csv`
- ACT-50 trial log: `results/act_50_eval.csv`
