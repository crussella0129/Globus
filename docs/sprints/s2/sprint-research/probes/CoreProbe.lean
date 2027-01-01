import Init.Data.List.Sort
import Init.Data.Int
import Init.Data.List.Perm
import Init.Data.ByteArray.Lex
import Init.Data.ByteArray.Lemmas
import Init.Data.String
import Std.Tactic

open Std

namespace CoreProbe

abbrev Name := String

inductive RuleId | gln001 | gln003 | gln004 | gln005 | gln008 | gln015 | gln016
  deriving DecidableEq, Repr

/-! ### 1. Combination laws (SPEC §15.2, §15.3) -/

def Region (α : Type u) := α → Prop
def union {α : Type u} (a b : Region α) : Region α := fun x => a x ∨ b x
def Disjoint {α : Type u} (a b : Region α) : Prop := ∀ x, ¬ (a x ∧ b x)

theorem union_comm {α : Type u} (a b : Region α) : union a b = union b a :=
  funext fun _ => propext Or.comm

theorem disjoint_comm {α : Type u} (a b : Region α) : Disjoint a b ↔ Disjoint b a :=
  ⟨fun h x hx => h x ⟨hx.2, hx.1⟩, fun h x hx => h x ⟨hx.2, hx.1⟩⟩

theorem du_region_comm {α : Type u} (a b : Region α) : union a b = union b a := union_comm a b

def amCombine (a b : Option (String × Int)) : Except RuleId (String × Int) :=
  match a, b with
  | some (ka, va), some (kb, vb) =>
    if ka = kb then .ok (ka, va + vb) else .error .gln015
  | _, _ => .error .gln015

theorem am_comm (a b : Option (String × Int)) : amCombine a b = amCombine b a := by
  cases a with
  | none => cases b <;> rfl
  | some a' =>
    cases b with
    | none => rfl
    | some b' =>
      obtain ⟨ka, va⟩ := a'
      obtain ⟨kb, vb⟩ := b'
      by_cases h : ka = kb
      · subst h; simp [amCombine, Int.add_comm]
      · have h' : ¬ kb = ka := Ne.symm h
        simp [amCombine, h, h']

def tjRegion {α : Type u} (a b : Region α) : Region α := union a b
def tjLinks (E : Type u) (a b : Region E) : Region E := union a b
theorem tj_region_comm {α : Type u} (a b : Region α) : tjRegion a b = tjRegion b a := union_comm a b
theorem tj_links_comm {E : Type u} (a b : Region E) : tjLinks E a b = tjLinks E b a := union_comm a b

def seqCombine (a b : List α) : List α := a ++ b
theorem sequence_not_comm : ∃ a b : List Nat, seqCombine a b ≠ seqCombine b a :=
  ⟨[1], [2], by decide⟩

/-! ### 2. Computable insertion sort: permutation, sortedness, uniqueness -/

def insertBy (le : α → α → Bool) (x : α) : List α → List α
  | [] => [x]
  | y :: ys => match le x y with
    | true => x :: y :: ys
    | false => y :: insertBy le x ys

def sortBy (le : α → α → Bool) : List α → List α
  | [] => []
  | x :: xs => insertBy le x (sortBy le xs)

theorem insertBy_perm (le : α → α → Bool) (x : α) (l : List α) :
    (insertBy le x l).Perm (x :: l) := by
  induction l with
  | nil => exact List.Perm.refl _
  | cons y ys ih =>
    cases hle : le x y with
    | true => simp [insertBy, hle]
    | false =>
      simp only [insertBy, hle]
      exact (List.Perm.cons y ih).trans (List.Perm.swap x y ys)

theorem sortBy_perm (le : α → α → Bool) (l : List α) : (sortBy le l).Perm l := by
  induction l with
  | nil => exact List.Perm.refl _
  | cons x xs ih => exact (insertBy_perm le x (sortBy le xs)).trans (List.Perm.cons x ih)

theorem insertBy_pairwise {le : α → α → Bool}
    (trans : ∀ a b c, le a b = true → le b c = true → le a c = true)
    (total : ∀ a b, le a b = true ∨ le b a = true)
    (x : α) {l : List α} (hl : l.Pairwise (fun a b => le a b = true)) :
    (insertBy le x l).Pairwise (fun a b => le a b = true) := by
  induction l with
  | nil => simp [insertBy]
  | cons y ys ih =>
    have hy : ∀ z ∈ ys, le y z = true := (List.pairwise_cons.mp hl).1
    have hys : ys.Pairwise (fun a b => le a b = true) := (List.pairwise_cons.mp hl).2
    specialize ih hys
    cases hle : le x y with
    | true =>
      simp only [insertBy, hle]
      apply List.pairwise_cons.mpr
      refine ⟨?_, hl⟩
      intro z hz
      rcases List.mem_cons.mp hz with hEq | hz'
      · subst z; exact hle
      · exact trans x y z hle (hy z hz')
    | false =>
      simp only [insertBy, hle]
      apply List.pairwise_cons.mpr
      refine ⟨?_, ih⟩
      intro z hz
      have hmem : z ∈ x :: ys := (insertBy_perm le x ys).mem_iff.mp hz
      rcases List.mem_cons.mp hmem with hEq | hmem'
      · subst z
        rcases total x y with h | h
        · simp [h] at hle
        · exact h
      · exact hy z hmem'

theorem sortBy_pairwise {le : α → α → Bool}
    (trans : ∀ a b c, le a b = true → le b c = true → le a c = true)
    (total : ∀ a b, le a b = true ∨ le b a = true)
    (l : List α) : (sortBy le l).Pairwise (fun a b => le a b = true) := by
  induction l with
  | nil => simp [sortBy]
  | cons x xs ih => exact insertBy_pairwise trans total x ih

theorem sorted_unique {le : α → α → Bool}
    (asym : ∀ a b, le a b = true → le b a = true → a = b)
    {l1 l2 : List α}
    (h1 : l1.Pairwise (fun a b => le a b = true))
    (h2 : l2.Pairwise (fun a b => le a b = true))
    (hp : l1.Perm l2) : l1 = l2 := by
  induction l1 generalizing l2 with
  | nil => exact hp.nil_eq
  | cons a l ih =>
    cases l2 with
    | nil => simp at hp
    | cons b l2' =>
      have ha_mem : a ∈ b :: l2' := hp.mem_iff.mp (List.mem_cons_self ..)
      have hb_mem : b ∈ a :: l := hp.symm.mem_iff.mp (List.mem_cons_self ..)
      have hab : a = b := by
        rcases List.mem_cons.mp ha_mem with hEq | ha_tail
        · exact hEq
        rcases List.mem_cons.mp hb_mem with hEq' | hb_tail
        · exact hEq'.symm
        exact asym a b ((List.pairwise_cons.mp h1).1 b hb_tail)
          ((List.pairwise_cons.mp h2).1 a ha_tail)
      subst b
      exact congrArg (List.cons a) (ih (List.pairwise_cons.mp h1).2
        (List.pairwise_cons.mp h2).2 ((List.perm_cons a).mp hp))

/-! ### 3. Declarations, canonical form, invariance and counterexamples (SPEC §18) -/

inductive GlnSort | globus | kind | aspect | parameter | void | rule | locus | host | crossref
  deriving DecidableEq, Repr

def GlnSort.rank : GlnSort → Nat
  | .globus => 0 | .kind => 1 | .aspect => 2 | .parameter => 3 | .void => 4
  | .rule => 5 | .locus => 6 | .host => 7 | .crossref => 8

inductive Law | disjointUnion | additiveMeasure | topologicalJoin | sequence
  deriving DecidableEq, Repr

def Law.keyword : Law → String
  | .disjointUnion => "disjoint-union"
  | .additiveMeasure => "additive-measure"
  | .topologicalJoin => "topological-join"
  | .sequence => "sequence"

inductive Decl
  | identity (name : Name) (version : Option String)
  | kind (name : Name) (combine : Law)
  | aspect (name : Name)
  | param (name : Name)
  | void (name : Name)
  | nestRule (name pk ck : Name)
  | edgeKind (name : Name)
  | edge (kind fromL toL : Name)
  | locus (name kind : Name) (aspect parent : Option Name)
  | host (path : Name) (pin : Option String)
  | crossref (target via : Name)
  deriving DecidableEq, Repr

def Decl.sort : Decl → GlnSort
  | .identity .. => .globus
  | .kind .. => .kind
  | .aspect .. => .aspect
  | .param .. => .parameter
  | .void .. => .void
  | .nestRule .. | .edgeKind .. | .edge .. => .rule
  | .locus .. => .locus
  | .host .. => .host
  | .crossref .. => .crossref

def Decl.nameKey : Decl → Name
  | .identity n _ | .kind n _ | .aspect n | .param n | .void n
  | .nestRule n _ _ | .edgeKind n | .locus n _ _ _ => n
  | .edge k _ _ => k
  | .host _ _ => ""
  | .crossref t _ => t

def optField (k : String) : Option String → String
  | none => ""
  | some v => " " ++ k ++ "=" ++ v

def Decl.canonLine : Decl → String
  | .identity n v => "globus " ++ n ++ optField "version" v
  | .kind n c => "kind " ++ n ++ " combine=" ++ c.keyword
  | .aspect n => "aspect " ++ n
  | .param n => "param " ++ n
  | .void n => "void " ++ n
  | .nestRule n pk ck => "nest rule " ++ n ++ " parent=" ++ pk ++ " child=" ++ ck
  | .edgeKind n => "edgekind " ++ n
  | .edge k f t => "edge " ++ k ++ " from=" ++ f ++ " to=" ++ t
  | .locus n k a p =>
    "locus " ++ n ++ " kind=" ++ k ++ optField "aspect" a ++ optField "parent" p
  | .host p pin => "host path=" ++ p ++ optField "id" pin
  | .crossref t v => "crossref " ++ t ++ " via=" ++ v

def keyLe (a b : Nat × ByteArray) : Bool :=
  decide (a.1 < b.1 ∨ (a.1 = b.1 ∧ a.2 ≤ b.2))

theorem keyLe_trans : ∀ a b c : Nat × ByteArray, keyLe a b = true → keyLe b c = true → keyLe a c = true := by
  rintro ⟨ra, sa⟩ ⟨rb, sb⟩ ⟨rc, sc⟩ h1 h2
  simp only [keyLe, decide_eq_true_eq] at h1 h2 ⊢
  rcases h1 with h1 | ⟨h1e, h1s⟩ <;> rcases h2 with h2 | ⟨h2e, h2s⟩
  · exact Or.inl (Nat.lt_trans h1 h2)
  · subst h2e; exact Or.inl h1
  · subst h1e; exact Or.inl h2
  · exact Or.inr ⟨by omega, le_trans h1s h2s⟩

theorem keyLe_total (a b : Nat × ByteArray) : keyLe a b = true ∨ keyLe b a = true := by
  simp only [keyLe, decide_eq_true_eq]
  by_cases h : a.1 < b.1
  · exact Or.inl (Or.inl h)
  by_cases h' : b.1 < a.1
  · exact Or.inr (Or.inl h')
  have heq : a.1 = b.1 := by omega
  rcases le_total (a := a.2) (b := b.2) with hle | hle
  · exact Or.inl (Or.inr ⟨heq, hle⟩)
  · exact Or.inr (Or.inr ⟨heq.symm, hle⟩)

theorem keyLe_asym : ∀ a b : Nat × ByteArray, keyLe a b = true → keyLe b a = true → a = b := by
  rintro ⟨ra, sa⟩ ⟨rb, sb⟩ h1 h2
  simp only [keyLe, decide_eq_true_eq] at h1 h2
  rcases h1 with h1 | ⟨h1, h1s⟩ <;> rcases h2 with h2 | ⟨h2, h2s⟩
  · omega
  · omega
  · omega
  · exact Prod.ext h1 (le_antisymm h1s h2s)

def canonKeys (ds : List Decl) : List (Nat × ByteArray) :=
  sortBy keyLe (ds.map (fun d => (d.sort.rank, d.canonLine.toUTF8)))

def canonicalLines (ds : List Decl) : List ByteArray :=
  (canonKeys ds).map Prod.snd

theorem canonicalKeys_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    canonKeys ds = canonKeys ds' := by
  unfold canonKeys
  apply sorted_unique keyLe_asym
  · exact sortBy_pairwise keyLe_trans keyLe_total _
  · exact sortBy_pairwise keyLe_trans keyLe_total _
  · exact (sortBy_perm keyLe _).trans ((hp.map _).trans (sortBy_perm keyLe _).symm)

theorem canonical_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    canonicalLines ds = canonicalLines ds' :=
  congrArg (List.map Prod.snd) (canonicalKeys_perm_invariant hp)

structure PresentedDecl where
  decl : Decl
  sourceLine : Nat
  leadingSpace : String
  trailingComment : String

def canonicalPresented (ps : List PresentedDecl) : List ByteArray :=
  canonicalLines (ps.map PresentedDecl.decl)

theorem canonical_presentation_irrelevant {ps qs : List PresentedDecl}
    (hp : (ps.map PresentedDecl.decl).Perm (qs.map PresentedDecl.decl)) :
    canonicalPresented ps = canonicalPresented qs :=
  canonical_perm_invariant hp

def joinBytes (lines : List ByteArray) : ByteArray :=
  lines.foldr (fun b acc => b ++ ByteArray.mk #[10] ++ acc) ByteArray.empty

def contentIdentityWith (hashFn : ByteArray → String) (ds : List Decl) : String :=
  hashFn (joinBytes (canonicalLines ds))

theorem contentIdentity_perm_invariant (hashFn : ByteArray → String) {ds ds' : List Decl}
    (hp : ds.Perm ds') :
    contentIdentityWith hashFn ds = contentIdentityWith hashFn ds' := by
  unfold contentIdentityWith
  rw [canonical_perm_invariant hp]

/-! Counterexamples (kernel `decide`) -/

def naiveItem (d : Decl) : Nat × ByteArray × ByteArray :=
  (d.sort.rank, d.nameKey.toUTF8, d.canonLine.toUTF8)

def naiveItemLe (a b : Nat × ByteArray × ByteArray) : Bool :=
  decide (a.1 < b.1 ∨ (a.1 = b.1 ∧ a.2.1 ≤ b.2.1))

def naiveCanon (ds : List Decl) : List ByteArray :=
  (sortBy naiveItemLe (ds.map naiveItem)).map (fun k => k.2.2)

theorem naive_sortName_not_invariant :
    ∃ ds ds' : List Decl, ds.Perm ds' ∧ naiveCanon ds ≠ naiveCanon ds' :=
  ⟨[.host "a.loc" none, .host "b.loc" none], [.host "b.loc" none, .host "a.loc" none],
    by decide, by decide⟩

theorem renaming_not_invariant :
    canonicalLines [.kind "alpha" .disjointUnion] ≠ canonicalLines [.kind "beta" .disjointUnion] := by
  decide

/-! ### Line-ending normalization (SPEC §18.1 `\n`, INT-0005 cross-OS invariance) -/

def toCRLF (xs : List UInt8) : List UInt8 :=
  match xs with
  | [] => []
  | b :: rest => if b = 10 then 13 :: 10 :: toCRLF rest else b :: toCRLF rest

def eolNormalize : List UInt8 → List UInt8
  | [] => []
  | b :: [] => [b]
  | b :: c :: cs => if b = 13 ∧ c = 10 then 10 :: eolNormalize cs else b :: eolNormalize (c :: cs)

theorem eolNormalize_crlf_head (L : List UInt8) :
    eolNormalize (13 :: 10 :: L) = 10 :: eolNormalize L := by
  simp [eolNormalize]

theorem eolNormalize_cons_of_ne_13 {b : UInt8} (hb : b ≠ 13) (L : List UInt8) :
    eolNormalize (b :: L) = b :: eolNormalize L := by
  cases L with
  | nil => simp [eolNormalize]
  | cons c cs => simp [eolNormalize, hb]

theorem eolNormalize_toCRLF {xs : List UInt8} (h : ∀ x ∈ xs, x ≠ 13) :
    eolNormalize (toCRLF xs) = xs := by
  induction xs with
  | nil => rfl
  | cons b xs ih =>
    have hb : b ≠ 13 := h b (List.mem_cons_self ..)
    have htail : ∀ x ∈ xs, x ≠ 13 := fun x hx => h x (List.mem_cons_of_mem _ hx)
    specialize ih htail
    by_cases h10 : b = 10
    · subst h10
      simp only [toCRLF, ↓reduceIte]
      rw [eolNormalize_crlf_head, ih]
    · simp only [toCRLF, h10, ↓reduceIte]
      rw [eolNormalize_cons_of_ne_13 hb, ih]

/-! ### 4. Containment acyclicity (GLN-005) soundness -/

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

/-! ### 5. Closed world, stratification, parameter refs, evolution guards -/

def closedWorldOk (declaredUniv refs : List Name) : Bool :=
  refs.all (fun r => decide (r ∈ declaredUniv))

theorem closedWorldOk_sound {declaredUniv refs : List Name} (h : closedWorldOk declaredUniv refs = true) :
    ∀ r ∈ refs, r ∈ declaredUniv := by
  unfold closedWorldOk at h
  rw [List.all_eq_true] at h
  intro r hr
  exact decide_eq_true_eq.mp (h r hr)

inductive ValRef | literal (v : Name) | paramRef (name : Name)
  deriving DecidableEq, Repr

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

def GuardEnv := Name → Int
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

end CoreProbe
