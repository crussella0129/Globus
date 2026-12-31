# Sprint 0 Test Report

## Intent Verification

| Intent | Acceptance criterion | EARS / tests | Result | Intent evidence update |
|--------|----------------------|---------------|--------|------------------------|
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC1 — spec defines all core primitives | T-001 / test_spec_defines_required_primitives | pass | Test evidence links this report; eligible for realized after completion evidence |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC2 — serialization chosen + rationale documented | T-001 / test_spec_records_format_rationale | pass | Same report link |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC3(a) — Earth golden example validates | T-005 / test_golden_earth_validates_clean, test_golden_earth_structure_matches_readme_scenario | pass | Same report link |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC3(b) — Dungeon golden example validates with typed edges + dynamics | T-006 / test_golden_dungeon_validates_clean, test_golden_dungeon_topology_uses_declared_kinds, test_dungeon_dynamics_slots_parse_unevaluated | pass | Same report link |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC4 — ≥ 4 seeded invalid cases rejected with rule-named diagnostics | T-003+T-004+T-007 / rule unit tests (GLN-001/002/003/004/005/006/007/008/010/011) + test_fixture_suite_all_rejected_with_rule_ids, test_every_on_disk_fixture_is_mapped_by_the_suite | pass | Same report link |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC5 — single-command tests + CI executes them | T-008+T-009 / test_cli_validate_examples_and_fixtures, test_cli_reports_every_diagnostic_not_just_the_first, test_ci_workflow_runs_cargo_test, test_ci_workflow_origin_header | pass (hosted-CI caveat below) | Same report link |

## Summary

- Unit tests: 30 passed / 0 failed / 30 total (lib 27 + bin 1 + doc-conformance 2; see unit-tests.md)
- Integration tests: 7 passed / 0 failed / 7 total (golden pipeline 5 + fixture suite 2; see integration-tests.md)
- E2E tests: 4 passed / 0 failed / 4 total (CLI process boundary 2 + CI-workflow 2; status: possible, executed — see e2e-tests.md)
- CI status: not-configured — hosted execution does not yet exist (workflow committed on the unpushed `dev` branch); local canonical-runner confirmations are authoritative for this phase

## CI Confirmation

- **Head SHA:** 7fada324b6740e3a6f227388e601a1166fa65e4a0110ee2594a5161d8796e82e (branch dev)
- **CI run:** none — **GitHub-hosted CI has not executed yet.** The `dev` branch exists only locally; its first hosted run is triggered by the Loop-phase checkpoint PR (`work → main`) under the declared human-approve remote profile. Per the test-report schema provision: CI not configured (hosted) — local confirmations only.
- **Conclusion:** success — local canonical-runner confirmation at the head SHA above: `cargo fmt --check` exit 0; `cargo clippy --all-targets -- -D warnings` exit 0; `cargo test --all` → 41 passed / 0 failed across 7 test targets (byte-identical command set to `.github/workflows/sprint-loops-ci.yml`, whose content is separately pinned by test_ci_workflow_runs_cargo_test and test_ci_workflow_origin_header).
- **Confirmations:** [unit-tests.md](unit-tests.md) · [integration-tests.md](integration-tests.md) · [e2e-tests.md](e2e-tests.md) (each records head SHA, execution timestamp 2026-12-31T04:33:01Z, per-test mapping to EARS clauses/tasks); hardening commit for critique C-002: 7fada32.

## Failures

None. No failure report required; the pass route applies.

## Technical Debt Identified

- Hosted CI has zero executions until the Loop-phase checkpoint PR merges — the first hosted run doubles as the workflow's live proof; if GitHub's runner toolchain diverges from local rustc 1.99.1 lints, expect possible clippy drift on first hosted run. Rationale: intentional sequencing under the human-approve profile (no push authority before the checkpoint).
- Aspects are declarative metadata only in v0.1 (no behaviour attaches; GLN-008 guards references) — deferred by INT-0001 boundaries, revisit in a follow-on intent if aspects ever gain semantics.
- Integrals and dynamics are declared-as-data / declaration-only (never solved or evaluated) — deferred beyond v0.1 per INT-0001; a future evaluation intent will need solver semantics and possibly new rule IDs.
- CLI unreadable-file path (exit 2 "cannot read") is implemented but not directly exercised by a test — low-risk stderr branch; candidate for a follow-up test tightening rather than an intent change.

## Coverage Observations

- Every registered rule except reserved GLN-009 has at least one executed negative test; GLN-009's reserved status is asserted by the registry conformance test.
- Both README scenarios (Planet-Earth taxonomy; DnD room-graph) are executable golden evidence, not illustrations.
- Determinism: no clocks, randomness, network, retries, or shared mutable state in any suite; fixed temp filenames are distinct per test and removed after use; observed runtime dominated by process spawns (~0.1 s).
- Zero third-party dependencies (including dev-dependencies) keeps the supply chain trivial per the INT-0001 serialization decision; CLI E2E proves binary-target existence through `CARGO_BIN_EXE_globus` compilation itself.
