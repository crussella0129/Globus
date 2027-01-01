# Plan Critique — Sprint 2

## Concerns

### C-001: `macos-latest` CI pins x86_64-only `darwin.zip` Lean archive, but `macos-latest` runners are arm64
- **Where:** `build-plan.md` T-211 E-2 and Notes (lines 151, 153); `test-plan.md` `test_ci_workflow_lean_steps` (line 100); research `toolchain-digests.md` line 18
- **Quote:** "`os_name` is `linux` on `Linux` (`RUNNER_OS`) and `darwin` on `macOS`" and "`eca187bcedcdd372d6c675cda394c6005b36194c7bcc3e4ecd5799b308e7f156` (darwin)"; test-plan checks "`989267d9…` full string and `eca187bc…` full string"
- **Failure mode:** intent-drift
- **Why it matters:** Official `actions/runner-images` README (`main`) maps `macos-latest` to `macOS 26 Arm64` (`arm64`) while `ubuntu-latest` is `x64`, and T-211 locks only the x86_64 `darwin` archive/hash, so `lean --version` and `lake build` on `macos-latest` cannot run native arm64 builds (breaking INT-0004 AC1 and INT-0005 AC1). The Lean v4.37.1 release API lists a separate arm64 asset `lean-4.37.1-darwin_aarch64.zip` (underscore in `_aarch64`) with digest `9a8b6e4ada5a92736a48dbb841fe7ce8a87a716adaa1b55cf84734e6c73f409d`.
- **Suggested response:** fix-in-plan — select archive and digest by `RUNNER_ARCH`/`uname -m` (keep `ubuntu-latest` → `linux.zip` / `989267d9…`; `macos-latest` on `ARM64`/`arm64` → `lean-4.37.1-darwin_aarch64.zip` / `9a8b6e4ada5a92736a48dbb841fe7ce8a87a716adaa1b55cf84734e6c73f409d`, with x86_64 `darwin.zip` / `eca187bc…` fallback if `X64`), derive the extracted root directory from the zip's top-level entry rather than assuming `lean-4.37.1-${os_name}` (or use matching `darwin_aarch64` name), add a `lean --version` smoke test in `lean` job, and update T-211 E-2/Notes and `test_ci_workflow_lean_steps` to assert `darwin_aarch64`, its digest, and the arch-selection branch. Also fix the stale "`unzip` with pinned SHA-256" mention in Risk Traceability line 160 to `zipfile`.

### C-002: T-206 Rust `test_*` promises have no owned `tests/*.rs` file and invert the T-206 → T-207 dependency
- **Where:** `build-plan.md` T-206 `Touches`/`Depends on` (lines 89–90) vs T-207 `Touches`/`Depends on` (lines 102–103); `test-plan.md` T-206 unit tests (lines 69–71)
- **Quote:** "`test_lean_cli_exit_and_output_contract` [`T-206/E-4`]: Rust integration assertions in `tests/lean_conformance.rs` invoking `globus-lean`"; "`test_axiom_audit_rejects_sorry_negative_probe` … asserted in script and Rust test via `Command`"; T-206 `Touches`: "`lean/Globus/Parse.lean`, …, `lean/lakefile.toml`, `lean/Globus.lean`"
- **Failure mode:** hidden-dep
- **Why it matters:** `test_lean_cli_exit_and_output_contract` is tagged `T-206/E-4` yet lives in `tests/lean_conformance.rs`, which is created by T-207 while T-207 declares `Depends on: T-206` (so T-206 cannot depend on T-207 without a cycle, and `tests/lean_conformance.rs` is absent from T-206 `Touches`). The other two `test_*` audit tests are named as Rust tests under test-plan's `cargo test --all` rule (line 26) but no task's `Touches` names a Rust test file that owns them.
- **Suggested response:** fix-in-plan — assign every Lean-binary-dependent Rust `#[test]` explicitly to an owning task and `Touches` path: either move `test_lean_cli_exit_and_output_contract` and the two audit Rust tests into T-207 (created in `tests/lean_conformance.rs`, re-tagging them to T-207 E-1/E-4-serving clauses or stating T-207 adds them to discharge T-206's runtime contract), or add a T-206-owned `tests/lean_*.rs` path to T-206 `Touches` and update T-210/T-211 CI/script `cargo test` invocations to include that target.

### C-003: Binary-dependent Rust tests conflict between CI `rust` job (`cargo test --all` without Lean) and CI `lean` job (only two `--test` targets)
- **Where:** `build-plan.md` T-211 E-2 and Notes (`rust` job commands); `test-plan.md` lines 69–71 (`test_lean_axiom_audit_passes_on_project`, `test_axiom_audit_rejects_sorry_negative_probe`, `test_lean_cli_exit_and_output_contract`)
- **Quote:** "`rust` job: … keep `- run: cargo fmt --check`, `- run: cargo clippy --all-targets -- -D warnings`, `- run: cargo test --all` as exact single-line steps" vs "`GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance --test lean_traceability`"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** In the `rust` matrix job on `ubuntu-latest` and `macos-latest`, Lean is never downloaded and `lake build` never runs, so any ungated Rust `#[test]` invoking `lake` or `.lake/build/bin/*` will fail `cargo test --all` and break INT-0004 AC1 / INT-0005 AC1 green CI. Conversely, if such tests live outside `lean_conformance.rs` and `lean_traceability.rs` (or skip whenever binaries are missing without checking `GLOBUS_REQUIRE_LEAN`), CI `lean` job never executes them at all, leaving `--self-test` audit negative probes unenforced in CI.
- **Suggested response:** fix-in-plan — route every test in `tests/lean_conformance.rs` that invokes Lean binaries through the same skip/require gate (skip only when binary absent and `GLOBUS_REQUIRE_LEAN != "1"`; hard fail when `GLOBUS_REQUIRE_LEAN=1` and binary absent), and ensure all binary-dependent Rust tests live in targets executed by the CI `lean` job's `GLOBUS_REQUIRE_LEAN=1 cargo test …` command (add extra `--test` targets to T-211 E-2 and T-210 scripts if any test lives elsewhere). Add a workflow assertion that CI `lean` job actually runs each of those targets.

### C-004: `test_ci_workflow_lean_steps` and the `T-207/E-3` test do not prove conformance executes (and never skips silently) in CI
- **Where:** `build-plan.md` T-211 E-2 and T-207 E-3 (lines 108, 151); `test-plan.md` `test_conformance_requires_lean_binary_when_env_set` (line 78), `test_ci_workflow_lean_steps` (line 100), `e2e_hosted_ci_matrices` (line 123), Intent Traceability AC5 (line 17)
- **Quote:** "`test_ci_workflow_lean_steps` … verifies `lake build`, `globus-lean-tests`, `globus-lean-audit`, `leanchecker`, `GLOBUS_REQUIRE_LEAN=1`, `lean-4.37.1-`, `.zip`"; "`test_conformance_requires_lean_binary_when_env_set` … unit-tests the pure decision function `shouldSkipLeanConformance(binaryExists, requireLeanEnv)`"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** `test_ci_workflow_lean_steps` checks only the bare substring `GLOBUS_REQUIRE_LEAN=1` and never checks `cargo test` or `lean_conformance` in the `lean` job, while `e2e_hosted_ci_matrices` only checks job conclusions — so CI passes green with zero conformance runs in CI, violating INT-0004 AC5 ("executed in CI") and the research green-by-nothing mitigation. Likewise testing a detached boolean helper does not verify `test_conformance_corpus` calls it, and "outside CI enforcement" is undefined when GitHub Actions sets `CI=true`/`GITHUB_ACTIONS=true` in the `rust` job where `GLOBUS_REQUIRE_LEAN` is unset.
- **Suggested response:** fix-in-plan — require `test_ci_workflow_lean_steps` to assert within `lean:` job run steps a `cargo test` invocation containing `--test lean_conformance` (and `--test lean_traceability` per E-2) with `GLOBUS_REQUIRE_LEAN=1`. Rewrite T-207 E-3's condition unambiguously (skip iff binary missing and `GLOBUS_REQUIRE_LEAN` is not `"1"`, documenting that CI `rust` job skips via this rule) and test the actual conformance runner entry function with injected missing-binary paths and env values.

### C-005: README still asserts content identity is "invariant under renaming" citing SPEC §18.2
- **Where:** `README.md` lines 20–22; `build-plan.md` T-202 `Touches` (line 44), T-202 E-3 (line 50), T-209 `Touches`/E-1/E-2/Notes
- **Quote:** README: "`invariant under renaming, reordering, and reformatting. ([SPEC §18.2](SPEC.md))`"
- **Failure mode:** intent-drift
- **Why it matters:** T-202 removes renaming stability from SPEC §18.2 and T-204 proves `renaming_not_invariant`, yet T-209 only updates the claims register and verification ladder, leaving README's Gödelian bullet contradicting both the corrected SPEC and a machine-checked theorem cited in this sprint.
- **Suggested response:** fix-in-plan — correct README line 21 in T-202 (adding `README.md` to T-202 `Touches`) changing it to invariance under declaration order and formatting/comments (not renaming), and assert in `test_spec_identity_no_renaming_claim` that README does not claim renaming invariance.

### C-006: `test_readme_rung4_column_and_ladder_text` expects 5 columns for a 3-column table gaining 1 column
- **Where:** `test-plan.md` line 87; `build-plan.md` T-209 E-1 and Notes; `README.md` line 65
- **Quote:** "`README claims register header has \`Rung 4 (Lean)\` column with 5 columns per data row`"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** README claims register has 3 columns (`#`, `Claim (formal shape)`, `Status`), so adding one column produces 4 columns — a test asserting 5 fails. Test also omitted E-1's links requirement.
- **Suggested response:** fix-in-plan — change expected count from 5 to 4 and add assertions that rung-4 text links `docs/lean-traceability.md` and `INT-0004`.

### C-007: T-208 requires/tests a `README.md` link it does not own, while its dependent T-209 owns `README.md` edits
- **Where:** `build-plan.md` T-208 `Touches`, E-1, E-2; T-209 `Touches`/`Depends on`; `test-plan.md` E-1 test
- **Quote:** T-208 E-2 "`README.md` claims register table links to `docs/lean-traceability.md`"
- **Failure mode:** hidden-dep
- **Why it matters:** T-208's test would fail at T-208 boundary before T-209 adds the README link. Link assertions also split inconsistently between build plan and test plan.
- **Suggested response:** fix-in-plan — move README link requirement to T-209 E-1 and `test_readme_rung4_column_and_ladder_text`; put `docs/SUMMARY.md` link requirement into T-208 E-1 text and test.

### C-008: Dangling test names in Intent Traceability, unassigned/mis-tagged `GlobusTest` tests, and hedged SHA-256 vector requirement
- **Where:** `test-plan.md` traceability rows and T-201 unit tests; `build-plan.md` T-206 E-2
- **Quote:** "`GlobusTest.testLawDefaultAndClosedSet`", "`testSha256BlockBoundaries`", "`GlobusTest.testNaiveAndRenamingCounterexamples`", "`GlobusTest.testTypesSortRanksAndRuleCodes`", "million-`a` check via deterministic generator **or** …"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Several names were never defined or assigned to suites; `testTypesSortRanksAndRuleCodes` was mis-tagged to unrelated clauses; "or" hedge dropped required boundary vector.
- **Suggested response:** fix-in-plan — remove/replace dangling names, assign each `GlobusTest` function to a defined suite owned at its task boundary, retag correctly, and require 56-byte and 64-byte vectors unconditionally.

### C-009: T-203 E-2 names `tjCombine` and `seqCombine` but `testCombineLegalityAcceptReject` never tests them
- **Where:** `build-plan.md` T-203 E-2; `test-plan.md` `GlobusTest.testCombineLegalityAcceptReject`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Grouped wording attached measure errors to all four functions and test omitted `tjCombine`/`seqCombine`.
- **Suggested response:** fix-in-plan — separate each function's expected result in E-2 and extend test to evaluate `tjCombine` and `seqCombine`.

### C-010: INT-0005 AC3's SPEC "Windows-reserved fixture-name avoidance" sub-requirement has no SPEC work or SPEC test
- **Where:** `INT-0005` AC3; `build-plan.md` T-202 E-4
- **Failure mode:** intent-drift
- **Why it matters:** SPEC text requirement was not in any task EARS or SPEC text test.
- **Suggested response:** fix-in-plan — add reserved-name avoidance to T-202 E-4 and `test_spec_host_path_cross_platform_rules`.

### C-011: INT-0004 AC3 LF/CRLF canonical invariance only has an unconnected `toCRLF` roundtrip lemma; test mis-tagged to `T-204/E-2`
- **Where:** `INT-0004` AC3; `build-plan.md` T-204 E-1/E-2, T-206 `Parse` notes; `test-plan.md`
- **Failure mode:** intent-drift
- **Why it matters:** Roundtrip lemma alone didn't connect `eolNormalize` to parser or canonical content identity; test mis-tagged and AC3 row omitted EOL verification.
- **Suggested response:** fix-in-plan — make parser normalize EOL via `eolNormalize` first, add parser-linked theorem and runtime LF/CRLF content-identity comparison, fix tags and AC3 traceability row.

### C-012: `GLN-007` never fires on any conformance corpus file (no `gln007` fixture anywhere)
- **Where:** `build-plan.md` T-207 `Touches`/E-2; research §5 item 5
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Research promised dedicated fixtures for each rule, but no fixture triggered GLN-007.
- **Suggested response:** fix-in-plan — add `gln007-undeclared-edge-kind.glob` and expected rule sets asserting GLN-007 (and explicit expected sets for all existing invalid fixtures).

### C-013: Research "false Unix universality" risk claims README states exact tested OSes, but neither T-209 nor T-210 requires it
- **Where:** research §4 risk; `build-plan.md` Risk Traceability, T-209 E-2
- **Failure mode:** missing-risk
- **Why it matters:** Risk Traceability mapped README platform-accuracy risk to T-209 but T-209 EARS/test never required naming tested OSes.
- **Suggested response:** fix-in-plan — extend T-209 E-2 and `test_readme_rung4_column_and_ladder_text` to require naming exact tested platforms and stating BSD/other Unix are not CI-tested.

### C-014: AC↔task traceability lists disagree across `## Intents`, task `Acceptance criterion` fields, test-plan rows, and `INT-0005` Work evidence
- **Where:** `build-plan.md` `## Intents`, task AC fields, `test-plan.md` traceability, `INT-0005` Work evidence
- **Failure mode:** intent-drift
- **Why it matters:** Four different task lists/AC mappings made Test phase traceability ambiguous.
- **Suggested response:** fix-in-plan — define one canonical AC → task/EARS mapping applied identically to all four places and verify `Intent` fields and Work evidence task lists match it.

## Confidence
block
