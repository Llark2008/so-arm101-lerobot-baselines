#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

CONFIG_NAME="${1:-act_20demos}"

case "${CONFIG_NAME}" in
  act_20demos)
    DATASET_ID="${ACT20_DATASET_REPO_ID:-${DATASET_REPO_ID:-}}"
    OUTPUT_SUBDIR="act_20demos"
    ;;
  act_50demos)
    DATASET_ID="${ACT50_DATASET_REPO_ID:-${DATASET_REPO_ID:-}}"
    OUTPUT_SUBDIR="act_50demos"
    ;;
  *)
    echo "Unknown ACT config: ${CONFIG_NAME}" >&2
    echo "Use act_20demos or act_50demos." >&2
    exit 1
    ;;
esac

if [[ -z "${DATASET_ID}" ]]; then
  echo "Missing dataset repo id. Fill DATASET_REPO_ID, ACT20_DATASET_REPO_ID, or ACT50_DATASET_REPO_ID." >&2
  exit 1
fi

cmd="${LEROBOT_TRAIN_CMD:-lerobot-train} \
  --dataset.repo_id=${DATASET_ID} \
  --policy.type=act \
  --policy.device=${TRAIN_DEVICE:-mps} \
  --policy.push_to_hub=${POLICY_PUSH_TO_HUB:-false} \
  --output_dir=${OUTPUT_DIR:-outputs}/${OUTPUT_SUBDIR} \
  --job_name=${CONFIG_NAME} \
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
