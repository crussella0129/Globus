import Globus.Types
import Globus.Combine
import Lean

/-!
# Executable validation checkers and soundness proofs

- Closed-world, stratification, evolution-parameter reference, and conjunctive
  guard soundness theorems (SPEC §6, §14.4, §16).
- Bounded parent-chain acyclicity check (`checkNodeAcyclic`, `checkAllAcyclic`)
  with full `¬ Relation.TransGen` soundness on closed declared sets (GLN-005).
- Pure executable v0.1 rule checker `validateV01` mirroring `src/validate/*` and
  `validateV01_no_gln005_acyclic` tying its GLN-005 outcome to `¬ TransGen`.
- Tarski frame non-uniqueness witness (SPEC §13.3 bullet 1).
- Shared axiom-allowlist predicate used by `globus-lean-audit` and self-tests.
-/

namespace Globus

/-! ### 1. Closed world, stratification, parameter refs, evolution guards -/

def closedWorldOk (declaredUniv refs : List Name) : Bool :=
  refs.all (fun r => decide (r ∈ declaredUniv))

theorem closedWorldOk_sound {declaredUniv refs : List Name}
    (h : closedWorldOk declaredUniv refs = true) :
    ∀ r ∈ refs, r ∈ declaredUniv := by
  unfold closedWorldOk at h
  rw [List.all_eq_true] at h
  intro r hr
  exact decide_eq_true_eq.mp (h r hr)

def stratificationOk (declaredKinds : List Name) (loci : List (Name × Option Name)) : Bool :=
  loci.all (fun (_, k) => match k with
    | some kn => decide (kn ∈ declaredKinds)
    | none => false)

theorem stratificationOk_sound {declaredKinds : List Name} {loci : List (Name × Option Name)}
    (h : stratificationOk declaredKinds loci = true) :
    ∀ l ∈ loci, ∃ k ∈ declaredKinds, l.2 = some k := by
  unfold stratificationOk at h
  rw [List.all_eq_true] at h
  rintro ⟨name, k⟩ hl
  have hk := h (name, k) hl
  cases k with
  | none => simp at hk
  | some kn =>
    simp only [decide_eq_true_eq] at hk
    exact ⟨kn, hk, rfl⟩

inductive ValRef
  | literal (v : Name)
  | paramRef (name : Name)
  deriving DecidableEq, Repr

/-- Parameter reference check (SPEC §16.2): `@` refs resolve to declared params or conventional `proper-time`. -/
def valRefOk (params : List Name) : ValRef → Bool
  | .literal _ => true
  | .paramRef n => decide (n ∈ params ∨ n = "proper-time")

def paramRefsOk (params : List Name) (refs : List ValRef) : Bool :=
  refs.all (valRefOk params)

theorem paramRefsOk_sound {params : List Name} {refs : List ValRef}
    (h : paramRefsOk params refs = true) :
    ∀ r ∈ refs, match r with
      | .literal _ => True
      | .paramRef n => n ∈ params ∨ n = "proper-time" := by
  unfold paramRefsOk at h
  rw [List.all_eq_true] at h
  intro r hr
  have hr' := h r hr
  cases r with
  | literal _ => trivial
  | paramRef n =>
    unfold valRefOk at hr'
    exact decide_eq_true_eq.mp hr'

def GuardEnv := Name → Int

/-- Conjunctive guard semantics (SPEC §16.3). -/
def allGuards (gs : List (GuardEnv → Bool)) (env : GuardEnv) : Bool :=
  gs.all (fun g => g env)

theorem allGuards_conj {gs : List (GuardEnv → Bool)} {env : GuardEnv} :
    allGuards gs env = true ↔ ∀ g ∈ gs, g env = true := by
  unfold allGuards
  exact List.all_eq_true

theorem allGuards_order_invariant {gs gs' : List (GuardEnv → Bool)} (hp : gs.Perm gs')
    (env : GuardEnv) : allGuards gs env = allGuards gs' env := by
  unfold allGuards
  exact hp.all_eq

/-! ### 2. Containment acyclicity soundness (GLN-005; verified `CoreProbe` proof chain) -/

abbrev ParentFn := Name → Option Name

def parentRel (p : ParentFn) : Name → Name → Prop := fun x y => p x = some y

inductive Steps (p : ParentFn) : Nat → Name → Name → Prop
  | zero (x : Name) : Steps p 0 x x
  | succ {x y z : Name} {n : Nat} (hxy : p x = some y) (hrest : Steps p n y z) :
      Steps p (n + 1) x z

theorem steps_append {p : ParentFn} {m n : Nat} {x y z : Name}
    (h1 : Steps p m x y) (h2 : Steps p n y z) : Steps p (m + n) x z := by
  induction h1 with
  | zero => simpa using h2
  | succ hxy hrest ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using Steps.succ hxy (ih h2)

theorem steps_snoc {p : ParentFn} {n : Nat} {x y z : Name}
    (h : Steps p n x y) (hyz : p y = some z) : Steps p (n + 1) x z := by
  revert hyz
  induction h with
  | zero x => intro hyz; exact Steps.succ hyz (Steps.zero z)
  | succ hxy hrest ih => intro hyz; exact Steps.succ hxy (ih hyz)

theorem transGen_to_steps {p : ParentFn} {x y : Name}
    (htg : Relation.TransGen (parentRel p) x y) : ∃ k, Steps p (k + 1) x y := by
  induction htg with
  | single hxy => exact ⟨0, Steps.succ hxy (Steps.zero _)⟩
  | tail hab hbc ih =>
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, steps_snoc hk hbc⟩

theorem steps_prefix {p : ParentFn} (n : Nat) {k : Nat} {x z : Name}
    (h : Steps p k x z) (hk : n ≤ k) : ∃ w, Steps p n x w := by
  induction n generalizing k x z with
  | zero => exact ⟨x, Steps.zero x⟩
  | succ n ih =>
    cases h with
    | zero => omega
    | succ hxy hrest =>
      obtain ⟨w, hw⟩ := ih hrest (by omega)
      exact ⟨w, Steps.succ hxy hw⟩

def ancestors (p : ParentFn) : Nat → Name → List Name
  | 0, _ => []
  | n + 1, x => match p x with
    | none => []
    | some y => y :: ancestors p n y

theorem steps_ancestors_length {p : ParentFn} {n : Nat} {x z : Name}
    (h : Steps p n x z) : (ancestors p n x).length = n := by
  induction h with
  | zero => rfl
  | succ hxy hrest ih => simp [ancestors, hxy, ih]

theorem ancestors_closed {p : ParentFn} {S : List Name}
    (hclosed : ∀ a b, p a = some b → a ∈ S → b ∈ S) {x : Name} (hx : x ∈ S)
    (n : Nat) : ∀ z ∈ ancestors p n x, z ∈ S := by
  induction n generalizing x with
  | zero => intro z hz; simp [ancestors] at hz
  | succ n ih =>
    intro z hz
    cases hpx : p x with
    | none => simp [ancestors, hpx] at hz
    | some y =>
      simp only [ancestors, hpx] at hz
      rcases List.mem_cons.mp hz with hzy | htail
      · subst z; exact hclosed x y hpx hx
      · exact ih (hclosed x y hpx hx) z htail

/-- Bounded acyclicity check at one node over universe `S` (`S.length + 1` ancestor walk). -/
def checkNodeAcyclic (p : ParentFn) (S : List Name) (x : Name) : Bool :=
  decide ((ancestors p (S.length + 1) x).Nodup)

theorem checkNodeAcyclic_sound {p : ParentFn} {S : List Name} {x : Name}
    (hx : x ∈ S)
    (hclosed : ∀ a b, p a = some b → a ∈ S → b ∈ S)
    (hcheck : checkNodeAcyclic p S x = true) :
    ¬ Relation.TransGen (parentRel p) x x := by
  intro htg
  obtain ⟨k, hk⟩ := transGen_to_steps htg
  have hmul : ∀ m, Steps p (m * (k + 1)) x x := by
    intro m
    induction m with
    | zero => simpa using Steps.zero x
    | succ m ih =>
      have h := steps_append ih hk
      simpa [Nat.succ_mul] using h
  have hM := hmul (S.length + 1)
  have hle : S.length + 1 ≤ (S.length + 1) * (k + 1) := by
    have heq : (S.length + 1) * (k + 1) = (S.length + 1) * k + (S.length + 1) := by
      rw [Nat.mul_add, Nat.mul_one]
    omega
  obtain ⟨w, hw⟩ := steps_prefix (S.length + 1) hM hle
  have hlen := steps_ancestors_length hw
  have hNodup : (ancestors p (S.length + 1) x).Nodup := by
    unfold checkNodeAcyclic at hcheck
    exact decide_eq_true_eq.mp hcheck
  have hsub : ancestors p (S.length + 1) x ⊆ S :=
    fun z hz => ancestors_closed hclosed hx (S.length + 1) z hz
  have hcard := hNodup.length_le_of_subset hsub
  rw [hlen] at hcard
  omega

def checkAllAcyclic (p : ParentFn) (S : List Name) : Bool :=
  S.all (fun x => checkNodeAcyclic p S x)

theorem checkAllAcyclic_sound {p : ParentFn} {S : List Name}
    (hclosed : ∀ a b, p a = some b → a ∈ S → b ∈ S)
    (hcheck : checkAllAcyclic p S = true) :
    ∀ x ∈ S, ¬ Relation.TransGen (parentRel p) x x := by
  unfold checkAllAcyclic at hcheck
  rw [List.all_eq_true] at hcheck
  intro x hx
  exact checkNodeAcyclic_sound hx hclosed (hcheck x hx)

/-- Locus-name universe `S` = names of all `locus` declarations in `decls`. -/
def locusNamesOf : List Decl → List Name
  | [] => []
  | d :: ds =>
    match d with
    | .locus n _ _ _ _ _ _ => n :: locusNamesOf ds
    | _ => locusNamesOf ds

/-- Executable parent lookup from locus declarations over fixed universe `S`.
    Self-parent links (`p = n`) are excluded from graph links (reported directly by `selfParentB`, matching Rust `collect_links`). -/
def parentFnOf (S : List Name) (decls : List Decl) (x : Name) : Option Name :=
  match decls with
  | [] => none
  | d :: ds =>
    match d with
    | .locus n _ _ (some p) _ _ _ =>
      if n != p && memB p S then
        if x == n then some p else parentFnOf S ds x
      else
        parentFnOf S ds x
    | _ => parentFnOf S ds x

theorem parentFnOf_mem {S : List Name} {decls : List Decl} {x y : Name}
    (hy : parentFnOf S decls x = some y) : y ∈ S := by
  induction decls generalizing x with
  | nil => simp [parentFnOf] at hy
  | cons d ds ih =>
    cases d with
    | locus n _ _ parOpt _ _ _ =>
      cases parOpt with
      | none => simp only [parentFnOf] at hy; exact ih hy
      | some p =>
        simp only [parentFnOf] at hy
        split at hy
        · next hcond =>
          split at hy
          · next _ =>
            have hEq : p = y := Option.some.inj hy
            subst hEq
            have hmemB : memB p S = true := by
              simp only [Bool.and_eq_true, bne_iff_ne] at hcond
              exact hcond.2
            exact (memB_eq_true p S).mp hmemB
          · exact ih hy
        · exact ih hy
    | _ => simp only [parentFnOf] at hy; exact ih hy

/-! ### 3. Pure v0.1 validator mirroring `src/validate/*` -/

structure LocusInfoLite where
  name : Name
  kind : Option Name
  parent : Option Name

structure SymTableLite where
  entries : List (Name × Entity)
  kinds : List Name
  aspects : List Name
  voids : List Name
  edgeKinds : List Name
  loci : List LocusInfoLite
  nestPairs : List (Name × Name)
  diagIds : List RuleId

def emptySymTable : SymTableLite :=
  ⟨[], [], [], [], [], [], [], []⟩

def lookupEntity (entries : List (Name × Entity)) (k : Name) : Option Entity :=
  match entries with
  | [] => none
  | (n, e) :: rest => if n == k then some e else lookupEntity rest k

def lookupLocus (loci : List LocusInfoLite) (k : Name) : Option LocusInfoLite :=
  match loci with
  | [] => none
  | l :: rest => if l.name == k then some l else lookupLocus rest k

/-- First-wins symbol collection (`symbols.rs`): duplicates emit GLN-011 except identity-vs-identity duplicates (handled by GLN-002). -/
def collectStep (acc : SymTableLite) (d : Decl) : SymTableLite :=
  match d.namespaceEntity, d.ownedName with
  | some ent, some n =>
    match lookupEntity acc.entries n with
    | some prev =>
      if ent == Entity.identity && prev == Entity.identity then acc
      else { acc with diagIds := acc.diagIds ++ [.gln011] }
    | none =>
      let entry := (n, ent)
      match d with
      | .identity .. =>
        { acc with entries := acc.entries ++ [entry] }
      | .kind .. =>
        { acc with entries := acc.entries ++ [entry], kinds := acc.kinds ++ [n] }
      | .aspect .. =>
        { acc with entries := acc.entries ++ [entry], aspects := acc.aspects ++ [n] }
      | .void .. =>
        { acc with entries := acc.entries ++ [entry], voids := acc.voids ++ [n] }
      | .edgeKind .. =>
        { acc with entries := acc.entries ++ [entry], edgeKinds := acc.edgeKinds ++ [n] }
      | .locus _ k _ parOpt _ _ _ =>
        { acc with
          entries := acc.entries ++ [entry]
          loci := acc.loci ++ [LocusInfoLite.mk n k parOpt] }
      | .nestRule _ pk ck =>
        { acc with entries := acc.entries ++ [entry], nestPairs := acc.nestPairs ++ [(pk, ck)] }
      | _ => acc
  | _, _ => acc

def identityCount (decls : List Decl) : Nat :=
  decls.foldl (fun n d => match d with | .identity .. => n + 1 | _ => n) 0

def identityDiags (decls : List Decl) : List RuleId :=
  let c := identityCount decls
  if c == 0 then [.gln002] else List.replicate (c - 1) .gln002

/-- Per-declaration phase-1 checks (`src/validate/mod.rs` lines 26–133). -/
def locusRefDiags (t : SymTableLite) (kind aspect parent boundary : Option String) : List RuleId :=
  let kD := match kind with
    | none => [.gln003]
    | some k => if t.kinds.contains k then [] else [.gln003]
  let aD := match aspect with
    | some a => if t.aspects.contains a then [] else [.gln008]
    | none => []
  let pD := match parent with
    | some p => if lookupEntity t.entries p == some Entity.locus then [] else [.gln001]
    | none => []
  let bD := match boundary with
    | some b => if t.voids.contains b then [] else [.gln001]
    | none => []
  kD ++ aD ++ pD ++ bD

def phase1Diags (t : SymTableLite) (decls : List Decl) : List RuleId :=
  decls.foldl (fun acc d =>
    let ds := match d with
      | .locus _ k a p b _ _ => locusRefDiags t k a p b
      | .nestRule _ pk ck =>
        (if t.kinds.contains pk then [] else [.gln001]) ++
        (if t.kinds.contains ck then [] else [.gln001])
      | .crossref _ _ => [.gln010]
      | _ => []
    acc ++ ds) []

/-- GLN-004 nesting legality (mirrors `nesting.rs` `check_legality`, skipping undeclared kinds and self links). -/
def legalityDiags (t : SymTableLite) (decls : List Decl) : List RuleId :=
  decls.foldl (fun acc d =>
    match d with
    | .locus n ckOpt _ (some p) _ _ _ =>
      if !(lookupEntity t.entries p == some Entity.locus) || (n == p) then acc
      else
        match ckOpt with
        | none => acc
        | some ck =>
          if !t.kinds.contains ck then acc
          else
            match lookupLocus t.loci p with
            | none => acc
            | some pinfo =>
              match pinfo.kind with
              | none => acc
              | some pk =>
                if !t.kinds.contains pk then acc
                else if t.nestPairs.any (fun (rpk, rck) => rpk == pk && rck == ck) then acc
                else acc ++ [.gln004]
    | _ => acc) []

def selfParentB (decls : List Decl) : Bool :=
  decls.any (fun d => match d with
    | .locus n _ _ (some p) _ _ _ => n == p
    | _ => false)

def gln005Triggered (decls : List Decl) : Bool :=
  selfParentB decls || !(checkAllAcyclic (parentFnOf (locusNamesOf decls) decls) (locusNamesOf decls))

def gln005Diags (decls : List Decl) : List RuleId :=
  if gln005Triggered decls then [.gln005] else []

def edgeDiags (t : SymTableLite) (decls : List Decl) : List RuleId :=
  decls.foldl (fun acc d =>
    match d with
    | .edge k f toL =>
      let kD := if t.edgeKinds.contains k then [] else [.gln007]
      let fD := if lookupEntity t.entries f == some Entity.locus then [] else [.gln006]
      let tD := if lookupEntity t.entries toL == some Entity.locus then [] else [.gln006]
      acc ++ (kD ++ fD ++ tD)
    | _ => acc) []

/-- Pure v0.1 validator returning emitted rule IDs (`gln005Diags` segment positioned so membership proof is clean). -/
def validateV01 (decls : List Decl) : List RuleId :=
  let t := decls.foldl collectStep emptySymTable
  let pre := t.diagIds ++ identityDiags decls ++ phase1Diags t decls ++ legalityDiags t decls
  pre ++ (gln005Diags decls ++ edgeDiags t decls)

theorem gln005_mem_validateV01 {decls : List Decl} (htr : gln005Triggered decls = true) :
    RuleId.gln005 ∈ validateV01 decls := by
  unfold validateV01
  simp only [gln005Diags, htr, ↓reduceIte]
  simp [List.mem_append]

/-- **GLN-005 soundness tied to the executable validator:** if `validateV01` emits no `GLN-005`
    diagnostic, then no locus in the locus-name universe `S` has any `TransGen` cycle under the executable parent map. -/
theorem validateV01_no_gln005_acyclic {decls : List Decl}
    (h : RuleId.gln005 ∉ validateV01 decls) :
    ∀ x ∈ locusNamesOf decls,
      ¬ Relation.TransGen (parentRel (parentFnOf (locusNamesOf decls) decls)) x x := by
  have htr : gln005Triggered decls ≠ true := fun htr => h (gln005_mem_validateV01 htr)
  have hcall : checkAllAcyclic (parentFnOf (locusNamesOf decls) decls) (locusNamesOf decls) = true := by
    unfold gln005Triggered at htr
    grind
  apply checkAllAcyclic_sound ?_ hcall
  intro a b hab _
  exact parentFnOf_mem hab

/-- Self-parent witness rejected (kernel `decide`, compiled inside `Globus` namespace). -/
def selfLoopDecls : List Decl :=
  [.identity "g" none, .kind "room" .disjointUnion,
   .locus "a" (some "room") none (some "a") none none []]

theorem self_loop_rejected_decidable : RuleId.gln005 ∈ validateV01 selfLoopDecls :=
  gln005_mem_validateV01 (by decide)

/-- 2-cycle witness rejected (kernel `decide`). -/
def twoCycleDecls : List Decl :=
  [.identity "g" none, .kind "room" .disjointUnion, .nestRule "r1" "room" "room",
   .locus "a" (some "room") none (some "b") none none [],
   .locus "b" (some "room") none (some "a") none none []]

theorem two_cycle_rejected_decidable : RuleId.gln005 ∈ validateV01 twoCycleDecls :=
  gln005_mem_validateV01 (by decide)

/-! ### 4. Tarski frame non-uniqueness model (SPEC §13.3 bullet 1) -/

structure FrameModel where
  rangeBound : Nat
  tag : Nat
  deriving DecidableEq, Repr

def satisfies (f : FrameModel) (ls : List Nat) : Prop := ∀ x ∈ ls, x < f.rangeBound

def satisfiesB (f : FrameModel) (ls : List Nat) : Bool := ls.all (fun x => decide (x < f.rangeBound))

def tarskiF1 : FrameModel := { rangeBound := 10, tag := 0 }
def tarskiF2 : FrameModel := { rangeBound := 20, tag := 0 }
def tarskiLoci : List Nat := [1]

/-- The same set of loci satisfies two different frames (`f1 ≠ f2`): the frame is not uniquely derivable from loci. -/
theorem tarski_frame_not_unique :
    tarskiF1 ≠ tarskiF2 ∧ satisfies tarskiF1 tarskiLoci ∧ satisfies tarskiF2 tarskiLoci := by
  refine ⟨by decide, ?_, ?_⟩ <;> intro x hx <;> simp [tarskiLoci] at hx <;> subst x <;> decide

/-! ### 5. Shared axiom-allowlist predicate for `globus-lean-audit` and runtime tests -/

def allowedAxioms : Array Lean.Name := #[``propext, ``Classical.choice, ``Quot.sound]

def axiomListAllowed (axs : Array Lean.Name) : Bool :=
  axs.all (fun a => allowedAxioms.contains a)

end Globus
