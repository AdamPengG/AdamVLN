# Invariants (Do Not Violate)

## Scope / Phase
- v0 is scaffold only (governance + stubs + smoke/verify/proof scripts).
- NO-TRAINING.
- Habitat-first integration strategy; Isaac later.
- No real DualVLN / DualMap / SpatialLM / Hydra integration in v0.

## Authority Boundaries (fixed)
- L1: Pose/TF authority
- L2: DualMap map memory authority
- L3: SpatialLM structural evidence authority
- L4: DualVLN local execution intent authority
- L5: Controller final command authority

## Safety / Verification
- No unverified completion claims.
- Verify script and proof zip script must both pass before completion claim.
- Stub paths must run even if Habitat/Isaac imports are unavailable.
- Bash scripts must fail-fast (`set -euo pipefail`) and emit clear anchors.
- If same class of error occurs >=3 times, stop and write `.ai/BLOCKER_REPORT.md`.

## Hygiene
- Do not modify files outside the AdamVLN repo workspace.
- Do not commit logs, artifacts, zips, checkpoints, weights, datasets, or secrets.
