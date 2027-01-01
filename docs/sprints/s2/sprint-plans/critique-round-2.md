# Plan Critique — Sprint 2

## Concerns

### C-001: `check_globus_lean_tests_runner` asserts per-suite stdout summaries that the T-203 harness contract does not require
- **Where:** `build-plan.md` T-203 Notes and T-206 E-2 / `test-plan.md` T-206 unit tests `check_globus_lean_tests_runner`
- **Quote:** build-plan T-203 Notes: "print `all tests passed` and exit `0`"; test-plan: "`lake exe globus-lean-tests` exits 0 and stdout contains pass summary for all four suites"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** T-203 stdout contract only promised `all tests passed`, whereas T-206 gate expected per-suite names on stdout. Round 1 C-001…C-014 verified resolved in substance.
- **Suggested response:** fix-in-plan — state in T-203 Notes that `main` prints a per-suite pass line naming each suite plus final `all tests passed` (or relax check). Recommended harmonization: per-suite `suite <name>: passed` lines + `all tests passed`, and state that explicitly in T-206 E-2.

### C-002: Single T-207 gate and `test_conformance_requires_lean_binary_when_env_set` are given two incompatible specs and three helper names
- **Where:** `build-plan.md` T-207 E-3 and Notes / `test-plan.md` T-207 intro and tests
- **Quote:** `Result<Outcome, String>` `Ok(Skipped)` vs `TestGateResult::{Skipped, Failed}` and `withLeanBinaryAt` / `withBinaryGate` / `shouldSkip`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Multiple gate signatures/return types/names for the same single gate.
- **Suggested response:** fix-in-plan — pin one gate function name/signature/return type (`withBinaryGate`) and state wrappers explicitly.

### C-003: T-209 E-3 states subset matching over backticked tokens while test-plan and Notes require exact `Theorems: [...]` list equality
- **Where:** `build-plan.md` T-209 E-1, E-3 / `test-plan.md`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** E-3 said subset over backticked tokens while test-plan and Notes required exact list equality of plain identifiers.
- **Suggested response:** fix-in-plan — plain `[a, b]` identifiers at cell start and exact list equality in E-3.

### C-004: `T-206/E-2` is the one EARS clause omitted from every AC mapping
- **Where:** `build-plan.md` `## Intents`, T-206 AC line, `test-plan.md` Intent Traceability column 3
- **Failure mode:** plan-test-mismatch
- **Why it matters:** T-206 E-2 (test harness runs all four suites and exits 0/1) had tests but was mapped to no AC in all three AC maps.
- **Suggested response:** fix-in-plan — add `T-206 E-2` to INT-0004 AC1 (or AC5) identically in all three places.

### C-005: `test_ci_workflow_matrix_os_coverage` block-splitting description references nonexistent `name:` job headers
- **Where:** `test-plan.md` T-211 `test_ci_workflow_matrix_os_coverage` vs `build-plan.md` Notes
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Jobs are keyed `rust:` and `lean:` at two-space indent, not `name:` keys.
- **Suggested response:** fix-in-plan — split on two-space-indent job-ID keys (`rust:`, `lean:`).

### C-006: `check_verify_script_structure` bullet omits its EARS tag
- **Where:** `test-plan.md` T-210 `check_verify_script_structure`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Only test bullet lacking a `T-xxx/E-y` tag.
- **Suggested response:** fix-in-plan — add `[T-210/E-1, T-210/E-2]`.

### C-007: Leftover drafting/count self-correction and invalid NAME example in T-207 descriptions
- **Where:** `test-plan.md` `test_conformance_expected_rule_sets` and `build-plan.md` T-207 Notes
- **Quote:** "all 16 non-valid files (15 invalid? Exact count…)" and "`globus upper-case`"
- **Failure mode:** plan-test-mismatch
- **Why it matters:** 16 vs 15 count contradiction; `upper-case` is a valid kebab-case NAME (`[a-z][a-z0-9-]*`), so `globus upper-case` would exit 0 rather than parse-error 2.
- **Suggested response:** fix-in-plan — state 15 invalid + 3 valid = 18 files cleanly and use `globus BadName` (uppercase `B` fails NAME).

### C-008: Minor Notes prose leftovers (`tjCombine` operands and T-206 "Update T-202 E-2" instruction)
- **Where:** `build-plan.md` T-203 Notes and T-206 Notes
- **Failure mode:** plan-test-mismatch
- **Why it matters:** `tjCombine` prose typed on links only while test mentioned `none` measures; T-206 Notes contained writer-to-writer instruction to edit T-202 E-2 (locked plan/SPEC not in T-206 `Touches`).
- **Suggested response:** fix-in-plan — concrete `tjCombine` parameter list matching test call shape; delete T-202 E-2 edit instruction.

## Confidence
proceed-with-caveats
