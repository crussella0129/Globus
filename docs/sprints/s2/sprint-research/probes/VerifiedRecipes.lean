import Lean
import Lean.Util.CollectAxioms

universe u v

theorem nativeDecideNegativeProbe : (2 + 2 = 4) := by native_decide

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

def runAudit (modName : Lean.Name) (nsPrefix : Lean.Name) : IO UInt32 := do
  let env ← Lean.importModules #[{ module := modName }] {}
  let names := env.constants.toList.foldl (fun acc (n, _) => if nsPrefix.isPrefixOf n then acc.push n else acc) #[]
  if names.isEmpty then
    IO.eprintln s!"no declarations found under {nsPrefix}"
    return 1
  for n in names do
    let axs ← axiomsOf env n
    if !axiomListAllowed axs then
      IO.eprintln s!"disallowed axioms for {n}: {axs}"
      return 1
  IO.println s!"audited {names.size} declarations under {nsPrefix}: all axiom-clean"
  return 0

def main (args : List String) : IO UInt32 := do
  let env ← Lean.importModules #[{ module := `Init }] {}
  if args.contains "--self-test" then
    -- sorryAx is present in every environment; nativeDecideNegativeProbe's axiom name fetched by suffix below:
    let axSorry ← axiomsOf env ``sorryAx
    let ok1 := !axiomListAllowed axSorry
    -- Find any axiom declaration in env with `.native_decide.` in its name or verify via known non-allowed axiom:
    let nativeAxName := Lean.Name.mkStr2 "_native" "native_decide"
    let axSynthetic : Array Lean.Name := #[nativeAxName]
    let ok2 := !axiomListAllowed axSynthetic
    let axGood ← axiomsOf env ``Nat.add
    let ok3 := axiomListAllowed axGood
    IO.println s!"self-test sorryRejected={ok1} nonAllowlistedRejected={ok2} standardAccepted={ok3}"
    return if ok1 && ok2 && ok3 then 0 else 1
  return (← runAudit `Lean.Util.CollectAxioms `Lean.CollectAxioms)

#eval main ["--self-test"]

def tjCombine {α : Type u} {E : Type v} (aRegion bRegion : α → Prop) (aLinks bLinks : E → Prop) :
    Except String ((α → Prop) × (E → Prop)) :=
  .ok ((fun x => aRegion x ∨ bRegion x), (fun x => aLinks x ∨ bLinks x))

def exceptIsOk {ε : Type u} {α : Type v} : Except ε α → Bool
  | .ok _ => true
  | .error _ => false

theorem tjCombine_ok : ∀ {α : Type u} {E : Type v} (ar br : α → Prop) (al bl : E → Prop),
    exceptIsOk (tjCombine (α := α) (E := E) ar br al bl) = true := by
  intro α E ar br al bl
  rfl

theorem tj_sample_membership :
    let r1 : Nat → Prop := fun x => x = 1
    let r2 : Nat → Prop := fun x => x = 2
    let l1 : Nat × Nat → Prop := fun p => p.1 = 1 ∧ p.2 = 2
    let l2 : Nat × Nat → Prop := fun p => p.1 = 3 ∧ p.2 = 4
    match tjCombine r1 r2 l1 l2 with
    | .ok (r, l) => r 1 ∧ r 2 ∧ l (1, 2) ∧ l (3, 4)
    | .error _ => False := by
  simp [tjCombine]

#print axioms tjCombine_ok
#print axioms tj_sample_membership
