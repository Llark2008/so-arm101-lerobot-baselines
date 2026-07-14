# Media Index

Keep large raw videos outside Git by default. Add links, thumbnails, or small GIF previews here after editing.

## Source Videos

| Source | Local Path | Use |
|---|---|---|
| ACT-20 evaluation | `$HF_LEROBOT_HOME/Llark/eval_act_20_eval/videos/observation.images.front/chunk-000/file-000.mp4` | failure cases and contrast against ACT-50 |
| ACT-50 evaluation | `$HF_LEROBOT_HOME/Llark/eval_act_50_eval/videos/observation.images.front/chunk-000/file-000.mp4` | successful varied-initial-pose rollouts |
| ACT-20 training dataset | `$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v0-20/videos/observation.images.front/chunk-000/` | narrow demonstration examples |
| ACT-50 varied dataset | `$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied/videos/observation.images.front/chunk-000/file-000.mp4` | varied demonstration examples |

## Required Media For Version 0.1

| Asset | Status | Suggested Source | Notes |
|---|---|---|---|
| workspace photo | added | `media/workspace_setup.jpg` | SO-ARM101 follower/leader arms, red target box, power supply, tabletop workspace |
| teleoperation/data demo | extracted | `media/generated/act50_varied_demonstration_ep01.mp4` | front-camera view of a position-varied demonstration |
| narrow-data failure clip | extracted | `media/generated/act20_missed_grasp_trial01.mp4` | ACT-20 failure representative clip |
| ACT-50 success clip | extracted | `media/generated/act50_success_trial01.mp4` | ACT-50 successful varied-initial-pose rollout |
| result comparison graphic | extracted | `media/generated/result_comparison.png` | ACT-20 7/20 vs ACT-50 20/20 |
| final summary demo | generated | [GitHub Release asset](https://github.com/Llark2008/so-arm101-lerobot-baselines/releases/download/v0.1.0/v0_1_summary_demo.mp4) | 2:52 silent summary video; local MP4 is ignored by Git |

## Source Photos

| Asset | Path | Notes |
|---|---|---|
| Workspace setup original | `media/source/workspace_setup_original.jpg` | original phone photo, 4032x3024 |
| Workspace setup preview | `media/workspace_setup.jpg` | compressed 1600x1200 version for README/report use |

## Generated Preview Assets

| Asset | Path | Notes |
|---|---|---|
| ACT-20 failure MP4 | `media/generated/act20_missed_grasp_trial01.mp4` | 11.8s, 640x360 |
| ACT-20 failure GIF | `media/generated/act20_missed_grasp_trial01.gif` | 480x270 preview |
| ACT-20 thumbnail | `media/generated/act20_missed_grasp_thumbnail.jpg` | README or slide thumbnail |
| ACT-50 success MP4 | `media/generated/act50_success_trial01.mp4` | 14.9s, 640x360 |
| ACT-50 success GIF | `media/generated/act50_success_trial01.gif` | 480x270 preview |
| ACT-50 thumbnail | `media/generated/act50_success_thumbnail.jpg` | README or slide thumbnail |
| ACT-50 varied demonstration MP4 | `media/generated/act50_varied_demonstration_ep01.mp4` | 15.0s, extracted from the varied dataset |
| ACT-20 vs ACT-50 side-by-side MP4 | `media/generated/act20_vs_act50_side_by_side.mp4` | 11.8s comparison preview |
| Result comparison graphic | `media/generated/result_comparison.png` | static result card |
| Version 0.1 summary demo MP4 | `media/generated/v0_1_summary_demo.mp4` | 2:52 final local demo draft; ignored by Git |
| Version 0.1 summary thumbnail | `media/generated/v0_1_summary_thumbnail.jpg` | README/report preview thumbnail |

## Recommended Clips

Use short clips rather than long raw videos:

| Clip | Length | Content |
|---|---:|---|
| `teleop_collection_demo` | 10-20s | use `act50_varied_demonstration_ep01.mp4` as a front-camera demonstration example |
| `act20_missed_grasp` | 8-15s | use `act20_missed_grasp_trial01.mp4` |
| `act20_low_recovery_risk` | 8-15s | optional; extract from ACT-20 evaluation if needed |
| `act50_success_varied_pose_1` | 8-15s | use `act50_success_trial01.mp4` |
| `act50_success_varied_pose_2` | 8-15s | optional; extract another ACT-50 episode if needed |
| `act50_result_montage` | 15-30s | quick montage of several successful ACT-50 trials |

## Suggested 2-3 Minute Video Structure

| Time | Content |
|---:|---|
| 0:00-0:15 | project title and hardware setup |
| 0:15-0:35 | teleoperation data collection |
| 0:35-0:55 | ACT policy and dataset overview |
| 0:55-1:25 | ACT-20 failures and failure taxonomy |
| 1:25-2:00 | ACT-50 successful varied-initial-pose rollouts |
| 2:00-2:25 | result table: 7/20 to 20/20 |
| 2:25-2:45 | takeaway: data coverage improved reliability |
| 2:45-3:00 | limitations and next steps |

## Export Guidance

- Keep raw MP4s outside Git.
- Commit only small GIFs, thumbnails, or compressed preview clips if needed.
- Name edited assets with policy and result context, for example `act20_missed_grasp.gif` and `act50_success_varied_pose.gif`.
- If publishing the full video, place the long video on YouTube, Bilibili, Google Drive, or a GitHub Release and link it here.
- Rebuild the local summary video with `./scripts/build_summary_video.sh`.
