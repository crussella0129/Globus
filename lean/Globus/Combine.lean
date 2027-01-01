import Globus.Types

/-!
# Combination laws and their algebra (SPEC §15.2–§15.3)

Commutativity of the three commutative laws, `sequence` non-commutativity,
and legality/rejection semantics (`GLN-015`). Pure `Init`/`Std` proofs.
-/

namespace Globus

universe u v

/-- Region predicate model for pure algebraic laws. -/
def Region (α : Type u) := α → Prop

def union {α : Type u} (a b : Region α) : Region α := fun x => a x ∨ b x

def Disjoint {α : Type u} (a b : Region α) : Prop := ∀ x, ¬ (a x ∧ b x)

theorem union_comm {α : Type u} (a b : Region α) : union a b = union b a :=
  funext fun _ => propext Or.comm

/-- Legality of `disjoint-union` is symmetric. -/
theorem disjoint_comm {α : Type u} (a b : Region α) : Disjoint a b ↔ Disjoint b a :=
  ⟨fun h x hx => h x ⟨hx.2, hx.1⟩, fun h x hx => h x ⟨hx.2, hx.1⟩⟩

theorem du_legal_comm {α : Type u} (a b : Region α) : Disjoint a b ↔ Disjoint b a :=
  disjoint_comm a b

/-- Region of `disjoint-union` commutes (§15.3 order-independence). -/
theorem du_region_comm {α : Type u} (a b : Region α) : union a b = union b a :=
  union_comm a b

/-! ### Executable boolean list membership for `duCombineList` -/

def memB [BEq α] (x : α) (l : List α) : Bool :=
  match l with
  | [] => false
  | y :: ys => x == y || memB x ys

theorem memB_eq_true [BEq α] [LawfulBEq α] (x : α) (l : List α) :
    memB x l = true ↔ x ∈ l := by
  induction l with
  | nil => simp [memB]
  | cons y ys ih =>
    simp [memB, ih, Bool.or_eq_true]

def duLegalB [BEq α] (a b : List α) : Bool :=
  a.all (fun x => !(memB x b))

theorem duLegalB_true_iff [BEq α] [LawfulBEq α] (a b : List α) :
    duLegalB a b = true ↔ ∀ x, x ∈ a → x ∉ b := by
  unfold duLegalB
  rw [List.all_eq_true]
  constructor
  · intro h x hx hmem
    have hx' := h x hx
    have hm : memB x b = true := (memB_eq_true x b).mpr hmem
    simp [hm] at hx'
  · intro h x hx
    have hnot : ¬ memB x b = true := by
      intro hm
      exact h x hx ((memB_eq_true x b).mp hm)
    cases hb : memB x b with
    | false => rfl
    | true => exact absurd hb hnot

/-- Executable `disjoint-union`: overlap rejected with `GLN-015`, else concatenated region. -/
def duCombineList [BEq α] [LawfulBEq α] (a b : List α) : Except RuleId (List α) :=
  if duLegalB a b then .ok (a ++ b) else .error .gln015

theorem duCombineList_ok_iff [BEq α] [LawfulBEq α] (a b : List α) :
    duCombineList a b = Except.ok (a ++ b) ↔ ∀ x, x ∈ a → x ∉ b := by
  unfold duCombineList
  by_cases h : duLegalB a b = true
  · have hmem := (duLegalB_true_iff a b).mp h
    simp only [h, ↓reduceIte]
    exact ⟨fun _ => hmem, fun _ => trivial⟩
  · have hiff : ¬ (∀ x, x ∈ a → x ∉ b) := by
      intro hall
      exact h ((duLegalB_true_iff a b).mpr hall)
    simp [h, hiff]

theorem duCombineList_error_of_overlap [BEq α] [LawfulBEq α] (a b : List α)
    (hover : ∃ x, x ∈ a ∧ x ∈ b) :
    duCombineList a b = .error .gln015 := by
  unfold duCombineList
  have hnot : duLegalB a b ≠ true := by
    intro h
    obtain ⟨x, hxa, hxb⟩ := hover
    exact (duLegalB_true_iff a b).mp h x hxa hxb
  simp [hnot]

/-! ### `additive-measure` (§15.2: shared `measure=` key, sum of values) -/

/-- `measure` operand value: `(quantityName, value)` for the `measure=` key binding. -/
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

/-- Exact success condition of `amCombine`: both present with same key `k`, value is sum of `va + vb = v`. -/
theorem am_ok_iff (a b : Option (String × Int)) (k : String) (v : Int) :
    amCombine a b = .ok (k, v) ↔
      ∃ va vb, a = some (k, va) ∧ b = some (k, vb) ∧ v = va + vb := by
  rcases a with _ | ⟨ka, va0⟩ <;> rcases b with _ | ⟨kb, vb0⟩ <;> simp only [amCombine] <;> grind

/-! ### `topological-join` (region union + link relation union; always legal) -/

theorem tj_region_comm {α : Type u} (a b : Region α) : union a b = union b a :=
  union_comm a b

theorem tj_links_comm {E : Type u} (a b : Region E) : union a b = union b a :=
  union_comm a b

/-- `topological-join`: combines regions and link relations by union; no measure-key requirement. -/
def tjCombine {α : Type u} {E : Type v} (aRegion bRegion : α → Prop) (aLinks bLinks : E → Prop) :
    Except RuleId ((α → Prop) × (E → Prop)) :=
  .ok ((fun x => aRegion x ∨ bRegion x), (fun x => aLinks x ∨ bLinks x))

def exceptIsOk {ε : Type u} {α : Type v} : Except ε α → Bool
  | .ok _ => true
  | .error _ => false

theorem tjCombine_ok : ∀ {α : Type u} {E : Type v} (ar br : α → Prop) (al bl : E → Prop),
    exceptIsOk (tjCombine ar br al bl) = true := by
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

/-! ### `sequence` (ordered concatenation; non-commutative) -/

def seqConcat (a b : List α) : List α := a ++ b

def seqCombine (a b : List α) : Except RuleId (List α) :=
  .ok (seqConcat a b)

theorem sequence_not_comm : ∃ a b : List Nat, seqConcat a b ≠ seqConcat b a :=
  ⟨[1], [2], by decide⟩

end Globus
