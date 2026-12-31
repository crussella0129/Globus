import Lean
import Lean.Util.CollectAxioms
import Globus

/-!
# `globus-lean-audit` executable axiom-cleanliness gate

Audits all declarations in namespace `Globus` (from library `Globus` imported at
runtime) requiring axiom dependencies ⊆ `{propext, Classical.choice, Quot.sound}`
and presence of required core theorems. `--self-test` verifies the allowlist
rejects real `sorryAx` axiom sets and non-allowlisted native-decide axiom names.
-/

namespace GlobusAuditTool

abbrev AuditM := StateT Lean.Environment IO

instance : Lean.MonadEnv AuditM where
  getEnv := get
  modifyEnv := fun f => modify f

def axiomsOf (env : Lean.Environment) (n : Lean.Name) : IO (Array Lean.Name) := do
  let (axs, _) ← StateT.run (Lean.collectAxioms n) env
  return axs

def requiredTheorems : Array Lean.Name := #[
  ``Globus.disjoint_comm,
  ``Globus.du_region_comm,
  ``Globus.am_comm,
  ``Globus.am_ok_iff,
  ``Globus.tj_region_comm,
  ``Globus.tj_links_comm,
  ``Globus.sequence_not_comm,
  ``Globus.tjCombine_ok,
  ``Globus.tj_sample_membership,
  ``Globus.canonical_perm_invariant,
  ``Globus.canonical_presentation_irrelevant,
  ``Globus.contentIdentity_perm_invariant,
  ``Globus.eolNormalize_toCRLF,
  ``Globus.naive_sortName_not_invariant,
  ``Globus.renaming_not_invariant,
  ``Globus.closedWorldOk_sound,
  ``Globus.stratificationOk_sound,
  ``Globus.paramRefsOk_sound,
  ``Globus.allGuards_conj,
  ``Globus.allGuards_order_invariant,
  ``Globus.checkAllAcyclic_sound,
  ``Globus.validateV01_no_gln005_acyclic,
  ``Globus.tarski_frame_not_unique,
  ``Globus.parseAndCanonicalId_crlf_eq_lf,
  ``Globus.self_loop_rejected_decidable,
  ``Globus.two_cycle_rejected_decidable
]

end GlobusAuditTool

def main (args : List String) : IO Unit := do
  Lean.initSearchPath (← Lean.findSysroot) [(← IO.appDir).parent.get! / "lib" / "lean"]
  if args.contains "--self-test" then
    let env ← Lean.importModules #[{ module := `Init }] {}
    let axSorry ← GlobusAuditTool.axiomsOf env ``sorryAx
    let ok1 := !Globus.axiomListAllowed axSorry
    let ok2 := !Globus.axiomListAllowed #[Lean.Name.mkStr2 "_native" "native_decide"]
    let ok3 := Globus.axiomListAllowed #[``propext, ``Classical.choice, ``Quot.sound]
    if ok1 && ok2 && ok3 then
      IO.println "audit self-test passed"
      IO.Process.exit 0
    else
      IO.eprintln s!"audit self-test failed: {ok1} {ok2} {ok3}"
      IO.Process.exit 1
  else
    let env ← Lean.importModules #[{ module := `Globus }] {}
    let names : Array Lean.Name :=
      env.constants.toList.foldl (fun acc (n, _) => if (`Globus).isPrefixOf n then acc.push n else acc) #[]
    let mut missing : Array Lean.Name := #[]
    for req in GlobusAuditTool.requiredTheorems do
      if !names.contains req then
        missing := missing.push req
    if !missing.isEmpty then
      IO.eprintln s!"missing required theorems in imported Globus environment: {missing}"
      IO.Process.exit 1
    if names.size ≤ 50 then
      IO.eprintln s!"too few Globus declarations audited ({names.size} <= 50); refusing vacuous pass"
      IO.Process.exit 1
    let mut badCount := 0
    for n in names do
      let axs ← GlobusAuditTool.axiomsOf env n
      if !Globus.axiomListAllowed axs then
        IO.eprintln s!"disallowed axioms for {n}: {axs}"
        badCount := badCount + 1
    if badCount == 0 then
      IO.println s!"audited {names.size} Globus declarations: all axiom-clean ({GlobusAuditTool.requiredTheorems.size} required theorems present)"
      IO.Process.exit 0
    else
      IO.eprintln s!"FAILED axiom audit on {badCount} declarations"
      IO.Process.exit 1
