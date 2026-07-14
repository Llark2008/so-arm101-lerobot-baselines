#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

DATASET_ID="${ACT50_DATASET_REPO_ID:-${DATASET_REPO_ID:-}}"

if [[ -z "${DATASET_ID}" ]]; then
  echo "Missing dataset repo id. Fill ACT50_DATASET_REPO_ID or DATASET_REPO_ID." >&2
  exit 1
fi

echo "Before running this, verify your installed LeRobot version supports --policy.type=diffusion."

cmd="${LEROBOT_TRAIN_CMD:-lerobot-train} \
  --dataset.repo_id=${DATASET_ID} \
  --policy.type=diffusion \
  --policy.device=${TRAIN_DEVICE:-mps} \
  --policy.push_to_hub=${POLICY_PUSH_TO_HUB:-false} \
  --output_dir=${OUTPUT_DIR:-outputs}/diffusion_50demos \
  --job_name=diffusion_50demos \
  --wandb.enable=${WANDB_ENABLE:-false} \
  --steps=${TRAIN_STEPS:-100000} \
  --batch_size=${TRAIN_BATCH_SIZE:-8} \
  --num_workers=${TRAIN_NUM_WORKERS:-4} \
  --save_freq=${TRAIN_SAVE_FREQ:-20000} \
  --log_freq=${TRAIN_LOG_FREQ:-200} \
  --eval_freq=${TRAIN_EVAL_FREQ:-0}"

if [[ -n "${POLICY_REPO_ID:-}" ]]; then
  cmd="${cmd} --policy.repo_id=${POLICY_REPO_ID}"
fi

run_cmd "${cmd}"
