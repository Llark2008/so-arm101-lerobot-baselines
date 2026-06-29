# Troubleshooting

## Robot Does Not Move

- Check power supply.
- Check USB connection.
- Check `ROBOT_PORT` and `TELEOP_PORT`.
- Confirm the arm is calibrated.
- Try a dry-run command first and inspect all CLI arguments.

## Recording Stops Before the First Episode

If `lerobot-record` says `Stop recording` immediately and the traceback contains:

```text
Failed to write 'Return_Delay_Time' on id_=6 ... [RxPacketError] Input voltage error!
```

then recording did not actually start. For SO-101 follower arms in this project, motor id 6 is the `gripper`. This is a hardware or power condition reported by the Feetech servo, not a dataset parameter issue.

Do this before retrying:

- Stop recording and power down the follower arm.
- Remove any object from the gripper and make sure the gripper is not forced against its mechanical end stop.
- Check the follower power supply, current limit, USB/power cable, and controller board connection.
- Check the gripper servo cable and the daisy-chain connection near the wrist/gripper.
- Power-cycle the follower arm and retry teleoperation before running dataset recording.

The follow-up `There is no status packet` message can be a cleanup-side effect after the first voltage error. Treat the first `Input voltage error` line as the root error.

## Teleoperation Feels Delayed

- Lower camera resolution or FPS.
- Close other heavy processes.
- Confirm USB hub bandwidth is sufficient.
- Check whether video display is slowing control.

## Gripper Misses the Object

- Mark a fixed initial object position on the table.
- Check whether the gripper closes too early or too late.
- Review demonstrations for inconsistent grasp approach angles.
- Add targeted demonstrations that correct the specific miss pattern.

## Object Drops During Transfer

- Check gripper closing strength and timing.
- Use a lighter or more grippable object for Version 0.1.
- Avoid slippery objects in the first reproduction stage.

## Policy Overfits Fixed Position

- Confirm the fixed-position baseline first.
- Add light generalization evaluation.
- Collect a later dataset with deliberate small position variations.

## Camera Problems

- Fix camera mount mechanically.
- Avoid auto-focus changes if possible.
- Keep lighting stable.
- Watch for gripper or arm occluding the object at grasp time.
- If OpenCV reports `frame width=640 or height=360 do not match configured width=640 or height=480`, update `.env` so `CAMERA_HEIGHT=360` and the `ROBOT_CAMERAS` JSON also uses `"height": 360`.

## Training Fails

- Confirm the dataset can be loaded and visualized.
- Confirm image keys and state/action dimensions match the policy config.
- Start with ACT before adding Diffusion Policy.
- Reduce batch size if GPU or MPS memory is insufficient.

## Real Evaluation Is Unsafe

- Stop the run.
- Re-test teleoperation.
- Shorten the episode.
- Reduce action speed if configurable.
- Do not continue learned rollouts until the unsafe motion is understood.
