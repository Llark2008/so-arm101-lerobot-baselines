# Setup Notes

Use this file as the reproducibility record for the local SO-ARM101 setup.

## Hardware

| Item | Value |
|---|---|
| Robot arm | SO-ARM101 / SO-101 |
| Leader device | SO-ARM101 / SO-101 leader arm |
| Motors | TODO |
| Power supply | TODO |
| Camera | OpenCV-0, configured as `front`; observed frame size `640x360` |
| Computer | TODO |
| OS | TODO |
| Table/workspace | TODO |
| Task object | TODO |
| Target box/bowl | TODO |

## Software

| Item | Version / Notes |
|---|---|
| Python | TODO |
| LeRobot | 0.4.4 |
| PyTorch | 2.7.1 |
| Feetech SDK | feetech-servo-sdk 1.0.0 |
| Camera backend | OpenCV camera index 0 |
| Hugging Face account/repo | `Llark/so-arm101-pick-place-v0`, `Llark/so-arm101-pick-place-v0-20`, `Llark/so-arm101-pick-place-v1-50` |

## Device Ports

| Device | Port | Stable? | Notes |
|---|---|---|---|
| follower arm | `/dev/tty.usbmodem5B140341201` | TODO | calibrated successfully |
| leader arm/controller | `/dev/tty.usbmodem5B141139861` | TODO | calibrated successfully |
| camera | OpenCV index `0` | TODO | configured as `front`, observed `640x360` during first record attempt |

## Smoke Recording Notes

| Date | Command / Dataset | Result | Notes |
|---|---|---|---|
| 2026-06-29 | `dataset_smoke_2`, `Llark/so-arm101-pick-place-smoke` | failed before episode recording | follower gripper motor id 6 reported `[RxPacketError] Input voltage error`; OpenCV-0 produced `640x360` frames while config expected `640x480` |
| 2026-06-29 | `dataset_smoke_retry_2`, `Llark/so-arm101-pick-place-smoke-retry` | success | 2 episodes, 777 frames, 30 FPS, `640x360` front camera video; episode lengths 402 and 375 frames |

## Dataset Recording Notes

| Date | Dataset | Result | Notes |
|---|---|---|---|
| 2026-06-29 | `Llark/so-arm101-pick-place-v0-20` | success | 20 episodes, 7572 frames, 30 FPS, `640x360` front camera video, 46 MB local size; end-frame montage shows object inside box for all 20 episodes |

## Calibration Record

| Date | Robot ID | Calibration status | Notes |
|---|---|---|---|
| 2026-06-28 | `so101_follower` | success | follower arm calibrated on `/dev/tty.usbmodem5B140341201` |
| 2026-06-28 | `so101_leader` | success | leader arm calibrated on `/dev/tty.usbmodem5B141139861` |

## Workspace Layout

Add a top-down photo or diagram in `media/` and link it here.

| Element | Position Rule |
|---|---|
| robot base | TODO |
| camera | TODO |
| cube initial position | TODO |
| target box | TODO |
| lighting | TODO |

## Week 0 Acceptance Criteria

- [x] Arm can be calibrated.
- [x] Teleoperation starts reliably.
- [x] Camera stream is stable.
- [x] Five consecutive teleoperated pick-and-place attempts succeed.
- [ ] A 30-second teleoperation video is saved.
- [ ] Workspace photo is saved.
