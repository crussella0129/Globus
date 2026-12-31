Finalized - DO NOT EDIT

# Sprint 0 Build Plan

## Intents

- [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) — state: planned; acceptance criteria covered: AC1 spec primitives (T-001), AC2 serialization choice + rationale (T-001), AC3 golden examples (T-005, T-006), AC4 seeded-invalid rejection with rule-named diagnostics (T-003, T-004, T-007), AC5 single-command tests + CI execution (T-008, T-009). All five criteria covered; none weakened.

Serialization decision made at plan time (refines AC2 without changing it): a
small hand-written line/block grammar called **GLN** (Globus Notation), parsed
by a pure-std Rust implementation. This follows the research recommendation
(stdlib-only, supply-chain-trivial) instead of TOML/YAML/JSON which would drag
external crates into a format whose semantics are the actual deliverable.

## Schema Tree

- Sprint Goal
  - Specification
    - T-001: Author SPEC.md v0.1 — GLN grammar, semantics, rule-ID registry, reserved slots
  - Implementation
    - T-002: Cargo workspace scaffold + GLN parser to ordered AST with spans
    - T-003: Symbol table — closed-world existence, identity uniqueness, stratification checks
    - T-004: Nesting-rule and edge-topology validation
    - T-007: Seeded invalid-case fixture suite exercising the diagnostic contract
    - T-008: CLI binary `globus validate <file>` — exit codes and stream contract
  - Examples and proof
    - T-005: Golden example `examples/earth.glob` (spherical integral nesting)
    - T-006: Golden example `examples/dungeon.glob` (room graph, typed edges, appear/disappear/change slots)
  - Automation
    - T-009: Host CI workflow running fmt + clippy + test

## Execution Sequence

### T-001: Author SPEC.md v0.1 defining GLN grammar, semantics, and rule-ID registry

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** SPEC.md
- **Depends on:** (none)
- **Acceptance criterion:** AC1 (spec defines all core primitives) and AC2 (format chosen and documented with rationale).
- **Success criterion (EARS):**
  - **WHEN** SPEC.md is checked against the required primitive list (Globus identity; type-of-type classification; Locus; void/empty types; nesting rules; typed edges; closed-world existence rule), **THEN** it **SHALL** contain a syntax and semantics section for every primitive.
  - **WHEN** the serialization choice is recorded in SPEC.md, **THEN** it **SHALL** include the rationale for the stdlib-only hand-written grammar over adopting an external format.
  - **WHEN** a validation rule is cited anywhere in the project, **THEN** it **SHALL** carry a stable rule ID (GLN-nnn) registered in SPEC.md so diagnostics can name it.
- **Notes:** Reserve (but do not give resolution semantics to) syntax slots for cross-Globus references and proper-time parameters, per INT-0001 Consequences; document the `Diagnostic { rule_id, message, span }` contract shared with T-003/T-004/T-007.

### T-002: Scaffold Cargo workspace and implement the GLN parser producing an ordered AST with spans

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** Cargo.toml, src/lib.rs, src/gln/mod.rs, src/gln/ast.rs, src/gln/parse.rs
- **Depends on:** T-001
- **Acceptance criterion:** Foundation for AC3/AC4 — every validator rule operates on parser output.
- **Success criterion (EARS):**
  - **WHEN** the parser is given syntactically valid GLN source, **THEN** it **SHALL** return an `Ok` AST that preserves declaration order and attaches a byte span to every declaration node.
  - **WHEN** the parser is given malformed input, **THEN** it **SHALL** return `Err(ParseError)` carrying line, column, and the expected-token context.
- **Notes:** Zero external crates — standard library only (research risk mitigation). Inline `#[cfg(test)]` unit tests. Run `cargo fmt` and `cargo clippy` before the commit boundary (project tooling hygiene).

### T-003: Implement the symbol table enforcing closed-world existence, identity uniqueness, and stratification

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** src/validate/mod.rs, src/validate/symbols.rs, src/validate/rules.rs
- **Depends on:** T-002
- **Acceptance criterion:** AC4 core behavior (undeclared ⇒ rejected) realizing the README's existence rule; AC1 semantics made executable.
- **Success criterion (EARS):**
  - **WHEN** any declaration references an entity not declared in the same Globus file, **THEN** the validator **SHALL** reject with rule `GLN-001` (undeclared reference) and a span pointing at the offending reference.
  - **WHEN** a file contains duplicate Globus identity declarations, **THEN** the validator **SHALL** reject with rule `GLN-002`.
  - **WHEN** a type is classified under a type-of-type kind not declared in the file, **THEN** the validator **SHALL** reject with rule `GLN-003`.
  - **WHEN** a reserved cross-Globus reference slot is used in v0.1, **THEN** the validator **SHALL** reject with rule `GLN-010` (resolution out of scope) rather than silently accepting it.
- **Notes:** Rule IDs come from the T-001 registry; `rules.rs` owns the `Diagnostic` type and the registry lookup so T-007 fixtures can assert exact IDs.

### T-004: Implement nesting-rule and edge-topology validation

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** src/validate/nesting.rs, src/validate/edges.rs
- **Depends on:** T-003
- **Acceptance criterion:** Completes AC4 coverage for structural rules; prerequisite for meaningful golden examples (AC3).
- **Success criterion (EARS):**
  - **WHEN** a containment relationship violates the Globus-declared nesting rules, **THEN** the validator **SHALL** reject with rule `GLN-004` citing the violated nesting rule.
  - **WHEN** loci containment forms a cycle not permitted by the declared nesting rules, **THEN** the validator **SHALL** reject with rule `GLN-005`.
  - **WHEN** an edge endpoint does not resolve to a declared Locus, **THEN** the validator **SHALL** reject with rule `GLN-006`.
  - **WHEN** an edge declares a topology kind not declared in the file, **THEN** the validator **SHALL** reject with rule `GLN-007`.
- **Notes:** Deterministic appear/disappear/change declarations pass through validation unevaluated (declaration-only semantics per INT-0001 boundaries).

### T-005: Add golden example `examples/earth.glob` (spherical integral nesting taxonomy)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** examples/earth.glob
- **Depends on:** T-004
- **Acceptance criterion:** First half of AC3.
- **Success criterion (EARS):**
  - **WHEN** the library validator processes `examples/earth.glob`, **THEN** it **SHALL** return zero diagnostics.
  - **WHEN** `earth.glob` declares nested loci, **THEN** it **SHALL** demonstrate a containment chain of depth ≥ 2 (continent ⊃ nation ⊃ city style) governed by the declared nesting rules, with sphere-integral descriptors declared as data (unsolved).
- **Notes:** Mirrors the README's Planet-Earth worked example; keep prose comments minimal so the file doubles as grammar documentation.

### T-006: Add golden example `examples/dungeon.glob` (room graph with typed edges and dynamics slots)

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** examples/dungeon.glob
- **Depends on:** T-004
- **Acceptance criterion:** Second half of AC3; exercises typed edges and declarable dynamics.
- **Success criterion (EARS):**
  - **WHEN** the library validator processes `examples/dungeon.glob`, **THEN** it **SHALL** return zero diagnostics.
  - **WHEN** `dungeon.glob` declares rooms and connections, **THEN** its edges **SHALL** use at least two distinct topology kinds (door, valley pass, descent) with every endpoint resolving to a declared Locus.
  - **WHEN** a locus declares a deterministic appearance, disappearance, or change parameter, **THEN** the declaration **SHALL** parse and validate without evaluation — all three kinds named in the INT-0001 Intent are exercised.
- **Notes:** Mirrors the README's DnD room-by-room example; wikilink-style edges map to GLN typed edges. The file must include at least one `change` declaration slot so the intent's normative declarability sentence (appearance/disappearance/change) is fully covered end-to-end.

### T-007: Author the seeded invalid-case fixture suite against the diagnostic contract

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** tests/fixtures/invalid/undeclared_ref.glob, tests/fixtures/invalid/duplicate_identity.glob, tests/fixtures/invalid/cyclic_nesting.glob, tests/fixtures/invalid/bad_edge_endpoint.glob, tests/fixtures/invalid/cross_ref_unresolved.glob
- **Depends on:** T-004
- **Acceptance criterion:** AC4 — at least four seeded invalid cases, each rejection diagnostic naming the violated rule.
- **Success criterion (EARS):**
  - **WHEN** the validator processes each seeded invalid fixture, **THEN** it **SHALL** return at least one diagnostic whose `rule_id` matches the SPEC-registered rule for that violation and whose span falls inside the fixture source.
  - **WHEN** the fixture suite is enumerated by the test harness, **THEN** it **SHALL** cover at least five distinct violation classes (GLN-001, GLN-002, GLN-005, GLN-006, GLN-010).
- **Notes:** Fixtures are deliberately tiny — one violated rule each, so failures pinpoint the rule, not compound errors.

### T-008: Wire the CLI binary `globus validate <file>` with exit-code and stream contract

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** src/main.rs, Cargo.toml, tests/cli.rs
- **Depends on:** T-003, T-004, T-005, T-006, T-007
- **Acceptance criterion:** AC5 — tests run with a single standard toolchain command (`cargo test`), covering library, integration, and process boundaries.
- **Success criterion (EARS):**
  - **WHEN** `globus validate <valid-file>` completes successfully, **THEN** the process **SHALL** exit 0 and print a summary line (declarations checked, diagnostics count) to stdout.
  - **WHEN** `globus validate <invalid-file>` encounters violations, **THEN** the process **SHALL** exit nonzero and print every diagnostic — rule ID, message, span — to stderr.
  - **WHEN** `cargo test` is invoked, **THEN** all unit, integration, and CLI tests **SHALL** execute, with the CLI spawned via `env!("CARGO_BIN_EXE_globus")` and no third-party dev-dependencies.
- **Notes:** Keeps the "no crates needed" property end-to-end; exit codes are part of the v0.1 contract documented in SPEC.md.

### T-009: Establish host CI running fmt + clippy + test

- **Intent:** [INT-0001](../../../intents/INT-0001-minimal-globus-core.md)
- **Touches:** .github/workflows/sprint-loops-ci.yml (substrate-generated once Rust is detected; manual equivalent otherwise)
- **Depends on:** T-002
- **Acceptance criterion:** AC5 — CI executes the tests; also closes the research-flagged risk that the first checkpoint is green because nothing ran.
- **Success criterion (EARS):**
  - **WHEN** the workflow file exists on the `dev` branch, **THEN** it **SHALL** define a job that runs `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo test` on push and pull request events.
  - **WHEN** the workflow was produced manually instead of by substrate convergence, **THEN** it **SHALL** carry a header comment stating the fallback reason and the opt-out semantics of generated files.
  - **WHEN** substrate convergence generates the workflow with a job set that differs from the mandated commands, **THEN** amending the generated file in place **SHALL** be permitted — generation is create-if-absent, so deletion remains the only opt-out — and the file header **SHALL** record both its origin and any amendment.
- **Notes:** After T-002 lands `Cargo.toml`, re-run `deploy-substrate.sh --check`/convergence so github-provider CI generation sees a language; keep the pre-existing `.github/dependabot.yml` untouched (convergence never rewrites existing configuration).
