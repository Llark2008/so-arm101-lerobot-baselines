#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

require_var ROBOT_PORT
require_var ROBOT_ID
require_var TELEOP_PORT
require_var TELEOP_ID

camera_arg=""
if [[ -n "${ROBOT_CAMERAS:-}" ]]; then
  camera_arg=" --robot.cameras='${ROBOT_CAMERAS}'"
fi

cmd="${LEROBOT_TELEOPERATE_CMD:-lerobot-teleoperate} \
  --robot.type=${ROBOT_TYPE:-so101_follower} \
  --robot.port=${ROBOT_PORT} \
  --robot.id=${ROBOT_ID} \
  --teleop.type=${TELEOP_TYPE:-so101_leader} \
  --teleop.port=${TELEOP_PORT} \
  --teleop.id=${TELEOP_ID} \
  ${camera_arg} \
  --display_data=true"

run_cmd "${cmd}"
