# Troubleshooting

## Robot Does Not Move

- Check power supply.
- Check USB connection.
- Check `ROBOT_PORT` and `TELEOP_PORT`.
- Confirm the arm is calibrated.
- Try a dry-run command first and inspect all CLI arguments.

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
