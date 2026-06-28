#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="${TMPDIR:-/tmp}/so-arm101-env-precedence-test"

mkdir -p "${TMP_ROOT}/scripts"
cp "${ROOT_DIR}/scripts/common.sh" "${TMP_ROOT}/scripts/common.sh"

printf '%s\n' \
  'DRY_RUN=1' \
  'VALUE_FROM_ENV_FILE=loaded' \
  > "${TMP_ROOT}/.env"

actual="$(
  DRY_RUN=0 bash -c 'source "$1"; printf "%s" "${DRY_RUN}"' _ "${TMP_ROOT}/scripts/common.sh"
)"

if [[ "${actual}" != "0" ]]; then
  echo "Expected command-line DRY_RUN=0 to override .env DRY_RUN=1, got '${actual}'" >&2
  exit 1
fi

default_actual="$(
  bash -c 'source "$1"; printf "%s" "${DRY_RUN}"' _ "${TMP_ROOT}/scripts/common.sh"
)"

if [[ "${default_actual}" != "1" ]]; then
  echo "Expected .env DRY_RUN=1 to load when no command-line value is set, got '${default_actual}'" >&2
  exit 1
fi

loaded_value="$(
  bash -c 'source "$1"; printf "%s" "${VALUE_FROM_ENV_FILE}"' _ "${TMP_ROOT}/scripts/common.sh"
)"

if [[ "${loaded_value}" != "loaded" ]]; then
  echo "Expected non-overridden .env variable to load, got '${loaded_value}'" >&2
  exit 1
fi
