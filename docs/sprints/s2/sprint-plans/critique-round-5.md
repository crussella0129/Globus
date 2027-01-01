# Plan Critique — Sprint 2

## Concerns

### C-001: `globus-lean-audit` recipe never calls `Lean.initSearchPath`, so a compiled `lean_exe` audit binary fails `importModules` despite `lake exe` setting `LEAN_PATH`
- **Where:** `build-plan.md` T-206 E-3 and Notes / `test-plan.md` audit tests, T-207 `test_lean_audit_cli_and_self_test`, T-211 CI audit steps
- **Failure mode:** plan-test-mismatch
- **Why it matters:** `Lean.searchPathRef` is only populated from `LEAN_PATH` inside `Lean.initSearchPath`, and generated `lean_exe` entry points never call it (verified by critic via source and disassembly). Also direct `Command` execution of `.lake/build/bin/globus-lean-audit` has no `LEAN_PATH` in env unless binary derives package `lib/lean` from `IO.appDir`.
- **Suggested response:** fix-in-plan — run `Lean.initSearchPath (← Lean.findSysroot) [(← IO.appDir).parent.get! / "lib" / "lean"]` as first statement of `main` before `importModules` calls.

### C-002: `test_ci_workflow_lean_steps` bare `actions/checkout` absence needle clashes with comment inside copied manual checkout block
- **Where:** `test-plan.md` `test_ci_workflow_lean_steps` / `build-plan.md` T-211 E-2
- **Quote:** "`actions/checkout` absent" vs `# Manual checkout: actions/checkout@v4 cannot negotiate this repo's`
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Verbatim manual checkout block comments contain `actions/checkout`, so bare `contains("actions/checkout") == false` fails even with no checkout action invoked.
- **Suggested response:** fix-in-plan — use `uses: actions/checkout` absence needle (consistent with `test_ci_workflow_manual_checkout_every_job`), explicitly permitting comment mentions.

## Confidence
block
