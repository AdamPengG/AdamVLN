#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

TS="$(date +%Y%m%d_%H%M%S)"
PROOF_DIR="artifacts/proof_v0_${TS}"
OUT_ZIP="artifacts/adamvln_v0_proof_${TS}.zip"

mkdir -p "${PROOF_DIR}" "${PROOF_DIR}/evidence" "${PROOF_DIR}/source" "${PROOF_DIR}/git"

echo "PROOF_ZIP_START out_dir=${PROOF_DIR} out_zip=${OUT_ZIP}"

copy_if_exists() {
  local src="$1"
  local dst="$2"
  if [[ -e "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  fi
}

# Core docs / reports
copy_if_exists .ai/VERIFY_REPORT.md "${PROOF_DIR}/evidence/.ai/VERIFY_REPORT.md"
copy_if_exists .ai/WORKLOG.md "${PROOF_DIR}/evidence/.ai/WORKLOG.md"
copy_if_exists .ai/CURRENT_PLAN.md "${PROOF_DIR}/evidence/.ai/CURRENT_PLAN.md"
copy_if_exists .env.example "${PROOF_DIR}/evidence/.env.example"

# Logs (best effort)
if [[ -d logs ]]; then
  mkdir -p "${PROOF_DIR}/evidence/logs"
  cp -a logs/. "${PROOF_DIR}/evidence/logs/"
fi

# Source snapshot
for f in \
  adamvln/__init__.py \
  adamvln/sim/__init__.py \
  adamvln/sim/base.py \
  adamvln/sim/habitat_adapter.py \
  adamvln/sim/isaac_adapter.py \
  scripts/run_habitat_smoke.sh \
  scripts/ai/verify.sh \
  scripts/ai/proof_zip.sh \
  README.md \
  .gitignore \
  .vscode/tasks.json; do
  copy_if_exists "$f" "${PROOF_DIR}/source/$f"
done

# Git metadata (tolerate non-git repo)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git rev-parse HEAD > "${PROOF_DIR}/git/rev_parse_HEAD.txt" 2>&1 || true
  git branch --show-current > "${PROOF_DIR}/git/branch.txt" 2>&1 || true
  git status --short > "${PROOF_DIR}/git/status_short.txt" 2>&1 || true
  git log --oneline -10 > "${PROOF_DIR}/git/log_oneline_10.txt" 2>&1 || true
else
  printf 'not a git repo\n' > "${PROOF_DIR}/git/rev_parse_HEAD.txt"
  printf 'N/A\n' > "${PROOF_DIR}/git/branch.txt"
  printf 'not a git repo\n' > "${PROOF_DIR}/git/status_short.txt"
  printf 'not a git repo\n' > "${PROOF_DIR}/git/log_oneline_10.txt"
fi

smoke_latest=""
if [[ -L logs/habitat_smoke_latest.log || -f logs/habitat_smoke_latest.log ]]; then
  smoke_latest="$(readlink -f logs/habitat_smoke_latest.log)"
fi

cat > "${PROOF_DIR}/summary.md" <<SUMMARY
# AdamVLN v0 Proof Summary

- Timestamp: ${TS}
- Workspace: ${REPO_ROOT}
- Verify report: $( [[ -f .ai/VERIFY_REPORT.md ]] && echo present || echo missing )
- Smoke latest log: ${smoke_latest:-MISSING}
- Git repo detected: $(git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo yes || echo no)

## Included
- .ai verify/worklog/current_plan
- .env.example
- smoke logs (if present)
- source snapshot (v0 files)
- git metadata (best effort)
SUMMARY

( cd artifacts && zip -rq "$(basename "${OUT_ZIP}")" "$(basename "${PROOF_DIR}")" )

echo "PROOF_ZIP_OK zip=${OUT_ZIP}"
