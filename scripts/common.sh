#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "${PROJECT_ROOT}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${PROJECT_ROOT}/.env"
  set +a
fi

DRY_RUN="${DRY_RUN:-1}"

require_var() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "Missing required environment variable: ${name}" >&2
    echo "Copy .env.example to .env and fill it in." >&2
    exit 1
  fi
}

run_cmd() {
  local cmd="$1"
  echo "+ ${cmd}"
  if [[ "${DRY_RUN}" == "0" ]]; then
    eval "${cmd}"
  else
    echo "DRY_RUN=1, command not executed. Set DRY_RUN=0 to run."
  fi
}
