#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

RUN_NAME="${1:-act_20_eval}"

require_var ROBOT_PORT
require_var ROBOT_ID
require_var POLICY_PATH

if [[ -z "${EVAL_DATASET_REPO_ID:-}" ]]; then
  require_var HF_USER
  EVAL_DATASET_REPO_ID="${HF_USER}/eval_${RUN_NAME}"
fi

camera_arg=""
if [[ -n "${ROBOT_CAMERAS:-}" ]]; then
  camera_arg=" --robot.cameras='${ROBOT_CAMERAS}'"
fi

teleop_arg=""
if [[ "${EVAL_USE_TELEOP_RESET:-true}" == "true" ]]; then
  require_var TELEOP_PORT
  teleop_arg=" --teleop.type=${TELEOP_TYPE:-so101_leader} --teleop.port=${TELEOP_PORT} --teleop.id=${TELEOP_ID:-so101_leader}"
fi

cmd="${LEROBOT_RECORD_CMD:-lerobot-record} \
  --robot.type=${ROBOT_TYPE:-so101_follower} \
  --robot.port=${ROBOT_PORT} \
  --robot.id=${ROBOT_ID} \
  ${camera_arg} \
  ${teleop_arg} \
  --policy.path=${POLICY_PATH} \
  --policy.device=${POLICY_DEVICE:-${TRAIN_DEVICE:-mps}} \
  --dataset.repo_id=${EVAL_DATASET_REPO_ID} \
  --dataset.num_episodes=${EVAL_TRIALS:-20} \
  --dataset.single_task='${TASK_DESCRIPTION:-Pick up the cube and place it into the box}' \
  --dataset.episode_time_s=${EVAL_EPISODE_TIME_S:-${EPISODE_TIME_S:-20}} \
  --dataset.reset_time_s=${EVAL_RESET_TIME_S:-${RESET_TIME_S:-10}} \
  --dataset.fps=${FPS:-30} \
  --dataset.push_to_hub=false \
  --resume=${RESUME_EVAL:-false} \
  --play_sounds=${PLAY_SOUNDS:-false} \
  --display_data=true"

echo "Evaluation run: ${RUN_NAME}"
echo "Evaluation dataset: ${EVAL_DATASET_REPO_ID}"
echo "Policy path: ${POLICY_PATH}"
if [[ "${EVAL_USE_TELEOP_RESET:-true}" == "true" ]]; then
  echo "Reset control: teleop leader (${TELEOP_TYPE:-so101_leader} on ${TELEOP_PORT})"
else
  echo "Reset control: none. The robot will stay at its last policy pose during reset."
fi
echo "Controls:"
echo "  Right arrow: finish the current rollout or reset phase early."
echo "  Left arrow: discard and rerun the current rollout."
echo "  Esc: stop the whole evaluation session."
run_cmd "${cmd}"

echo "After evaluation, update the matching CSV in results/."
