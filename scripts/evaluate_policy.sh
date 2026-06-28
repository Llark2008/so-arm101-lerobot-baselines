#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

RUN_NAME="${1:-act_20_eval}"

require_var ROBOT_PORT
require_var ROBOT_ID
require_var POLICY_PATH

camera_arg=""
if [[ -n "${ROBOT_CAMERAS:-}" ]]; then
  camera_arg=" --robot.cameras='${ROBOT_CAMERAS}'"
fi

cmd="${LEROBOT_EVAL_CMD:-lerobot-eval} \
  --robot.type=${ROBOT_TYPE:-so101_follower} \
  --robot.port=${ROBOT_PORT} \
  --robot.id=${ROBOT_ID} \
  ${camera_arg} \
  --policy.path=${POLICY_PATH} \
  --eval.n_episodes=${EVAL_TRIALS:-20} \
  --eval.episode_time_s=${EPISODE_TIME_S:-20} \
  --display_data=true"

echo "Evaluation run: ${RUN_NAME}"
run_cmd "${cmd}"

echo "After evaluation, update the matching CSV in results/."
