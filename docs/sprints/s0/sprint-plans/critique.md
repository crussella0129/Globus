# Plan Critique — Sprint 0

## Concerns

### Round 1 — initial adversarial review (verdict: proceed-with-caveats)

#### C-001: Normative "change" declarability has no EARS clause or test
- **Where:** `INT-0001` Intent paragraph / `build-plan.md` T-004 Notes, T-006 / `test-plan.md` T-006 integration tests
- **Quote:** Intent: "Deterministic appearance/disappearance/change of loci must be declarable, even if dynamics evaluation is deferred." T-004 Notes: "Deterministic appear/disappear/change declarations pass through validation unevaluated." T-006 only tests: "WHEN a locus declares a deterministic appearance/disappearance parameter…"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** The intent states a normative "must" for three declaration kinds (appearance, disappearance, change), but only two are exercised; `change` appears solely in a T-004 note with no EARS clause and no named test (`test_dungeon_dynamics_slot_parses_unevaluated` covers only appear/disappear). A regression that drops `change` from the grammar would ship green.
- **Suggested response:** fix-in-plan — extend T-006's dynamics clause/test to include a `change` declaration slot, or add an explicit deferral note in the intent.

#### C-002: T-008 CLI-contract EARS clauses are untraced in the intent-traceability table
- **Where:** `test-plan.md` Intent Traceability (AC5 row) vs `build-plan.md` T-008 EARS clauses 1–2 and T-009 EARS clause 2
- **Quote:** T-008: "WHEN `globus validate <invalid-file>` encounters violations, THEN the process SHALL exit nonzero and print every diagnostic — rule ID, message, span — to stderr." The AC5 trace row lists only `test_cli_binary_contract_via_cargo_bin_exe, test_ci_workflow_runs_cargo_test`; the test that actually verifies this behavior, `test_cli_validate_examples_and_fixtures`, appears only under the AC3(a) row. T-009's manual-fallback header clause likewise has no mapped test.
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Every EARS clause needs a matching named test *and* traceability; two T-008 clauses and one T-009 clause are verified (at best implicitly) by a test attributed to a different acceptance criterion, so a reviewer pruning "AC3" coverage would silently delete the CLI-contract verification.
- **Suggested response:** fix-in-plan — add trace rows (or cross-references) linking T-008's exit-code/stdout/stderr clauses to `test_cli_validate_examples_and_fixtures` under AC5.

#### C-003: `test_cli_binary_contract_via_cargo_bin_exe` asserts something a test cannot observe
- **Where:** `test-plan.md` End-to-End Tests
- **Quote:** "verifies the AC5 single-command property structurally — `cargo test` discovery includes tests/cli.rs and the binary target exists in Cargo metadata visible to the test harness."
- **Failure mode:** EARS-vague
- **Why it matters:** From inside a running test you cannot verify that `cargo test` *discovers* suites or that metadata "includes" targets; the only observable facts are that `env!("CARGO_BIN_EXE_globus")` resolved (already exercised by `test_cli_validate_examples_and_fixtures`) and that the test file itself ran. As written, the test either duplicates the other E2E test or asserts a tautology, leaving AC5's "single standard toolchain command" claim structurally unverified.
- **Suggested response:** fix-in-plan — redefine the test as an assertion that `CARGO_BIN_EXE_globus` resolves and executes `globus validate` on a temp file, or drop it and rely on the existing E2E test plus the trace row.

#### C-004: GLN serialization decision and its rationale live only in sprint prose
- **Where:** `build-plan.md` Intents section / `INT-0001` Rationale & Alternatives
- **Quote:** build-plan: "a small hand-written line/block grammar called **GLN** (Globus Notation)… instead of TOML/YAML/JSON which would drag external crates into a format whose semantics are the actual deliverable." INT-0001 Alternatives lists four rejected approaches but none concerns the serialization format; the decision "refines AC2" yet appears nowhere in the intent chapter.
- **Failure mode:** intent-drift
- **Why it matters:** AC2's deliverable ("format chosen and documented with rationale") is scheduled to live in SPEC.md, a sprint artifact that does not exist yet, while the binding rationale (rejecting TOML/YAML/JSON on supply-chain grounds) exists only in transient sprint prose — exactly the pattern the drift screen targets. If SPEC.md is ever revised, the intent gives no anchor.
- **Suggested response:** fix-in-plan — add one sentence to INT-0001 Rationale/Alternatives recording the stdlib-only hand-written grammar decision, or explicitly designate SPEC.md as the durable home for AC2 documentation.

#### C-005: T-009 mandates workflow content that substrate generation may not produce, with no reconciliation clause
- **Where:** `build-plan.md` T-009 EARS + Notes
- **Quote:** "WHEN the workflow file exists on the `dev` branch, THEN it SHALL define a job that runs `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo test`" alongside Notes: "re-run `deploy-substrate.sh --check`/convergence so github-provider CI generation sees a language" and clause 2 referencing "the opt-out semantics of generated files."
- **Failure mode:** hidden-dep
- **Why it matters:** If substrate convergence generates the workflow but its job set differs from the mandated fmt+clippy+test list, neither EARS clause resolves the conflict: clause 1 demands specific content, clause 2 only handles the *manual* fallback, and editing a substrate-generated file may violate its opt-out/regeneration semantics. The dependency on an external generator's output shape is undeclared.
- **Suggested response:** fix-in-plan — add a clause stating what happens when generated workflow content diverges from clause 1 (e.g., generate-then-amend is permitted, or the generated workflow is authoritative and clause 1 relaxes accordingly).

### Primary-agent responses to Round 1 (all fix-in-plan)

- **C-001: applied.** T-006 EARS clause extended to all three deterministic declaration kinds (appearance, disappearance, change); Schema Tree label updated post-verdict; integration test renamed `test_dungeon_dynamics_slots_parse_unevaluated` and extended to assert a `change` declaration parses and validates unevaluated.
- **C-002: applied.** AC5 traceability rebuilt into two rows attributing T-008 exit-code/stdout/stderr clauses and the T-009 origin-header clause to named tests (`test_cli_validate_examples_and_fixtures`, `test_ci_workflow_origin_header`); the CLI test is traced under both AC3(a) and AC5.
- **C-003: applied (drop variant).** `test_cli_binary_contract_via_cargo_bin_exe` removed as tautological; its observable content folded into `test_cli_validate_examples_and_fixtures` (compilation of the test itself proves the binary target exists and `CARGO_BIN_EXE_globus` resolves).
- **C-004: applied.** INT-0001 Rationale and Alternatives amended in the stable chapter to record the stdlib-only GLN grammar decision and designate SPEC.md as the durable home of AC2 documentation; transition-history entry appended (no state change).
- **C-005: applied.** T-009 gains a reconciliation EARS clause: generate-then-amend is permitted because substrate generation is create-if-absent (deletion remains the opt-out); the workflow header must record origin and any amendment, verified by `test_ci_workflow_origin_header`.

### Round 2 — verification re-review: all five concerns RESOLVED

- C-001 RESOLVED — T-006 exercises all three declaration kinds; Notes require a `change` slot; the renamed test asserts each kind parses and validates unevaluated; trace table and integration section consistent.
- C-002 RESOLVED — AC5 rebuilt into two rows attributing exact clauses to named tests; CLI test dual-traced under AC3(a) and AC5; no stale references remain.
- C-003 RESOLVED — tautological test gone; observable substitute stated in the plan (compilation proves binary target and `CARGO_BIN_EXE_globus` resolution).
- C-004 RESOLVED — decision recorded in the stable intent chapter (Rationale + Alternatives + transition history), SPEC.md designated as durable AC2 home.
- C-005 RESOLVED — reconciliation clause added with header-provenance requirement, verified by the new origin-header test.
- New concerns: none — amendments internally consistent (uniform test naming, partitioned AC5 coverage without gaps or overlap, mutually exclusive T-009 clauses each traced). One cosmetic observation (Schema Tree staleness on T-006) was addressed post-verdict.

## Confidence
clean
