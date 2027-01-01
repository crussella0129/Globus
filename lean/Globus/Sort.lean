import Init.Data.List.Perm
import Init.Data.List.Sort
import Globus.Types

/-!
# Computable insertion sort with permutation/sortedness/uniqueness proofs

Pure computable functions (kernel-`decide`-friendly, no `noncomputable` `mergeSort`).
`sortBy_perm` and `sortBy_pairwise` justify sorting any key list; `sorted_unique`
shows sorted outputs are unique for any antisymmetric comparison relation —
including when duplicate elements occur.
-/

namespace Globus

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

end Globus
