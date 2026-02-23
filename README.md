# AdamVLN (v0 Scaffold)

AdamVLN v0 is a **NO-TRAINING** initialization package for a Habitat-first integration project (Isaac later for ROS2/physics validation).

This repo currently provides only:
- governance/workflow docs under `.ai/`
- simulator adapter abstractions + Habitat/Isaac stubs
- smoke / verify / proof-zip scripts

It intentionally does **not** include real Habitat/Isaac integration, model downloads, training, or dataset setup automation.

## Current Phase Constraints
- NO-TRAINING only
- Habitat-first, Isaac-later
- Stub-safe execution when Habitat/Isaac packages are missing
- Proof/verification workflow required before claiming progress

## Quick Start (v0)
1. Copy `.env.example` to `.env` and adjust local paths if needed.
2. Run Habitat smoke (stub-safe):
   - `bash scripts/run_habitat_smoke.sh`
3. Run v0 verification:
   - `bash scripts/ai/verify.sh`
4. Package proof zip:
   - `bash scripts/ai/proof_zip.sh`

## Governance
See `.ai/` documents for:
- project facts and invariants
- current plan and checkpoints
- worklog / attempt log / blocker escalation
- verify report and handoff notes

## Git Hygiene
Do not commit local data, logs, proof zips, checkpoints, or secrets.
