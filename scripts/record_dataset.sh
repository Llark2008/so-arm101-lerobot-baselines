#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

DATASET_NAME="${1:-dataset_v0_20_fixed}"
NUM_EPISODES="${2:-20}"
RESUME_RECORDING="${RESUME:-false}"

require_var ROBOT_PORT
require_var ROBOT_ID
require_var TELEOP_PORT
require_var TELEOP_ID
require_var DATASET_REPO_ID

camera_arg=""
if [[ -n "${ROBOT_CAMERAS:-}" ]]; then
  camera_arg=" --robot.cameras='${ROBOT_CAMERAS}'"
fi

cmd="${LEROBOT_RECORD_CMD:-lerobot-record} \
  --robot.type=${ROBOT_TYPE:-so101_follower} \
  --robot.port=${ROBOT_PORT} \
  --robot.id=${ROBOT_ID} \
  --teleop.type=${TELEOP_TYPE:-so101_leader} \
  --teleop.port=${TELEOP_PORT} \
  --teleop.id=${TELEOP_ID} \
  ${camera_arg} \
  --dataset.repo_id=${DATASET_REPO_ID} \
  --dataset.num_episodes=${NUM_EPISODES} \
  --dataset.single_task='${TASK_DESCRIPTION:-Pick up the cube and place it into the box}' \
  --dataset.episode_time_s=${EPISODE_TIME_S:-20} \
  --dataset.reset_time_s=${RESET_TIME_S:-10} \
  --dataset.fps=${FPS:-30} \
  --dataset.push_to_hub=false \
  --resume=${RESUME_RECORDING} \
  --play_sounds=${PLAY_SOUNDS:-false} \
  --display_data=true"

echo "Dataset label: ${DATASET_NAME}"
echo "Resume existing dataset: ${RESUME_RECORDING}"
if [[ "${RESUME_RECORDING}" == "true" ]]; then
  echo "In resume mode, the episode count means additional episodes to record in this run."
fi
echo "Recording controls:"
echo "  Right arrow: finish the current episode or reset phase early."
echo "  Left arrow: discard and rerecord the current episode."
echo "  Esc: stop the whole recording session."
echo "Watch the terminal for keypress messages; Rerun does not show an episode-complete banner."
echo "Voice prompts: ${PLAY_SOUNDS:-false}"
run_cmd "${cmd}"

echo "After recording, update results/data_log.csv for every episode."
