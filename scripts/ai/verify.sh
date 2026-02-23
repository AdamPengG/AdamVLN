#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

PY_FILES=(
  adamvln/__init__.py
  adamvln/sim/__init__.py
  adamvln/sim/base.py
  adamvln/sim/habitat_adapter.py
  adamvln/sim/isaac_adapter.py
)
REQUIRED_FILES=(
  .gitignore
  .env.example
  README.md
  .ai/PROJECT_FACTS.md
  .ai/INVARIANTS.md
  .ai/DECISIONS.md
  .ai/CURRENT_PLAN.md
  .ai/WORKLOG.md
  .ai/ATTEMPT_LOG.md
  .ai/BLOCKER_REPORT.md
  .ai/VERIFY_REPORT.md
  .ai/CHECKPOINTS.md
  .ai/HANDOFF.md
  adamvln/__init__.py
  adamvln/sim/__init__.py
  adamvln/sim/base.py
  adamvln/sim/habitat_adapter.py
  adamvln/sim/isaac_adapter.py
  scripts/run_habitat_smoke.sh
  scripts/ai/verify.sh
  scripts/ai/proof_zip.sh
  .vscode/tasks.json
)
ANCHORS=(
  ADAMVLN_V0_SMOKE_START
  SIM_BACKEND=habitat
  SIM_ADAPTER_CLASS=HabitatAdapter
  SMOKE_HEALTHCHECK_OK
  ADAMVLN_V0_SMOKE_DONE
)

chmod +x scripts/run_habitat_smoke.sh scripts/ai/verify.sh scripts/ai/proof_zip.sh

missing_count=0
file_check_lines=()
for f in "${REQUIRED_FILES[@]}"; do
  if [[ -e "$f" ]]; then
    file_check_lines+=("PASS file_exists $f")
  else
    file_check_lines+=("FAIL file_missing $f")
    missing_count=$((missing_count + 1))
  fi
done

py_compile_lines=()
py_fail=0
for f in "${PY_FILES[@]}"; do
  if python3 -m py_compile "$f" >/dev/null 2>&1; then
    py_compile_lines+=("PASS py_compile $f")
  else
    py_compile_lines+=("FAIL py_compile $f")
    py_fail=1
  fi
done

SMOKE_CMD_STATUS=0
if ! bash scripts/run_habitat_smoke.sh; then
  SMOKE_CMD_STATUS=$?
  # In `if ! cmd; then`, $? reflects the negated condition. Re-run status capture safely.
  # We still mark a failure here regardless of original code.
  if [[ $SMOKE_CMD_STATUS -eq 0 ]]; then
    SMOKE_CMD_STATUS=1
  fi
fi

latest_log="logs/habitat_smoke_latest.log"
if [[ -L "$latest_log" || -f "$latest_log" ]]; then
  smoke_log_resolved="$(readlink -f "$latest_log")"
else
  smoke_log_resolved=""
fi

anchor_lines=()
anchor_fail=0
for a in "${ANCHORS[@]}"; do
  if [[ -n "$smoke_log_resolved" ]] && grep -Fq "$a" "$smoke_log_resolved"; then
    anchor_lines+=("PASS anchor $a")
  else
    anchor_lines+=("FAIL anchor $a")
    anchor_fail=1
  fi
done

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git_head="$(git rev-parse HEAD 2>/dev/null || true)"
  git_branch="$(git branch --show-current 2>/dev/null || true)"
else
  git_head="N/A (not a git repo)"
  git_branch="N/A"
fi

overall_fail=0
if [[ $missing_count -ne 0 ]]; then overall_fail=1; fi
if [[ $py_fail -ne 0 ]]; then overall_fail=1; fi
if [[ ${SMOKE_CMD_STATUS} -ne 0 ]]; then overall_fail=1; fi
if [[ $anchor_fail -ne 0 ]]; then overall_fail=1; fi
status_word="PASS"
if [[ $overall_fail -ne 0 ]]; then status_word="FAIL"; fi

cat > .ai/VERIFY_REPORT.md <<REPORT
# Verify Report (v0)

Status: ${status_word}

## Scope
- AdamVLN v0 scaffold verification (whitelist files, syntax, stub smoke, anchors)

## Checks Run
1. Required file existence checks
2. Python syntax compile checks (python3 -m py_compile)
3. Executable bit enforcement for shell scripts
4. Habitat smoke run (scripts/run_habitat_smoke.sh)
5. Anchor grep checks against latest smoke log

## Results
### File Existence
$(printf '%s
' "${file_check_lines[@]}")

### Python Compile
$(printf '%s
' "${py_compile_lines[@]}")

### Smoke Command
- status_code: ${SMOKE_CMD_STATUS}
- latest_log: ${smoke_log_resolved:-MISSING}

### Anchor Checks
$(printf '%s
' "${anchor_lines[@]}")

## Git Metadata (best effort)
- branch: ${git_branch}
- head: ${git_head}

## Artifacts
- Smoke logs directory: ${REPO_ROOT}/logs/
- Latest smoke log: ${smoke_log_resolved:-MISSING}
REPORT

if [[ $overall_fail -ne 0 ]]; then
  echo "VERIFY_V0_FAIL"
  exit 1
fi

echo "VERIFY_V0_OK"
