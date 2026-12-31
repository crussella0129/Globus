# Sprint 0 — Unit Test Results

- **Head SHA tested:** `7fada324b6740e3a6f227388e601a1166fa65e4a0110ee2594a5161d8796e82e`
- **Canonical runner:** `cargo test --all` (same command set as `.github/workflows/sprint-loops-ci.yml`)
- **Executed:** 2026-12-31T04:33:01Z (canonical suite re-run against the committed head after the C-002 assertion hardening; earlier identical-result run at `2f777e1…` preceded it)
- **Result:** lib 27 passed / 0 failed · bin 1 passed / 0 failed · doc-conformance 2 passed / 0 failed → **30 unit-category tests, all green**
- **Lint/format gates at same head:** `cargo fmt --check` exit 0; `cargo clippy --all-targets -- -D warnings` exit 0.

## gln::ast — AST surface (src/gln/ast.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_declared_name_covers_every_entity_form | Every entity form exposes a declared name for the flat namespace | T-002 support |

## gln::parse — parser (src/gln/parse.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_parse_identity_block_minimal | Valid source → Ok AST; identity node with exact span (line 1, cols 0–11) | T-002 / EARS-1 (spans) |
| test_parse_preserves_declaration_order | Multi-declaration source (with comments/blank lines) → AST order == source order | T-002 / EARS-1 (order) |
| test_parse_malformed_returns_spanned_error | 5 malformed classes → Err(ParseError) with line, exact col, expected-token context | T-002 / EARS-2 |
| test_parse_locus_full_fields_and_dynamics | All locus fields + integral descriptor + 3 dynamics actions parse verbatim | T-002 / T-006 support |
| test_parse_trailing_comments_and_crlf | Comment stripping and CRLF handling | T-002 / SPEC §2 |
| test_duplicate_locus_field_rejected | Duplicate field key → spanned error | T-002 hardening |

## validate::rules — registry & diagnostics (src/validate/rules.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| registry_is_unique_and_complete | 11 registered IDs, unique, GLN- prefix (SPEC §10 incl. reserved GLN-009) | T-003 support |
| diagnostic_display_matches_spec_format | Display exactly `[GLN-nnn] message (line L: c-c)` (SPEC §4 stream contract) | T-003 / T-008 support |

## validate::nesting — containment graph (src/validate/nesting.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_legal_nesting_pair_passes | Rule-matched pair → no diagnostics (false-positive guard) | T-004 support |
| test_nesting_violation_rejected_gln004 | Unruled pair → GLN-004 citing child/parent | T-004 / EARS-1 |
| test_cycle_rejected_gln005 | 2- and 3-node cycles → exactly one GLN-005 each naming members | T-004 / EARS-2 |
| test_self_parent_rejected_gln005 | Self-parentage → GLN-005, excluded from graph walk | T-004 / EARS-2 |
| test_undeclared_kind_pair_skipped_not_double_reported | Kind defects stay GLN-003's; no double-reporting (SPEC §6) | T-004 hardening |

## validate::edges — edge topology (src/validate/edges.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_valid_edge_set_passes | Declared kind + locus endpoints → silent | T-004 support |
| test_bad_endpoint_rejected_gln006 | Unknown endpoint and non-locus-class endpoint → GLN-006 | T-004 / EARS-3 |
| test_unknown_edge_kind_rejected_gln007 | Undeclared topology kind → GLN-007 | T-004 / EARS-4 |
| test_both_from_and_to_violations_reported | Distinct violations each get their own diagnostic (3 total) | T-004 / SPEC §6 specificity |

## validate (module level) — closed world (src/validate/mod.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_valid_minimal_file_has_no_diagnostics | Rule-authorised minimal world → zero diagnostics | T-003 support |
| test_undeclared_reference_rejected_gln001 | Undeclared parent / boundary void / wrong-class parent → GLN-001 with offender named | T-003 / EARS-1 |
| test_duplicate_identity_rejected_gln002 | Two identities (differing names), zero identities, same-name duplicates → GLN-002 exactly once per surplus, no GLN-011 noise | T-003 / EARS-2 |
| test_unknown_type_of_type_rejected_gln003 | Undeclared kind classification and missing classification → GLN-003 | T-003 / EARS-3 |
| test_cross_globus_slot_rejected_gln010 | Reserved slot rejected even when everything else is valid | T-003 / EARS-4 |
| test_aspect_violation_rejected_gln008 | Undeclared aspect reference → GLN-008 | T-003 hardening |
| test_duplicate_entity_rejected_gln011 | Flat-namespace collision (locus reusing a kind name) → GLN-011 | T-003 / SPEC §8 |
| test_nest_rule_undeclared_kind_rejected_gln001 | Nest-rule kind references must resolve → GLN-001 | T-003 hardening |
| test_full_pipeline_valid_world_has_no_diagnostics | Phase 1+2 composed on a complete mini-world → clean | T-003+T-004 integration seam |

## globus (bin) — usage documentation (src/main.rs)

| Test | Proves | Task / clause |
|------|--------|---------------|
| usage_text_documents_exit_codes | Usage string documents the 0/1/2 exit-code contract | T-008 support |

## Doc conformance (tests/spec_conformance.rs — classified under test-plan "Unit Tests → T-001")

| Test | Proves | Task / clause |
|------|--------|---------------|
| test_spec_defines_required_primitives | SPEC.md carries a section per required primitive, the full rule-ID registry, reserved slots (`crossref`, `proper-time`), type-of-type vocabulary | T-001 / EARS-1, EARS-3 |
| test_spec_records_format_rationale | SPEC.md records the hand-written stdlib-only decision, rejects TOML/YAML/JSON, identifies itself as durable AC2 home anchored to INT-0001 | T-001 / EARS-2 |

Note: physically compiled as an integration target; recorded here per the locked test-plan's classification.
