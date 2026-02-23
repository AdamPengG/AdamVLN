#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
LOG_DIR="${REPO_ROOT}/logs"
mkdir -p "${LOG_DIR}"
TS="$(date +%Y%m%d_%H%M%S)"
LOG_FILE="${LOG_DIR}/habitat_smoke_${TS}.log"
LATEST_LINK="${LOG_DIR}/habitat_smoke_latest.log"

# Load env values (best effort). Prefer .env, fallback to .env.example.
ENV_FILE=""
if [[ -f "${REPO_ROOT}/.env" ]]; then
  ENV_FILE="${REPO_ROOT}/.env"
elif [[ -f "${REPO_ROOT}/.env.example" ]]; then
  ENV_FILE="${REPO_ROOT}/.env.example"
fi
if [[ -n "${ENV_FILE}" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  set +a
fi

{
  echo "ADAMVLN_V0_SMOKE_START"
  echo "SMOKE_LOG_FILE=${LOG_FILE}"
  echo "SIM_BACKEND=habitat"
  echo "SIM_ADAPTER_CLASS=HabitatAdapter"
  echo "REPO_ROOT=${REPO_ROOT}"

  ROS_SETUP_BASH_PATH="${ROS_SETUP_BASH:-/opt/ros/humble/setup.bash}"
  if [[ -f "${ROS_SETUP_BASH_PATH}" ]]; then
    echo "ROS_SETUP_FOUND=${ROS_SETUP_BASH_PATH}"
    # shellcheck disable=SC1090
    set +u
    source "${ROS_SETUP_BASH_PATH}" || true
    set -u
  else
    echo "ROS_SETUP_WARN missing=${ROS_SETUP_BASH_PATH}"
  fi

  PYTHONPATH="${REPO_ROOT}:${PYTHONPATH:-}" python3 <<'PY'
import json
from adamvln.sim.habitat_adapter import HabitatAdapter

adapter = HabitatAdapter()
available = adapter.is_available()
print(f"HABITAT_AVAILABLE={int(available)}")
started = adapter.startup()
print(f"HABITAT_STARTUP_OK={int(started)}")
reset_out = adapter.reset(scene_id=None)
print("HABITAT_RESET=" + json.dumps(reset_out, sort_keys=True))
step_out = adapter.step(action={"type": "noop"})
print("HABITAT_STEP=" + json.dumps(step_out, sort_keys=True))
obs_out = adapter.get_observation()
print("HABITAT_OBS=" + json.dumps(obs_out, sort_keys=True))
hc = adapter.healthcheck()
print("HABITAT_HEALTHCHECK=" + json.dumps(hc, sort_keys=True))
if hc.get("status") != "ok":
    raise SystemExit("healthcheck status not ok")
print("SMOKE_HEALTHCHECK_OK")
adapter.shutdown()
PY

  echo "ADAMVLN_V0_SMOKE_DONE"
} 2>&1 | tee "${LOG_FILE}"

ln -sfn "$(basename "${LOG_FILE}")" "${LATEST_LINK}"
