Finalized - DO NOT EDIT

# Sprint 1 Test Plan

Spec-only sprint (owner-ratified): the deliverable is a definition, so "tests" are
**named, reproducible checks** — scripted structural checks over SPEC.md where possible,
plus the repository's canonical suite as regression evidence. Commands and outputs are
recorded in `sprint-tests/` at verification time; nothing in this plan modifies `src/`,
`tests/`, `examples/`, or workflows.

## Intent Traceability

| Intent | Acceptance criterion | Build task / EARS clause | Verification |
|--------|----------------------|--------------------------|--------------|
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC1 — Part II chapters exist (duality, strata, combination laws, evolution, composition, determinism, versioning) | T-102 §13; T-103 §14; T-104 §15; T-105 §16; T-106 §17; T-107 §18; T-108 §19 | `chk_part2_structure`, `chk_status_header`, `chk_two_file_kinds`, `chk_duality_clause`, `chk_strata`, `chk_combination_laws`, `chk_evolution_params`, `chk_composition`, `chk_determinism` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC2 — every normative decision carries Design notes (rationale, alternatives, sources) | T-102–T-112 Design-notes clauses; T-112 consistency clauses | `chk_design_notes`, `chk_cross_refs` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC3 — Earth + dungeon re-expressed as glob + atomic locus; ≥1 multi-parameter example | T-109 examples clauses | `chk_examples`, `chk_examples_multi_parameter` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC4 — extension prior art + naming decision recorded | T-111 appendix clauses | `chk_prior_art` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC5 — registry extended GLN-012+; v0.1 compatibility explicit | T-108 versioning/registry clauses | `chk_versioning`, `chk_registry`, `chk_v01_pin` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | AC6 — conformance checklist for INT-0003 | T-110 checklist clauses | `chk_conformance_checklist` |
| [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) | Compatibility meta — Part I (v0.1 profile) untouched | T-102 boundary clause; T-112 freeze clause | `chk_part1_frozen`, `chk_v01_pin`, `chk_suite_regression` |
| [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) | Realized v0.1 remains realized — no regression | (not modified) | `chk_suite_regression` (41/41 baseline), `chk_v01_pin` |

## Unit Tests (structural checks over SPEC.md)

### Cross-cutting structural checks
- `chk_part2_structure`: SPEC.md contains the ordered Part II headings §13–§22 (file kinds/duality → type strata → atomic loci/combination laws → evolution parameters → composition/crossref → determinism/generation → versioning/registry → worked examples → conformance checklist → prior-art appendix), with the intended titles.
- `chk_v01_pin`: `cargo test --test spec_conformance` is green at the tested head — the v0.1 conformance pin survives the revision intact.

### T-102 unit checks
- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- `chk_status_header`: the title line and status block contain "GLN v0.2", "INT-0002", "durable home", and a Part I = realized v0.1 profile statement.
- `chk_two_file_kinds`: §13 names exactly the two file kinds `.glob`/`.loc`, states what each may declare, and states the hosting relation ("valid only under exactly one globus").
- `chk_duality_clause`: §13 contains the satisfaction-vs-reconstruction wording, including "indefinite ranges or discontinuities".
- Stubs: none (static document checks).

### T-103 unit checks
- `chk_strata`: §14 defines sorts → kinds → aspects in order, restates "type of type, then aspect", asserts the per-stratum rules (every locus classified under exactly one declared kind; aspects declared and optional; sort names reserved and non-redeclarable), cites GLN-019 for placement violations, and states the strict-refinement property (every v0.1 declaration form remains valid for v0.2 files — no form is invalidated).

### T-104 unit checks
- `chk_combination_laws`: §15 defines atomic loci; requires a combination law; names the closed set (`disjoint-union`, `additive-measure`, `topological-join`, `sequence`) and defines the operation semantics of each law; cites GLN-015 for conflicts; states commutativity/order-independence for commutative laws.

### T-105 unit checks
- `chk_evolution_params`: §16 defines evolution parameters as declared types, zero-to-many; states `proper-time` as a conventional (non-reserved) name; cites GLN-016; defines conjunctive guards over the parameter tuple; and marks evaluation as deferred (behavior specified, execution out of scope).

### T-106 unit checks
- `chk_composition`: §17 defines binding to exactly one globus (GLN-013), cross-file duplicates (GLN-014), crossref anchor requirement (GLN-017), self-reference ban, acyclicity; defers loading to INT-0003.

### T-107 unit checks
- `chk_determinism`: §18 defines canonical form and SHA-256 content identity (GLN-018), deterministic resolution/composition/diagnostics, and the generation metaproperty over the declared evolution space ("deterministic generator", "replay").

### T-108 unit checks
- `chk_versioning`: §19 defines the identity-line version field (`version=0.2`), absence ⇒ v0.1, GLN-012 for invalid/conflicting values, and the compatibility statement (v0.1 files remain valid; version-gated features; no silent v0.1 semantics on v0.2 files).
- `chk_registry`: GLN-012..GLN-019 each appear exactly once in the Part II registry with a one-line meaning (017 registered as crossref structure — anchor, self-reference, acyclicity); GLN-001..GLN-011 remain present and unchanged in Part I.

### T-109 unit checks
- `chk_examples`: §20 contains Earth and dungeon sketches using only constructs defined in §§13–19 (same spellings), each showing glob/loc separation; the section is self-contained (sketches inline) and states that the repository's `examples/` remain v0.1 files pending INT-0003.
- `chk_examples_multi_parameter`: at least one example declares ≥ 2 evolution parameters and guards dynamics over the tuple; demonstrates a combination-law declaration; uses `proper-time` as a conventional parameter name.

### T-110 unit checks
- `chk_conformance_checklist`: §21 enumerates ≥ 7 items covering version declaration, file-kind placement, binding, combination laws, evolution parameters, content identity, crossref structure — each traced to a section + rule ID and an expected accept/reject outcome.

### T-111 unit checks
- `chk_prior_art`: §22 records Coq and Urbit (`.glob`), GPS and game-localization (`.loc`), the keep-the-names decision, and rejected alternatives (`.globus`/`.loci`, `.glb`, `.gln`).

### T-112 unit checks
- `chk_design_notes`: every chapter §13–§22 carries exactly one `Design notes` block with the labels Rationale, Alternatives, Sources.
- `chk_cross_refs`: every section reference and GLN ID cited in Part II resolves within the document (scripted approximate check + human inspection of the report).
- `chk_part1_frozen`: `git diff f665e62..<head> -- SPEC.md` shows hunks only at (a) the title line, (b) the status block, and (c) the Part II insertion opening after §12; the §1–§12 body is byte-identical; pinned strings survive verbatim (also proved independently by `chk_v01_pin`).

## Integration Tests

- **Intents:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md), [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- `chk_ac_traceability`: every AC1–AC6 row above confirmed against the artifacts at the tested head (chapter present, decision notes present, examples present, appendix present, registry present, checklist present).
- `chk_suite_regression`: the canonical runner at the tested head — `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test` — all green; expected 41/41 tests as at baseline `f665e62`.
- `chk_book_valid`: `check-book.sh` passes and `check-tracked.sh` reports the Book fully committed at the phase exit.

## End-to-End Tests

- **Status:** not-yet-possible
- **Unlocked by:** [INT-0003 GLN v0.2 reference implementation](../../../intents/INT-0003-gln-v0-2-implementation.md) — the definition has no executable parser until the implementation sprint is adopted; SPEC §21 (T-110) is its test oracle.
- **Rationale:** this sprint's acceptance oracle is the specification itself (INT-0002 AC1–AC6); E2E falsification of v0.2 requires the validator INT-0003 delivers. Hosted CI (`sprint-loops-ci.yml`) runs the v0.1 suite on `dev` pushes; it will confirm the no-regression property at the checkpoint push, and its conclusion is recorded in the Test phase report.
