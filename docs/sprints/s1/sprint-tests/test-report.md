# Sprint 1 Test Report

## Intent Verification

| Intent | Acceptance criterion | EARS / tests | Result | Intent evidence update |
|--------|----------------------|---------------|--------|------------------------|
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC1 — Part II chapters exist (duality, strata, combination laws, evolution, composition, determinism, versioning) | T-102–T-108 / `chk_part2_structure`, `chk_status_header`, `chk_two_file_kinds`, `chk_duality_clause`, `chk_strata`, `chk_combination_laws`, `chk_evolution_params`, `chk_composition`, `chk_determinism` | pass | Test evidence links this report |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC2 — every normative decision carries Design notes (rationale, alternatives, sources) | T-102–T-112 / `chk_design_notes` (per chapter, 10/10 × R/A/S=1), `chk_cross_refs` | pass | Test evidence links this report |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC3 — Earth + dungeon re-expressed as glob + atomic locus; ≥1 multi-parameter example | T-109 / `chk_examples`, `chk_examples_multi_parameter`, `chk_example_resolution` | pass | Test evidence links this report |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC4 — extension prior art + naming decision recorded | T-111 / `chk_prior_art` | pass | Test evidence links this report |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC5 — registry extended GLN-012+; v0.1 compatibility explicit | T-108 / `chk_versioning`, `chk_registry`, `chk_v01_pin` | pass | Test evidence links this report |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC6 — conformance checklist for INT-0003 | T-110 / `chk_conformance_checklist` | pass | Test evidence links this report |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | Realized v0.1 remains realized — no regression (compatibility meta) | `chk_suite_regression`, `chk_v01_pin`, `chk_part1_frozen` | pass | No change (Sprint 0 realization stands; non-regression recorded here) |

## Summary

- Unit tests: **20 passed / 0 failed** / 20 total (structural checks over SPEC.md; full assertion inventory in `unit-tests.md`)
- Integration tests: **3 passed / 0 failed** / 3 total (AC traceability, canonical suite regression, Book gates — `integration-tests.md`)
- E2E tests: **N/A — not-yet-possible** (no executable v0.2 parser exists; unlocked by INT-0003, rationale in `e2e-tests.md`)
- CI status: configured; executes on the Loop checkpoint push (see CI Confirmation)

## CI Confirmation

- **Head SHA:** `f6a06dba5dbdd75a1bb2c872c934f84ac460dcf27bbd1e9d5183140281862525`
- **CI run:** [run 53043414861](https://github.com/crussella0129/Globus/actions/runs/53043414861) —
  completed / **success** — at sprint head
  `73bdd074dc1fc368f66d30876bdd6c6e90837d3f6af0aa09936f2e1580dcd1fd` (Book records after the verified
  `f6a06db`; SPEC.md identical; checkpoint PR [#2](https://github.com/crussella0129/Globus/pull/2)).
- **Conclusion:** success.
- **Confirmations (local canonical runner at tested head):** `cargo fmt --check` exit 0; `cargo clippy --all-targets -- -D warnings` exit 0; `cargo test --test spec_conformance` 2/2 green; `cargo test` 41/41 green across 8 suites.

## Failures

(none — zero failing checks at the tested head. Note: the test critic found three spec defects and two evidence gaps; all were resolved in commits `f6a06db` (SPEC) and `c922857` (records) with a clean round-2 re-review; see `sprint-tests/critique.md`.)

## Technical Debt Identified

- [INT-0003](../../../intents/INT-0003-gln-v0-2-implementation.md) — GLN v0.2 reference implementation (parser, binding, canonical form + SHA-256 identity, CLI) deferred by owner scope decision; SPEC §21 is its test oracle.
- [T-101](../../work/tasks.md) — CLI negative-path coverage (backlog, carried from Sprint 0).
- README Locus-sentence grammatical repair flagged for owner review — deliberately not applied (owner's prose); recorded in the research report §4.

## Coverage Observations

- This is a spec-only sprint: the acceptance oracle is the specification itself. Structural checks assert clause content with **item-level** assertions — per chapter (Design notes, R/A/S), per row (registry IDs, checklist rows), per reference (49 §-refs, 32 subsections, 33 example references) — all inventoried in `unit-tests.md`.
- Deep semantic falsification (executing the definition) is unlocked by [INT-0003](../../../intents/INT-0003-gln-v0-2-implementation.md); the E2E deferral is explicit with a named unlocking intent.
- Review record: plan phase — three critique rounds ending `clean`; test phase — two rounds ending `clean`; the fix diff is confined to the cited sites and the Part I freeze (`§1–§12` byte-identical) holds.
