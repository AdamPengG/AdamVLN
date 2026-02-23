# Current Plan (v0 Init Package)

## Objective
Create AdamVLN v0 initialization package with:
- governance docs/templates
- simulator abstraction + Habitat/Isaac stubs
- habitat smoke script (stub-safe)
- local verify script
- proof zip packager

## Scope (In)
- Files on the provided whitelist only
- Standard-library Python only
- Minimal bash scripts with anchors

## Scope (Out)
- Real Habitat startup
- Real Isaac startup
- ROS2 nodes / Nav2
- Any model/runtime integration or training

## Acceptance Criteria
1. All whitelist files exist (except optional `.vscode/tasks.json`, but preferred to include)
2. `scripts/run_habitat_smoke.sh` runs and prints required anchors
3. `scripts/ai/verify.sh` exits 0 and prints `VERIFY_V0_OK`
4. `.ai/VERIFY_REPORT.md` contains actual verification results
5. `scripts/ai/proof_zip.sh` exits 0 and prints `PROOF_ZIP_OK`
6. Proof zip exists under `artifacts/`
7. `.ai/WORKLOG.md` contains step-by-step entries
8. No files outside whitelist modified

## Risks
- Shell portability for sourcing `.env.example`
- Missing ROS setup file on machine
- Non-git workspace (git metadata collection must tolerate this)

## Rollback / Checkpoint
- v0 is small and file-scoped; rollback by deleting/recreating whitelisted files only.
