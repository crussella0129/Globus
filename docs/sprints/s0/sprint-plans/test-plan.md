Finalized - DO NOT EDIT

# Sprint 0 Test Plan

## Intent Traceability

| Intent | Acceptance criterion | Build task / EARS clause | Verification |
|--------|----------------------|--------------------------|--------------|
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC1 — spec defines all core primitives | T-001 / WHEN SPEC.md checked against primitive list THEN section per primitive | test_spec_defines_required_primitives |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC2 — format chosen + rationale documented | T-001 / WHEN serialization choice recorded THEN rationale present | test_spec_records_format_rationale |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC3(a) — earth example validates | T-005 / WHEN library validator processes earth.glob THEN zero diagnostics; chain depth ≥ 2 | test_golden_earth_validates_clean, test_cli_validate_examples_and_fixtures |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC3(b) — dungeon example validates with typed edges | T-006 / WHEN library validator processes dungeon.glob THEN zero diagnostics; ≥ 2 edge kinds; appearance/disappearance/change slots pass unevaluated | test_golden_dungeon_validates_clean, test_dungeon_dynamics_slots_parse_unevaluated |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC4 — ≥ 4 seeded invalid cases rejected with rule-named diagnostics | T-003 + T-004 + T-007 / WHEN each invalid fixture processed THEN diagnostic rule_id matches registry and span inside fixture | test_undeclared_reference_rejected_gln001, test_duplicate_identity_rejected_gln002, test_cycle_rejected_gln005, test_bad_endpoint_rejected_gln006, test_cross_globus_slot_rejected_gln010, test_fixture_suite_all_rejected_with_rule_ids |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC5 — CLI contract under the single command | T-008 / WHEN valid file succeeds THEN exit 0 + stdout summary; WHEN invalid THEN nonzero exit + rule IDs on stderr; WHEN `cargo test` invoked THEN all suites run | test_cli_validate_examples_and_fixtures |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | AC5 — CI executes tests; workflow provenance | T-009 / WHEN workflow exists THEN fmt+clippy+test defined; WHEN generated set diverges THEN amend in place + header records origin; WHEN manual fallback THEN header explains reason | test_ci_workflow_runs_cargo_test, test_ci_workflow_origin_header |

Additional clause coverage not tied to a single AC: parser error quality (T-002
spans) is verified by test_parse_malformed_returns_spanned_error; nesting-rule
violation GLN-004 and edge-kind GLN-007 are verified by
test_nesting_violation_rejected_gln004 and test_unknown_edge_kind_rejected_gln007
(strengthening AC4 beyond its minimum).

## Unit Tests

### T-001 unit tests (documentation conformance)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_spec_defines_required_primitives`: read SPEC.md → SHALL contain syntax+semantics sections for identity, type-of-type, Locus, void types, nesting rules, typed edges, closed-world rule, and a GLN-nnn rule-ID registry.
- `test_spec_records_format_rationale`: SPEC.md → SHALL contain a rationale subsection recording the stdlib-only hand-written-grammar decision.
- Stubs: none — plain file reads via `include_str!`/`fs`.

### T-002 unit tests (parser, inline `#[cfg(test)]`)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_parse_identity_block_minimal`: minimal valid identity declaration → Ok AST with one identity node + correct span.
- `test_parse_preserves_declaration_order`: multi-declaration source → AST order equals source order.
- `test_parse_malformed_returns_spanned_error`: truncated/garbage input → Err with line, column, expected-token context.
- Stubs: none — pure functions over string slices.

### T-003 unit tests (symbol table / closed world)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_undeclared_reference_rejected_gln001`: reference to absent entity → Diagnostic(GLN-001) with span at reference.
- `test_duplicate_identity_rejected_gln002`: two identity declarations → Diagnostic(GLN-002).
- `test_unknown_type_of_type_rejected_gln003`: classification under undeclared kind → Diagnostic(GLN-003).
- `test_cross_globus_slot_rejected_gln010`: reserved cross-Globus slot used → Diagnostic(GLN-010), no silent accept.
- Stubs: AST built via a small in-crate test helper (`mk_*` builders) — no mocks needed; validator is pure over AST.

### T-004 unit tests (nesting + edges)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_nesting_violation_rejected_gln004`: containment outside declared nesting rules → Diagnostic(GLN-004) citing the rule.
- `test_cycle_rejected_gln005`: cyclic containment not permitted → Diagnostic(GLN-005).
- `test_bad_endpoint_rejected_gln006`: edge endpoint not a declared Locus → Diagnostic(GLN-006).
- `test_unknown_edge_kind_rejected_gln007`: undeclared topology kind → Diagnostic(GLN-007).
- Stubs: same AST helpers as T-003.

## Integration Tests

### Parser → validator pipeline (golden paths)

- **Intents:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_full_pipeline_library_validates_earth`: T-002 + T-003 + T-004 composed on `examples/earth.glob` → zero diagnostics; asserts nesting chain depth ≥ 2 from AST.
- `test_full_pipeline_library_validates_dungeon`: same composition on `examples/dungeon.glob` → zero diagnostics; asserts ≥ 2 distinct edge kinds present and validated.
- `test_golden_earth_validates_clean` / `test_golden_dungeon_validates_clean`: thin wrappers over the pipeline tests keyed to the traceability table names.
- `test_dungeon_dynamics_slots_parse_unevaluated`: deterministic appearance, disappearance, and change declarations each parse, validate, and record no evaluation side effects (declaration-only semantics; covers all three kinds from the INT-0001 Intent).

### Fixture-suite integration (negative paths)

- **Intents:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `test_fixture_suite_all_rejected_with_rule_ids`: enumerate `tests/fixtures/invalid/*.glob` → every fixture yields ≥ 1 diagnostic whose rule_id appears in the expected set {GLN-001, GLN-002, GLN-005, GLN-006, GLN-010} and whose span lies inside the fixture; suite size ≥ 5 files.

## End-to-End Tests

- **Status:** possible
- `test_cli_validate_examples_and_fixtures`: spawn the compiled binary via `env!("CARGO_BIN_EXE_globus")` (no dev-dependencies). Input: `examples/earth.glob`, `examples/dungeon.glob`, and each invalid fixture. Pass criteria: valid inputs → exit code 0 with stdout summary line; invalid inputs → nonzero exit with every emitted diagnostic's rule ID present on stderr. Fail criteria: any exit-code mismatch, missing summary line, or diagnostic rule ID absent from stderr.
- Compiling and running `test_cli_validate_examples_and_fixtures` itself proves AC5's structural claim: the binary target exists, `CARGO_BIN_EXE_globus` resolves, and every suite runs under a plain `cargo test`. (A separate tautological contract test was dropped per critique C-003.)
- `test_ci_workflow_runs_cargo_test`: read `.github/workflows/sprint-loops-ci.yml` (or documented manual fallback) → SHALL invoke `cargo fmt --check`, `cargo clippy`, and `cargo test` regardless of provenance; guards the research risk of a checkpoint passing with no CI.
- `test_ci_workflow_origin_header`: the workflow file SHALL carry a header comment recording its origin (substrate-generated vs manual fallback) and any in-place amendment, per the T-009 reconciliation clause.
