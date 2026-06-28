#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

require_var ROBOT_PORT
require_var ROBOT_ID

cmd="${LEROBOT_CALIBRATE_CMD:-lerobot-calibrate} \
  --robot.type=${ROBOT_TYPE:-so101_follower} \
  --robot.port=${ROBOT_PORT} \
  --robot.id=${ROBOT_ID}"

run_cmd "${cmd}"
