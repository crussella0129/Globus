import Globus.Types
import Globus.Combine
import Globus.Sort
import Globus.Sha256
import Init.Data.ByteArray.Lex
import Init.Data.ByteArray.Lemmas
import Init.Data.List.Perm

/-!
# Canonical form and content identity (SPEC §18.1–§18.2 as corrected in T-202)

Canonical form is a normalization of the parsed declaration tree `List Decl`:
- `sortLabel` per §18.1 (host by `path=`, edge by edge kind, crossref by target globus).
- Total sort key `(rank, sortLabel UTF-8 bytes, canonLine UTF-8 bytes)` with byte
  tie-break, sorted by computable `sortBy keyLe`.
- Fixed canonical field order, explicit `combine=` default materialization,
  canonicalized `dynamics` arg/action ordering.
- `.loc` canonical form is fixed `frame <globus>` line + canonical locus line.
- Content identity is `sha256:` + lowercase hex SHA-256 of canonical UTF-8 bytes.

Also includes machine-checked counterexamples to naive `(sort, name)` sorting and
to renaming invariance, and LF/CRLF byte normalization invariance.
-/

namespace Globus

open Std

/-- Per-form sort label per SPEC §18.1. -/
def Decl.sortLabel : Decl → String
  | .identity n _ | .kind n _ | .aspect n | .param n | .void n
  | .nestRule n _ _ | .edgeKind n | .locus n _ _ _ _ _ _ => n
  | .edge k _ _ => k
  | .host path _ => path
  | .crossref target _ => target

def optFieldStr (k : String) (v : Option String) : String :=
  match v with
  | none => ""
  | some val => " " ++ k ++ "=" ++ val

/-- Byte-lexicographic string `≤` used only to sort canonical dynamics items deterministically. -/
def strBaLe (a b : String) : Bool :=
  decide (a.toUTF8 ≤ b.toUTF8)

/-- Canonical rendering of one dynamics action: `action()` or `action(k1=v1,k2=v2)` with sorted args. -/
def renderDynAct (d : DynAct) : String :=
  let sortedArgs := sortBy strBaLe d.args
  d.action ++ "(" ++ String.intercalate "," sortedArgs ++ ")"

def renderDynamics (dyn : List DynAct) : String :=
  if dyn.isEmpty then ""
  else
    let sortedActions := sortBy strBaLe (dyn.map renderDynAct)
    " dynamics " ++ String.intercalate " " sortedActions

/-- Canonical single-spaced line per declaration form (SPEC §18.1 field order). -/
def Decl.canonLine : Decl → String
  | .identity n v => "globus " ++ n ++ optFieldStr "version" v
  | .kind n c => "kind " ++ n ++ " combine=" ++ c.keyword
  | .aspect n => "aspect " ++ n
  | .param n => "param " ++ n
  | .void n => "void " ++ n
  | .nestRule n pk ck => "nest rule " ++ n ++ " parent=" ++ pk ++ " child=" ++ ck
  | .edgeKind n => "edgekind " ++ n
  | .edge k f t => "edge " ++ k ++ " from=" ++ f ++ " to=" ++ t
  | .locus n kindOpt aspectOpt parentOpt boundaryOpt integralOpt dyn =>
    "locus " ++ n ++ optFieldStr "kind" kindOpt ++ optFieldStr "aspect" aspectOpt ++
    optFieldStr "parent" parentOpt ++ optFieldStr "boundary" boundaryOpt ++
    optFieldStr "integral" integralOpt ++ renderDynamics dyn
  | .host p pin => "host path=" ++ p ++ optFieldStr "id" pin
  | .crossref t v => "crossref " ++ t ++ " via=" ++ v

/-- Total sort key triple `(sortRank, sortLabel UTF-8, canonLine UTF-8)`. -/
def canonSortKey (d : Decl) : Nat × ByteArray × ByteArray :=
  (d.sort.rank, d.sortLabel.toUTF8, d.canonLine.toUTF8)

def keyLe (a b : Nat × ByteArray × ByteArray) : Bool :=
  decide (a.1 < b.1 ∨ (a.1 = b.1 ∧ (a.2.1 < b.2.1 ∨ (a.2.1 = b.2.1 ∧ a.2.2 ≤ b.2.2))))

theorem keyLe_trans : ∀ a b c : Nat × ByteArray × ByteArray,
    keyLe a b = true → keyLe b c = true → keyLe a c = true := by
  intro a b c h1 h2
  simp only [keyLe, decide_eq_true_eq] at h1 h2 ⊢
  grind

theorem keyLe_total (a b : Nat × ByteArray × ByteArray) :
    keyLe a b = true ∨ keyLe b a = true := by
  simp only [keyLe, decide_eq_true_eq]
  grind

theorem keyLe_asym : ∀ a b : Nat × ByteArray × ByteArray,
    keyLe a b = true → keyLe b a = true → a = b := by
  intro a b h1 h2
  simp only [keyLe, decide_eq_true_eq] at h1 h2
  grind [le_antisymm]

def canonKeys (ds : List Decl) : List (Nat × ByteArray × ByteArray) :=
  sortBy keyLe (ds.map canonSortKey)

def canonicalLines (ds : List Decl) : List ByteArray :=
  (canonKeys ds).map (fun k => k.2.2)

theorem canonicalKeys_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    canonKeys ds = canonKeys ds' := by
  unfold canonKeys
  apply sorted_unique keyLe_asym
  · exact sortBy_pairwise keyLe_trans keyLe_total _
  · exact sortBy_pairwise keyLe_trans keyLe_total _
  · exact (sortBy_perm keyLe _).trans ((hp.map _).trans (sortBy_perm keyLe _).symm)

theorem canonical_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    canonicalLines ds = canonicalLines ds' := by
  unfold canonicalLines
  rw [canonicalKeys_perm_invariant hp]

/-- Non-overlapping line intercalation with single `\n` (`10`) and no trailing newline. -/
def joinLines : List ByteArray → ByteArray
  | [] => ByteArray.empty
  | b :: [] => b
  | b :: c :: cs => b ++ ByteArray.mk #[10] ++ joinLines (c :: cs)

def canonicalFileBytes (ds : List Decl) : ByteArray :=
  joinLines (canonicalLines ds)

theorem canonicalFileBytes_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    canonicalFileBytes ds = canonicalFileBytes ds' :=
  congrArg joinLines (canonical_perm_invariant hp)

/-- Canonical `.loc` lines: fixed `frame <globus>` first line, then locus canonical line. -/
def canonicalLocLines (frame : Name) (d : Decl) : List ByteArray :=
  [("frame " ++ frame).toUTF8, d.canonLine.toUTF8]

def canonicalLocBytes (frame : Name) (d : Decl) : ByteArray :=
  joinLines (canonicalLocLines frame d)

/-- Presentation wrapper: raw spacing, comment text, and source line number are discarded. -/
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

/-- Content identity (`sha256:<lowercase-hex>`) of a parsed `.glob` declaration tree. -/
def contentIdentity (ds : List Decl) : String :=
  "sha256:" ++ sha256HexBytes (canonicalFileBytes ds)

theorem contentIdentity_perm_invariant {ds ds' : List Decl} (hp : ds.Perm ds') :
    contentIdentity ds = contentIdentity ds' := by
  unfold contentIdentity
  rw [canonicalFileBytes_perm_invariant hp]

/-! ### Machine-checked counterexamples to overclaims -/

/-- Literal `(sort, name)` label where forms lacking `<name>` use `""` (mirrors SPEC pre-fix gap). -/
def Decl.nameKey : Decl → String
  | .identity n _ | .kind n _ | .aspect n | .param n | .void n
  | .nestRule n _ _ | .edgeKind n | .locus n _ _ _ _ _ _ => n
  | .edge k _ _ => k
  | .host _ _ => ""
  | .crossref t _ => t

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

/-! ### LF/CRLF byte normalization (SPEC §18.1, INT-0005 cross-OS invariance) -/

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

end Globus
