import Globus

/-!
# Runtime test runner for the `Globus` Lean library

Each `test*` function returns `List (String × Bool)` of named sub-assertions.
`failuresOf` is the pure failure filter used by `main` to decide exit code 0/1.
-/

namespace GlobusTest

open Globus

/-- Pure failure-filter helper: returns labels of failing assertions. -/
def failuresOf (checks : List (String × Bool)) : List String :=
  match checks with
  | [] => []
  | (label, ok) :: rest =>
    if ok then failuresOf rest else label :: failuresOf rest

/-- Prefix sub-assertion labels with their `test*` function name. -/
def tag (fnName : String) (cs : List (String × Bool)) : List (String × Bool) :=
  cs.map (fun (l, b) => (fnName ++ "/" ++ l, b))

def testCombineLegalityAcceptReject : List (String × Bool) :=
  let duOk := match duCombineList ([1, 2] : List Nat) [3] with
    | .ok r => r == [1, 2, 3]
    | .error _ => false
  let duOverlap := match duCombineList ([1, 2] : List Nat) [2] with
    | .error r => r == RuleId.gln015
    | .ok _ => false
  let amOk := match amCombine (some ("area", 3)) (some ("area", 4)) with
    | .ok (k, v) => k == "area" && v == 7
    | .error _ => false
  let amMismatch := match amCombine (some ("area", 3)) (some ("vol", 4)) with
    | .error r => r == RuleId.gln015
    | .ok _ => false
  let amMissing := match amCombine (none) (some ("area", 4)) with
    | .error r => r == RuleId.gln015
    | .ok _ => false
  let r1 : Nat → Prop := fun x => x = 1
  let r2 : Nat → Prop := fun x => x = 2
  let l1 : Nat × Nat → Prop := fun p => p.1 = 1 ∧ p.2 = 2
  let l2 : Nat × Nat → Prop := fun p => p.1 = 3 ∧ p.2 = 4
  let tjOk := exceptIsOk (tjCombine r1 r2 l1 l2)
  let seq1 := match seqCombine ([1, 2] : List Nat) [3] with
    | .ok r => r == [1, 2, 3]
    | .error _ => false
  let seq2 := match seqCombine ([3] : List Nat) [1, 2] with
    | .ok r => r == [3, 1, 2]
    | .error _ => false
  [
    ("du-disjoint-ok", duOk),
    ("du-overlap-gln015", duOverlap),
    ("am-matching-key-sum", amOk),
    ("am-mismatched-key-gln015", amMismatch),
    ("am-missing-key-gln015", amMissing),
    ("tj-no-measure-required-ok", tjOk),
    ("seq-ordered-a-b", seq1),
    ("seq-ordered-b-a", seq2)
  ]

def testDefaultLawResolution : List (String × Bool) :=
  [
    ("default-is-disjoint-union", Law.default == Law.disjointUnion),
    ("parse-disjoint-union", parseLawKeyword "disjoint-union" == some Law.disjointUnion),
    ("parse-additive-measure", parseLawKeyword "additive-measure" == some Law.additiveMeasure),
    ("parse-topological-join", parseLawKeyword "topological-join" == some Law.topologicalJoin),
    ("parse-sequence", parseLawKeyword "sequence" == some Law.sequence),
    ("parse-unknown-none", parseLawKeyword "bogus-law" == none),
    ("parse-empty-none", parseLawKeyword "" == none),
    ("rule-code-gln015", RuleId.gln015.code == "GLN-015"),
    ("rule-gln009-reserved", RuleId.gln009.reserved && !RuleId.gln001.reserved)
  ]

/-- Suite 1 (T-203): combination laws. Returns named checks for `main` harness. -/
def combineLawChecks : List (String × Bool) :=
  tag "testCombineLegalityAcceptReject" testCombineLegalityAcceptReject ++
  tag "testDefaultLawResolution" testDefaultLawResolution

end GlobusTest

def main : IO Unit := do
  let suites : List (String × List (String × Bool)) :=
    [("runCombineLawTests", GlobusTest.combineLawChecks)]
  let mut totalFailed : List String := []
  for (sname, checks) in suites do
    let failed := GlobusTest.failuresOf checks
    if failed.isEmpty then
      IO.println s!"suite {sname}: passed"
    else
      for f in failed do
        IO.eprintln s!"FAIL [{sname}]: {f}"
      totalFailed := totalFailed ++ failed
  if totalFailed.isEmpty then
    IO.println "all tests passed"
    IO.Process.exit 0
  else
    IO.eprintln s!"FAILED {totalFailed.length} checks"
    IO.Process.exit 1
