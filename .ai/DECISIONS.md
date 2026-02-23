# Decisions (v0)

## D-001: Habitat-first, Isaac-later
Reason: Habitat is the main integration target for early NO-TRAINING pipeline scaffolding; Isaac validation comes later for ROS2/physics.

## D-002: Stub-safe adapters before real simulator integration
Reason: v0 must run without assuming heavy packages are installed. Stubs provide a stable interface and allow smoke/verify/proof workflows now.

## D-003: Strict whitelist + scope freeze
Reason: Prevents accidental edits and keeps v0 reviewable.

## D-004: Proof zip workflow from day one
Reason: Forces reproducible evidence packaging and reduces ambiguity during handoff/review.
