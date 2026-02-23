# Verify Report (v0)

Status: PASS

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
PASS file_exists .gitignore
PASS file_exists .env.example
PASS file_exists README.md
PASS file_exists .ai/PROJECT_FACTS.md
PASS file_exists .ai/INVARIANTS.md
PASS file_exists .ai/DECISIONS.md
PASS file_exists .ai/CURRENT_PLAN.md
PASS file_exists .ai/WORKLOG.md
PASS file_exists .ai/ATTEMPT_LOG.md
PASS file_exists .ai/BLOCKER_REPORT.md
PASS file_exists .ai/VERIFY_REPORT.md
PASS file_exists .ai/CHECKPOINTS.md
PASS file_exists .ai/HANDOFF.md
PASS file_exists adamvln/__init__.py
PASS file_exists adamvln/sim/__init__.py
PASS file_exists adamvln/sim/base.py
PASS file_exists adamvln/sim/habitat_adapter.py
PASS file_exists adamvln/sim/isaac_adapter.py
PASS file_exists scripts/run_habitat_smoke.sh
PASS file_exists scripts/ai/verify.sh
PASS file_exists scripts/ai/proof_zip.sh
PASS file_exists .vscode/tasks.json

### Python Compile
PASS py_compile adamvln/__init__.py
PASS py_compile adamvln/sim/__init__.py
PASS py_compile adamvln/sim/base.py
PASS py_compile adamvln/sim/habitat_adapter.py
PASS py_compile adamvln/sim/isaac_adapter.py

### Smoke Command
- status_code: 0
- latest_log: /home/peng/AdamVLN/logs/habitat_smoke_20260223_104939.log

### Anchor Checks
PASS anchor ADAMVLN_V0_SMOKE_START
PASS anchor SIM_BACKEND=habitat
PASS anchor SIM_ADAPTER_CLASS=HabitatAdapter
PASS anchor SMOKE_HEALTHCHECK_OK
PASS anchor ADAMVLN_V0_SMOKE_DONE

## Git Metadata (best effort)
- branch: N/A
- head: N/A (not a git repo)

## Artifacts
- Smoke logs directory: /home/peng/AdamVLN/logs/
- Latest smoke log: /home/peng/AdamVLN/logs/habitat_smoke_20260223_104939.log
