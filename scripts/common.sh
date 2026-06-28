#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

load_env_defaults() {
  local env_file="$1"
  local line name

  while IFS= read -r line || [[ -n "${line}" ]]; do
    [[ -z "${line}" || "${line}" =~ ^[[:space:]]*# ]] && continue
    line="${line#export }"
    name="${line%%=*}"
    name="${name//[[:space:]]/}"

    if [[ ! "${name}" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "Invalid .env assignment: ${line}" >&2
      exit 1
    fi

    if [[ -z "${!name+x}" ]]; then
      eval "export ${line}"
    fi
  done < "${env_file}"
}

if [[ -f "${PROJECT_ROOT}/.env" ]]; then
  load_env_defaults "${PROJECT_ROOT}/.env"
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
