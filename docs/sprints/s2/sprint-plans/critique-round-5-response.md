# Response to Plan Critique Round 5 (C-001, C-002)

Both fixed and empirically verified on a **compiled** `lean_exe` (not just `#eval` under `lean`) on WSL Lean 4.37.1 — full record saved in `docs/sprints/s2/sprint-research/compiled-audit-recipe.md` (also linked from research `## Artifacts` and INT-0004 Transition history):

- **C-001:**
  - Added `Lean.initSearchPath (← Lean.findSysroot) [(← IO.appDir).parent.get! / "lib" / "lean"]` as the **first statement of `main`** in T-206 Notes (compiler-checked types: `findSysroot (lean : String := "lean") : IO FilePath`; `initSearchPath (leanSysroot : FilePath) (sp : SearchPath := ∅) : IO Unit`). `(← IO.appDir).parent.get! / "lib" / "lean"` resolves to `<pkg>/.lake/build/lib/lean` for an executable at `<pkg>/.lake/build/bin/<exe>`, so direct Rust `Command` execution of `.lake/build/bin/globus-lean-audit` works **without `LEAN_PATH` in the child environment**.
  - Also empirically tested `(loadExts := true)` during verification and **rejected** it: it threw `enableInitializersExecution must be run before calling importModules (loadExts := true)` in plain `IO` `main`. Locked recipe explicitly uses default `loadExts := false` and warns not to pass `loadExts := true`.
  - Three execution modes verified green (`exit 0`) in a scratch compiled Lake package:
    - `lake exe myaudit` → `lake_exe_exit=0` (`audited 4 decls under MyLib: clean`)
    - `env -u LEAN_PATH ./.lake/build/bin/myaudit` → `direct_exit=0`
    - `env -u LEAN_PATH ./.lake/build/bin/myaudit --self-test` → `selftest_exit=0`
- **C-002:** Changed absence needle in both `build-plan.md` T-211 E-2 and `test-plan.md` `test_ci_workflow_lean_steps` from bare `actions/checkout` to `uses: actions/checkout`, explicitly noting comment lines inside the verbatim manual checkout block (or header comments) mentioning `actions/checkout` are permitted — matching `test_ci_workflow_manual_checkout_every_job`.

Mechanical plan verifier re-run: `errors: 0`. `check-book.sh`: valid v2 Book (5 intent chapters). `research-budget.sh`: `files=15 sources=4`.
