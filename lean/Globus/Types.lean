/-!
# Core GLN types and strata (SPEC §14.1, §15.2, §10, §19.3)

Pure Lean 4 definitions over bundled `Init`/`Std` (zero Mathlib). All declarations
live under `namespace Globus` so `globus-lean-audit` covers every one of them via
the component-wise prefix `Globus`.
-/

namespace Globus

abbrev Name := String

/-- Built-in strata (`sort` stratum) per SPEC §14.1 table order. -/
inductive GlnSort
  | globus | kind | aspect | parameter | void | rule | locus | host | crossref
  deriving DecidableEq, Repr, BEq

/-- Canonical sort rank: exact order of §14.1 sort table (0..8). -/
def GlnSort.rank : GlnSort → Nat
  | .globus => 0
  | .kind => 1
  | .aspect => 2
  | .parameter => 3
  | .void => 4
  | .rule => 5
  | .locus => 6
  | .host => 7
  | .crossref => 8

/-- Closed set of combination laws (SPEC §15.2). -/
inductive Law
  | disjointUnion | additiveMeasure | topologicalJoin | sequence
  deriving DecidableEq, Repr, BEq

def Law.keyword : Law → String
  | .disjointUnion => "disjoint-union"
  | .additiveMeasure => "additive-measure"
  | .topologicalJoin => "topological-join"
  | .sequence => "sequence"

/-- Default law when `combine=` is omitted (SPEC §15.2). -/
def Law.default : Law := .disjointUnion

/-- Closed-set keyword parser: unknown strings yield `none`. -/
def parseLawKeyword (s : String) : Option Law :=
  if s = "disjoint-union" then some .disjointUnion
  else if s = "additive-measure" then some .additiveMeasure
  else if s = "topological-join" then some .topologicalJoin
  else if s = "sequence" then some .sequence
  else none

/-- Registered rule identifiers GLN-001..GLN-019 (SPEC §10, §19.3; GLN-009 reserved). -/
inductive RuleId
  | gln001 | gln002 | gln003 | gln004 | gln005 | gln006 | gln007 | gln008 | gln009
  | gln010 | gln011 | gln012 | gln013 | gln014 | gln015 | gln016 | gln017 | gln018
  | gln019
  deriving DecidableEq, Repr, BEq

def RuleId.code : RuleId → String
  | .gln001 => "GLN-001"
  | .gln002 => "GLN-002"
  | .gln003 => "GLN-003"
  | .gln004 => "GLN-004"
  | .gln005 => "GLN-005"
  | .gln006 => "GLN-006"
  | .gln007 => "GLN-007"
  | .gln008 => "GLN-008"
  | .gln009 => "GLN-009"
  | .gln010 => "GLN-010"
  | .gln011 => "GLN-011"
  | .gln012 => "GLN-012"
  | .gln013 => "GLN-013"
  | .gln014 => "GLN-014"
  | .gln015 => "GLN-015"
  | .gln016 => "GLN-016"
  | .gln017 => "GLN-017"
  | .gln018 => "GLN-018"
  | .gln019 => "GLN-019"

/-- GLN-009 is reserved and intentionally unused (SPEC §10). -/
def RuleId.reserved : RuleId → Bool
  | .gln009 => true
  | _ => false

/-- All 19 registered rule IDs in numeric order. -/
def allRuleIds : Array RuleId :=
  #[.gln001, .gln002, .gln003, .gln004, .gln005, .gln006, .gln007, .gln008, .gln009,
    .gln010, .gln011, .gln012, .gln013, .gln014, .gln015, .gln016, .gln017, .gln018,
    .gln019]

/-- Dynamics action (`appears`, `disappears`, `change`) with `key=value` argument tokens (SPEC §7). -/
structure DynAct where
  action : String
  args : List String
  deriving DecidableEq, Repr, BEq

/-- Parsed declaration forms (SPEC §3, §13–§17). Spans/source formatting live outside `Decl`. -/
inductive Decl
  | identity (name : Name) (version : Option String)
  | kind (name : Name) (combine : Law)
  | aspect (name : Name)
  | param (name : Name)
  | void (name : Name)
  | nestRule (name pk ck : Name)
  | edgeKind (name : Name)
  | edge (kind fromL toL : Name)
  | locus (name : Name) (kind : Option Name) (aspect parent boundary integral : Option String)
      (dyn : List DynAct)
  | host (path : Name) (pin : Option String)
  | crossref (target via : Name)
  deriving DecidableEq, Repr, BEq

/-- The §14.1 sort of each declaration form. -/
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

/-- Entity classes entering the flat per-file namespace (SPEC §8; mirrors `src/validate/symbols.rs`). -/
inductive Entity
  | identity | kind | aspect | void | locus | nestRule | edgeKind
  deriving DecidableEq, Repr, BEq

/-- Symbol-table namespace class for `Decl` (`none` for `edge` and `crossref`, which introduce no entity). -/
def Decl.namespaceEntity : Decl → Option Entity
  | .identity .. => some .identity
  | .kind .. => some .kind
  | .aspect .. => some .aspect
  | .void .. => some .void
  | .locus .. => some .locus
  | .nestRule .. => some .nestRule
  | .edgeKind .. => some .edgeKind
  | .host .. | .param .. | .edge .. | .crossref .. => none

/-- Declared v0.1 namespace name owned by a declaration (`none` when `namespaceEntity` is `none`). -/
def Decl.ownedName : Decl → Option Name
  | .identity n _ | .kind n _ | .aspect n | .void n
  | .nestRule n _ _ | .edgeKind n | .locus n _ _ _ _ _ _ => some n
  | .param .. | .host .. | .edge .. | .crossref .. => none

end Globus
