# Compiled `lean_exe` Axiom Audit Recipe — Empirical Verification (Sprint 2 Plan Phase)

Verified on WSL2 Ubuntu (`x86_64`, native ext4) with Lean `v4.37.1` and `lake build` using direct toolchain `bin/` on `PATH` (no elan proxies).

## Why `initSearchPath` is required in compiled `lean_exe`

`#eval` inside `lean` succeeded without calling `initSearchPath` because `lean_main` initializes `Lean.searchPathRef`. A compiled `lean_exe` executable's generated entry point does **not** call `Lean.initSearchPath`. Adding it as the **first statement of `main`** fixes this and also lets the binary run when invoked **directly** (e.g. from Rust `std::process::Command` on `.lake/build/bin/globus-lean-audit`) with **`LEAN_PATH` unset** — because package `.lake/build/lib/lean` is derived from `(← IO.appDir).parent.get! / "lib" / "lean"` (`IO.appDir` = `<pkg>/.lake/build/bin`, parent = `<pkg>/.lake/build`).

## Do NOT pass `loadExts := true`

With `(loadExts := true)`, `Lean.importModules` threw at runtime in a plain `IO` executable:
`enableInitializersExecution must be run before calling importModules (loadExts := true)`.
Default `importModules #[{ module := ... }] {}` (default `loadExts := false`) works without `enableInitializersExecution` and `Lean.collectAxioms` computed real axiom sets.

## Verified `main` body and types

Signatures checked by compiler during verification:
- `Lean.findSysroot (lean : String := "lean") : IO System.FilePath`
- `Lean.initSearchPath (leanSysroot : System.FilePath) (sp : Lean.SearchPath := ∅) : IO Unit`

```lean
import Lean
import Lean.Util.CollectAxioms

abbrev AuditM := StateT Lean.Environment IO

instance : Lean.MonadEnv AuditM where
  getEnv := get
  modifyEnv := fun f => modify f

def allowedAxioms : Array Lean.Name := #[``propext, ``Classical.choice, ``Quot.sound]
def axiomListAllowed (axs : Array Lean.Name) : Bool :=
  axs.all (fun a => allowedAxioms.contains a)

def axiomsOf (env : Lean.Environment) (n : Lean.Name) : IO (Array Lean.Name) := do
  let (axs, _) ← StateT.run (Lean.collectAxioms n) env
  return axs

def main (args : List String) : IO UInt32 := do
  Lean.initSearchPath (← Lean.findSysroot) [(← IO.appDir).parent.get! / "lib" / "lean"]
  if args.contains "--self-test" then
    let env ← Lean.importModules #[{ module := `Init }] {}
    let axSorry ← axiomsOf env ``sorryAx
    let ok1 := !axiomListAllowed axSorry
    let axGood ← axiomsOf env ``Nat.add
    let ok3 := axiomListAllowed axGood
    return if ok1 && ok3 then 0 else 1
  let env ← Lean.importModules #[{ module := `MyLib }] {}
  let names := env.constants.toList.foldl (fun acc (n, _) => if (`MyLib).isPrefixOf n then acc.push n else acc) #[]
  for n in names do
    let axs ← axiomsOf env n
    if !axiomListAllowed axs then
      IO.eprintln s!"bad axioms on {n}: {axs}"
      return 1
  IO.println s!"audited {names.size} decls under MyLib: clean"
  return 0
```

## Observed results (scratch package `MyLib` with 4 declarations)

- `lake build` → `Build completed successfully (12 jobs)` (C compiled, native ELF linked).
- `lake exe myaudit` → `audited 4 decls under MyLib: clean`, `lake_exe_exit=0`.
- `env -u LEAN_PATH ./.lake/build/bin/myaudit` (direct binary, `LEAN_PATH` unset) → `audited 4 decls under MyLib: clean`, `direct_exit=0`.
- `env -u LEAN_PATH ./.lake/build/bin/myaudit --self-test` (direct binary, `LEAN_PATH` unset) → `selftest_exit=0`.

For Globus, replace `MyLib` with `Globus`, audit namespace prefix `` `Globus ``, and keep the `names.size > 50` (or `>= 25`) plus 26-required-theorem-name presence assertions. `Globus` library files are classic non-`module` files so all `Globus.*` declarations are present in `env.constants`.
