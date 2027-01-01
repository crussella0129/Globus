# Plan Critique — Sprint 2

## Concerns

### C-001: T-203 `testCombineLegalityAcceptReject` `tjCombine` snippet fails Lean elaboration (and executable compilation)
- **Where:** `test-plan.md` T-203 `GlobusTest.testCombineLegalityAcceptReject` vs `build-plan.md` T-203 Notes
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Curried `l 1 2` on `Region E = E → Prop` fails arity; `decide` on `Prop` with match-bound function variables fails `Decidable` synthesis (verified via `lean --stdin` on pinned v4.37.1).
- **Suggested response:** fix-in-plan — use pair link `E := Nat × Nat` membership `l (1, 2)` and kernel theorem via `simp [tjCombine, union]`; runtime Bool check via `exceptIsOk`.

### C-002: T-206 `globus-lean-audit` Notes recipe calls module-private `CollectAxioms` functions and 1-argument `importModules`
- **Where:** `build-plan.md` T-206 Notes axiom audit recipe
- **Failure mode:** plan-test-mismatch
- **Why it matters:** `CollectAxioms.runM` and `collectAndGet` lack `public` in `module` file `CollectAxioms.lean` (`Unknown identifier` from external modules), and `Lean.importModules` requires `opts` argument (`{}`).
- **Suggested response:** fix-in-plan — use public `Lean.collectAxioms` after `Lean.importModules #[{ module := `Globus }] {}`, run via public monad (`StateT Lean.Environment IO` with `MonadEnv` instance — verified compiling and running on Lean 4.37.1 in `probes/VerifiedRecipes.lean`).

### C-003: T-207 E-1 still names removed `runConformanceCorpus(root, binary, requireLean)` runner function
- **Where:** `build-plan.md` T-207 E-1
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Contradicted single-gate design calling `compare_corpus` inside `withLeanBinary`.
- **Suggested response:** fix-in-plan — reference `compare_corpus(root, binary)` via `withLeanBinary` in E-1.

### C-004: T-208 E-2 still contains the "backticked" qualifier on `Theorems:` citation lists
- **Where:** `build-plan.md` T-208 E-2 and Notes
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Contradicted bare `[name1, name2]` parser; Notes also showed quoted `["name1", "name2"]` variant.
- **Suggested response:** fix-in-plan — plain unbackticked `[name1, name2]` only in E-2 and Notes.

### C-005: `test_spec_identity_no_renaming_claim` checks only half of T-202 E-3's forbidden strings and uses an `or` hedge
- **Where:** `test-plan.md` T-202 `test_spec_identity_no_renaming_claim`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Checked only one forbidden phrase per file and had an `or` hedge on README wording.
- **Suggested response:** fix-in-plan — check both forbidden phrases absent and all four invariance markers present on each of SPEC §18.2 and README bullet separately (with exact shared phrase `invariant under declaration order, comments, formatting, and CRLF/LF line-ending normalization` in T-202 E-3 and exact README bullet text in Notes).

## Confidence
proceed-with-caveats
