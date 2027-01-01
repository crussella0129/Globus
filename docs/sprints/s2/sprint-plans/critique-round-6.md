# Plan Critique — Sprint 2

## Concerns

### C-001: `lean/Globus.lean` root-module imports are required by the audit's `importModules` but never specified in EARS or Notes
- **Where:** `build-plan.md` T-201/T-203/T-204/T-205/T-206 `Touches` vs T-201 Notes and T-206 E-1 / Notes
- **Quote:** "`globs = [\"Globus\", \"Globus.*\"]`" and "`let env ← Lean.importModules #[{ module := `Globus }] {}`"
- **Failure mode:** hidden-dep
- **Why it matters:** `lake build` compiles `globs` submodules, but `importModules #[{ module := `Globus }]` only loads modules transitively `import`ed by `Globus.lean`; root `Globus.lean` imports needed explicit specification.
- **Suggested response:** fix-in-plan — state in T-201 Notes and T-206 E-1/Notes that `lean/Globus.lean` imports all seven library modules (`Globus.Types`, `Combine`, `Sort`, `Sha256`, `Canonical`, `Checks`, `Parse`).

### C-002: `test_lean_audit_cli_and_self_test` is tagged `T-207/E-1` although it never touches the corpus comparison clause
- **Where:** `test-plan.md` T-207 `test_lean_audit_cli_and_self_test` / `build-plan.md` T-207 Notes
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Test runs `globus-lean-audit` and `--self-test` via `withAuditBinary` gate, exercising `T-206/E-3` exit contract and `T-207/E-3` gate rather than `T-207/E-1` corpus comparison.
- **Suggested response:** fix-in-plan — retag to `[T-207/E-3, T-206/E-3]` (and Notes cross-reference).

## Confidence
proceed-with-caveats
