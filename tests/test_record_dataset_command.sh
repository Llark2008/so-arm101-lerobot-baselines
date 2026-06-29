#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

output="$(
  DRY_RUN=1 \
  LEROBOT_RECORD_CMD=lerobot-record \
  ROBOT_TYPE=so101_follower \
  ROBOT_PORT=/dev/test_follower \
  ROBOT_ID=test_follower \
  TELEOP_TYPE=so101_leader \
  TELEOP_PORT=/dev/test_leader \
  TELEOP_ID=test_leader \
  DATASET_REPO_ID=Llark/test-dataset \
  TASK_DESCRIPTION="Pick up the cube and place it into the box" \
  EPISODE_TIME_S=20 \
  PLAY_SOUNDS=true \
  ROBOT_CAMERAS='{"front": {"type": "opencv", "index_or_path": 0, "width": 640, "height": 480, "fps": 30}}' \
  "${ROOT_DIR}/scripts/record_dataset.sh" dataset_v0_20_fixed 1
)"

if [[ "${output}" != *"--dataset.single_task='Pick up the cube and place it into the box'"* ]]; then
  echo "Expected record command to include --dataset.single_task from TASK_DESCRIPTION" >&2
  echo "${output}" >&2
  exit 1
fi

if [[ "${output}" != *"--dataset.episode_time_s=20"* ]]; then
  echo "Expected record command to use the default 20 second episode time" >&2
  echo "${output}" >&2
  exit 1
fi

if [[ "${output}" != *"--dataset.reset_time_s=10"* ]]; then
  echo "Expected record command to use the default 10 second reset time" >&2
  echo "${output}" >&2
  exit 1
fi

if [[ "${output}" != *"--resume=false"* ]]; then
  echo "Expected record command to default to non-resume mode" >&2
  echo "${output}" >&2
  exit 1
fi

if [[ "${output}" != *"--play_sounds=true"* ]]; then
  echo "Expected record command to respect PLAY_SOUNDS=true" >&2
  echo "${output}" >&2
  exit 1
fi

resume_output="$(
  DRY_RUN=1 \
  LEROBOT_RECORD_CMD=lerobot-record \
  ROBOT_TYPE=so101_follower \
  ROBOT_PORT=/dev/test_follower \
  ROBOT_ID=test_follower \
  TELEOP_TYPE=so101_leader \
  TELEOP_PORT=/dev/test_leader \
  TELEOP_ID=test_leader \
  DATASET_REPO_ID=Llark/test-dataset \
  TASK_DESCRIPTION="Pick up the cube and place it into the box" \
  EPISODE_TIME_S=20 \
  RESUME=true \
  "${ROOT_DIR}/scripts/record_dataset.sh" dataset_v0_20_fixed 17
)"

if [[ "${resume_output}" != *"--dataset.num_episodes=17"* ]]; then
  echo "Expected resume command to record the requested number of additional episodes" >&2
  echo "${resume_output}" >&2
  exit 1
fi

if [[ "${resume_output}" != *"--resume=true"* ]]; then
  echo "Expected resume command to include --resume=true" >&2
  echo "${resume_output}" >&2
  exit 1
fi

if [[ "${resume_output}" != *"--play_sounds=false"* ]]; then
  echo "Expected record command to default voice prompts off when PLAY_SOUNDS is unset" >&2
  echo "${resume_output}" >&2
  exit 1
fi
