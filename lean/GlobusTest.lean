import Globus

/-!
# Runtime test runner for the `Globus` Lean library

Each `test*` function returns `List (String × Bool)` of named sub-assertions.
`failuresOf` is the pure failure filter used by `main` to decide exit code 0/1.
-/

namespace GlobusTest

open Globus

def failuresOf (checks : List (String × Bool)) : List String :=
  match checks with
  | [] => []
  | (label, ok) :: rest =>
    if ok then failuresOf rest else label :: failuresOf rest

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

def combineLawChecks : List (String × Bool) :=
  tag "testCombineLegalityAcceptReject" testCombineLegalityAcceptReject ++
  tag "testDefaultLawResolution" testDefaultLawResolution

def sampleDeclsA : List Decl :=
  [
    .identity "earth" (some "0.2"),
    .kind "nation" Law.default,
    .kind "ocean" .additiveMeasure,
    .host "loci/eurasia.loc" none,
    .host "loci/pacific.loc" (some "sha256:deadbeef"),
    .edge "door" "a" "b",
    .edge "door" "b" "a",
    .locus "eurasia" (some "nation") (some "sovereignty") none none (some "patch(lat=1)") [
      { action := "change", args := ["z=2", "a=1"] },
      { action := "appears", args := ["at=proper-time"] }
    ]
  ]

def testCanonicalPermutationExamples : List (String × Bool) :=
  let ds := sampleDeclsA
  let rev := ds.reverse
  let ha : Decl := .host "a.loc" none
  let hb : Decl := .host "b.loc" none
  let locD : Decl := Decl.locus "x" (some "room") none none none (some "hall(w=40ft)") []
  let expectedLocLine := ("frame earth\n" ++ locD.canonLine).toUTF8
  [
    ("reverse-identical-bytes", canonicalFileBytes ds == canonicalFileBytes rev),
    ("two-hosts-order-invariant", canonicalFileBytes [ha, hb] == canonicalFileBytes [hb, ha]),
    ("two-edges-order-invariant", canonicalFileBytes [Decl.edge "door" "x" "y", Decl.edge "door" "y" "z"] == canonicalFileBytes [Decl.edge "door" "y" "z", Decl.edge "door" "x" "y"]),
    ("default-combine-materialized", (Decl.kind "nation" Law.default).canonLine == (Decl.kind "nation" .disjointUnion).canonLine && (Decl.kind "nation" .disjointUnion).canonLine == "kind nation combine=disjoint-union"),
    ("loc-fixed-frame-first-line", canonicalLocBytes "earth" locD == expectedLocLine),
    ("locus-dynamics-canonicalized-stable", (Decl.locus "x" (some "room") none none none none [
        { action := "change", args := ["z=2", "a=1"] },
        { action := "appears", args := ["at=p"] }
      ]).canonLine == (Decl.locus "x" (some "room") none none none none [
        { action := "appears", args := ["at=p"] },
        { action := "change", args := ["a=1", "z=2"] }
      ]).canonLine)
  ]

def testEolNormalizeCrlfRoundtrip : List (String × Bool) :=
  let cases : List (List UInt8) :=
    [[], [65, 66, 10, 67], "globus earth\nkind room\nlocus a kind=room\n".toUTF8.data.toList]
  let oks := cases.map (fun bs =>
    (bs.all (fun b => b != 13)) && (eolNormalize (toCRLF bs) == bs))
  cases.zip oks |>.map (fun (bs, ok) => ("eol-roundtrip-len-" ++ toString bs.length, ok))

def testNaiveAndRenamingCounterexamples : List (String × Bool) :=
  let n1 := naiveCanon [.host "a.loc" none, .host "b.loc" none]
  let n2 := naiveCanon [.host "b.loc" none, .host "a.loc" none]
  let r1 := canonicalLines [.kind "alpha" .disjointUnion]
  let r2 := canonicalLines [.kind "beta" .disjointUnion]
  [
    ("naive-sort-differs-at-runtime", n1 != n2),
    ("renaming-changes-canonical-at-runtime", r1 != r2)
  ]

def canonicalChecks : List (String × Bool) :=
  tag "testCanonicalPermutationExamples" testCanonicalPermutationExamples ++
  tag "testEolNormalizeCrlfRoundtrip" testEolNormalizeCrlfRoundtrip ++
  tag "testNaiveAndRenamingCounterexamples" testNaiveAndRenamingCounterexamples

def repeatA (n : Nat) : String :=
  (List.replicate n 'a').foldl (fun s ch => s.push ch) ""

def testSha256FipsVectors : List (String × Bool) :=
  [
    ("five-vectors-pass", sha256FipsVectorsOk),
    ("vector-0-empty", sha256Hex "" == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
    ("vector-1-abc", sha256Hex "abc" == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
    ("vector-2-fips56", sha256Hex "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq" == "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"),
    ("vector-3-a56", sha256Hex (repeatA 56) == "b35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a"),
    ("vector-4-a64", sha256Hex (repeatA 64) == "ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb")
  ]

def testContentIdentityFormat : List (String × Bool) :=
  let ds := sampleDeclsA
  let cid := contentIdentity ds
  let bodyChars := cid.toList.drop 7
  let hexSetOk := bodyChars.all (fun c => c ∈ "0123456789abcdef".toList)
  [
    ("prefix-sha256", cid.startsWith "sha256:"),
    ("length-71", cid.length == 71),
    ("lowercase-hex-chars", hexSetOk),
    ("permutation-invariant-id", contentIdentity ds == contentIdentity ds.reverse)
  ]

def sha256Checks : List (String × Bool) :=
  tag "testSha256FipsVectors" testSha256FipsVectors ++
  tag "testContentIdentityFormat" testContentIdentityFormat

/-! ### T-205 checks tests (`runChecksTests`) -/

def legalChainDecls : List Decl :=
  [
    Decl.identity "g" none,
    Decl.kind "room" .disjointUnion,
    Decl.nestRule "r1" "room" "room",
    Decl.locus "a" (some "room") none none none none [],
    Decl.locus "b" (some "room") none (some "a") none none [],
    Decl.locus "c" (some "room") none (some "b") none none []
  ]

def threeCycleDecls : List Decl :=
  [
    Decl.identity "g" none,
    Decl.kind "room" .disjointUnion,
    Decl.nestRule "r1" "room" "room",
    Decl.locus "a" (some "room") none (some "b") none none [],
    Decl.locus "b" (some "room") none (some "c") none none [],
    Decl.locus "c" (some "room") none (some "a") none none []
  ]

def testCycleWitnessesRejected : List (String × Bool) :=
  let Stwo := locusNamesOf twoCycleDecls
  [
    ("self-loop-validateV01-gln005", selfLoopDecls |> validateV01 |> (·.contains RuleId.gln005)),
    ("two-cycle-validateV01-gln005", twoCycleDecls |> validateV01 |> (·.contains RuleId.gln005)),
    ("three-cycle-validateV01-gln005", threeCycleDecls |> validateV01 |> (·.contains RuleId.gln005)),
    ("checkAllAcyclic-false-on-2cycle", !(checkAllAcyclic (parentFnOf Stwo twoCycleDecls) Stwo)),
    ("self-loop-selfParentB-true-and-gln005Triggered", selfParentB selfLoopDecls && gln005Triggered selfLoopDecls),
    ("legal-chain-no-gln005", !(legalChainDecls |> validateV01 |> (·.contains RuleId.gln005))),
    ("legal-chain-checkAllAcyclic-true", checkAllAcyclic (parentFnOf (locusNamesOf legalChainDecls) legalChainDecls) (locusNamesOf legalChainDecls))
  ]

def testTarskiFrameNonUnique : List (String × Bool) :=
  [
    ("frames-differ", tarskiF1 != tarskiF2),
    ("both-satisfy-loci", satisfiesB tarskiF1 tarskiLoci && satisfiesB tarskiF2 tarskiLoci)
  ]

def testClosedWorldAndStratificationRuntime : List (String × Bool) :=
  let wizardLocus : List Decl :=
    [Decl.identity "g" none, Decl.kind "room" .disjointUnion, Decl.locus "h" (some "wizard") none none none none []]
  let noKindLocus : List Decl :=
    [Decl.identity "g" none, Decl.locus "h" none none none none none []]
  let aspLocus : List Decl :=
    [Decl.identity "g" none, Decl.kind "room" .disjointUnion, Decl.locus "h" (some "room") (some "ghost-asp") none none none []]
  let parentLocus : List Decl :=
    [Decl.identity "g" none, Decl.kind "room" .disjointUnion, Decl.locus "h" (some "room") none (some "ghost-p") none none []]
  let nestLocus : List Decl :=
    [Decl.identity "g" none, Decl.kind "room" .disjointUnion, Decl.nestRule "r1" "room" "ghost-k"]
  [
    ("closed-world-ok-true", closedWorldOk ["a", "b"] ["a"]),
    ("closed-world-ok-false", !closedWorldOk ["a"] ["ghost"]),
    ("stratification-ok-true", stratificationOk ["room"] [("h", some "room")]),
    ("stratification-ok-false-none", !stratificationOk ["room"] [("h", none)]),
    ("stratification-ok-false-kind", !stratificationOk ["room"] [("h", some "wizard")]),
    ("validate-undeclared-kind-gln003-no-gln001", validateV01 wizardLocus |> fun ds => ds.contains RuleId.gln003 && !(ds.contains RuleId.gln001)),
    ("validate-missing-kind-gln003", validateV01 noKindLocus |> (·.contains RuleId.gln003)),
    ("validate-aspect-gln008", validateV01 aspLocus |> (·.contains RuleId.gln008)),
    ("validate-parent-gln001", validateV01 parentLocus |> (·.contains RuleId.gln001)),
    ("validate-nest-kind-gln001", validateV01 nestLocus |> (·.contains RuleId.gln001))
  ]

def testParamAndGuardRuntime : List (String × Bool) :=
  let env : GuardEnv := fun n => if n == "x" then 1 else 0
  let g1 : GuardEnv → Bool := fun e => e "x" == 1
  let g2 : GuardEnv → Bool := fun e => decide (e "x" > 0)
  let gBad : GuardEnv → Bool := fun e => decide (e "x" > 5)
  [
    ("literal-always-ok", paramRefsOk [] [.literal "t"]),
    ("proper-time-convention-ok-undeclared", paramRefsOk [] [.paramRef "proper-time"]),
    ("declared-param-ok", paramRefsOk ["torch-fuel"] [.paramRef "torch-fuel"]),
    ("undeclared-param-rejected", !paramRefsOk [] [.paramRef "undeclared-p"]),
    ("guards-all-pass", allGuards [g1, g2] env),
    ("guards-conjunction-fails-if-one-fails", !allGuards [g1, gBad] env)
  ]

def testAxiomAllowlistPredicate : List (String × Bool) :=
  [
    ("rejects-sorryAx", !axiomListAllowed #[``sorryAx]),
    ("rejects-native-ax", !axiomListAllowed #[Lean.Name.mkStr2 "_native" "native_decide"]),
    ("accepts-standard-three", axiomListAllowed #[``propext, ``Classical.choice, ``Quot.sound]),
    ("rejects-sorry-plus-allowed", !axiomListAllowed #[``propext, ``sorryAx])
  ]

def testHarnessFailsOnFalse : List (String × Bool) :=
  [
    ("failuresOf-empty-on-all-true", failuresOf [("a", true), ("b", true)] == []),
    ("failuresOf-nonempty-on-false", failuresOf [("a", true), ("bad-one", false)] == ["bad-one"])
  ]

def checksChecks : List (String × Bool) :=
  tag "testCycleWitnessesRejected" testCycleWitnessesRejected ++
  tag "testTarskiFrameNonUnique" testTarskiFrameNonUnique ++
  tag "testClosedWorldAndStratificationRuntime" testClosedWorldAndStratificationRuntime ++
  tag "testParamAndGuardRuntime" testParamAndGuardRuntime ++
  tag "testAxiomAllowlistPredicate" testAxiomAllowlistPredicate ++
  tag "testHarnessFailsOnFalse" testHarnessFailsOnFalse

end GlobusTest

def main : IO Unit := do
  let suites : List (String × List (String × Bool)) :=
    [
      ("runCombineLawTests", GlobusTest.combineLawChecks),
      ("runCanonicalTests", GlobusTest.canonicalChecks),
      ("runSha256Tests", GlobusTest.sha256Checks),
      ("runChecksTests", GlobusTest.checksChecks)
    ]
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
