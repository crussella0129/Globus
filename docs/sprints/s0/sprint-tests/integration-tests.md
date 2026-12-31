# Sprint 0 — Integration Test Results

- **Head SHA tested:** `7fada324b6740e3a6f227388e601a1166fa65e4a0110ee2594a5161d8796e82e`
- **Canonical runner:** `cargo test --all`; targets `tests/golden_examples.rs` (5) and `tests/fixture_suite.rs` (2)
- **Executed:** 2026-12-31T04:33:01Z (canonical suite re-run against the committed head after the C-002 assertion hardening in tests/ci_workflow.rs; results unchanged for these targets)
- **Result:** 7 passed / 0 failed

## Parser → validator pipeline (golden paths)

| Test | Composes | Proves | Trace |
|------|----------|--------|-------|
| test_golden_earth_validates_clean | T-002 parse + T-003/T-004 validate over `examples/earth.glob` | Zero diagnostics on the README Planet-Earth scenario | INT-0001 AC3(a); build-plan T-005 EARS-1 |
| test_golden_earth_structure_matches_readme_scenario | AST-level structural assertions | Containment chain depth ≥ 2 (actual: 3 links globe⊃landmass⊃nation⊃city); `sphere(...)` integral declared as data; `change(border=proper-time)` dynamics present verbatim | INT-0001 AC3(a); T-005 EARS-2 |
| test_golden_dungeon_validates_clean | Same composition over `examples/dungeon.glob` | Zero diagnostics on the README DnD room-graph scenario | INT-0001 AC3(b); T-006 EARS-1 |
| test_golden_dungeon_topology_uses_declared_kinds | AST edge/kind inspection | Edges use ≥ 2 distinct topology kinds (actual: door, valley-pass, descent); every endpoint resolves to a declared locus | INT-0001 AC3(b); T-006 EARS-2 |
| test_dungeon_dynamics_slots_parse_unevaluated | Dynamics surface | All three deterministic kinds exercised with verbatim args: appears(at=proper-time), change(water-level=proper-time), disappears(when=guardian-falls); validation emits nothing about them | INT-0001 Intent declarability sentence (critique C-001); T-006 EARS-3 |

## Fixture-suite integration (negative paths)

| Test | Proves | Trace |
|------|--------|-------|
| test_fixture_suite_all_rejected_with_rule_ids | Directory enumeration finds ≥ 5 seeded fixtures; each parses (semantic-only violation), yields **exactly one** diagnostic whose rule_id is registry-registered and equals the expected seed rule {001→GLN-001, 002→GLN-002, 005→GLN-005, 006→GLN-006, 010→GLN-010}; spans verified inside fixture source bounds | INT-0001 AC4; T-007 EARS-1, EARS-2 |
| test_every_on_disk_fixture_is_mapped_by_the_suite | Orphan-guard: no fixture on disk escapes the expected-rule mapping | T-007 hardening |

Determinism notes: fixtures are committed static files; no network, clock, randomness, or shared mutable state participates.
