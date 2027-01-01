# Response to Plan Critique Round 6 (C-001, C-002)

Both fixed:
- **C-001:** T-201 Notes now specifies the root `lean/Globus.lean` import convention for every module task (imports all modules created so far, explicitly explaining why `lakefile.toml` `globs` alone is insufficient for `importModules` via root `Globus`). T-206 E-1 now explicitly requires `lean/Globus.lean` to contain `import` lines for all seven library modules `Globus.Types`, `Globus.Combine`, `Globus.Sort`, `Globus.Sha256`, `Globus.Canonical`, `Globus.Checks`, and `Globus.Parse` as part of E-1 itself.
- **C-002:** `test_lean_audit_cli_and_self_test` retagged in both `test-plan.md` and `build-plan.md` T-207 Notes to exercise the `T-207/E-3` gate wrapper and `T-206/E-3` executable exit contract (no longer tagged `T-207/E-1`).

Mechanical verifier (`fix-and-verify-plans.py`) re-run: `errors: 0`.
