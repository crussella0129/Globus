import Globus.Types
import Globus.Canonical
import Globus.Checks

/-!
# Line-oriented GLN v0.1 `.glob` parser (mirrors `src/gln/parse.rs`)

Operates on raw `ByteArray` source after `eolNormalize` (`\r\n` → `\n`), strips
`#` comments per line, splits lines on `\n`, and parses each non-blank line with
a byte cursor bounded by `fuel` (structural recursion, no `partial`).
Preserves raw `integral=` / field payload slices verbatim (UTF-8 safe).
-/

namespace Globus

def isSpaceB (b : UInt8) : Bool :=
  b.toNat == 32 || b.toNat == 9 || b.toNat == 10 || b.toNat == 12 || b.toNat == 13

def isLowerB (b : UInt8) : Bool := decide (97 ≤ b.toNat ∧ b.toNat ≤ 122)
def isUpperB (b : UInt8) : Bool := decide (65 ≤ b.toNat ∧ b.toNat ≤ 90)
def isDigitB (b : UInt8) : Bool := decide (48 ≤ b.toNat ∧ b.toNat ≤ 57)
def isAlnumB (b : UInt8) : Bool := isLowerB b || isUpperB b || isDigitB b
def isNameCharB (b : UInt8) : Bool := isLowerB b || isDigitB b || b.toNat == 45
def isAtomCharB (b : UInt8) : Bool := isAlnumB b || b.toNat == 45 || b.toNat == 95 || b.toNat == 46

def byteAt (bs : ByteArray) (i : Nat) : Option UInt8 :=
  if i < bs.size then some bs[i]! else none

def takeWhileGo (bs : ByteArray) (p : UInt8 → Bool) : Nat → Nat → Nat
  | 0, pos => pos
  | fuel + 1, pos =>
    if pos < bs.size && p bs[pos]! then takeWhileGo bs p fuel (pos + 1) else pos

def takeWhileB (bs : ByteArray) (p : UInt8 → Bool) (start : Nat) : Nat :=
  takeWhileGo bs p bs.size start

def skipWsB (bs : ByteArray) (i : Nat) : Nat :=
  takeWhileB bs isSpaceB i

def sliceStr (bs : ByteArray) (start stop : Nat) : String :=
  (String.fromUTF8? (bs.extract start stop)).getD ""



def startsWithBytesGo (bs : ByteArray) (pat : ByteArray) (pos : Nat) : Nat → Nat → Bool
  | 0, _ => true
  | fuel + 1, k =>
    pos + k < bs.size && k < pat.size && bs[pos + k]! == pat[k]! && startsWithBytesGo bs pat pos fuel (k + 1)

def startsWithBytes (bs : ByteArray) (pat : ByteArray) (pos : Nat) : Bool :=
  pos + pat.size ≤ bs.size && startsWithBytesGo bs pat pos pat.size 0

def isKeywordBoundary (bs : ByteArray) (afterPos : Nat) : Bool :=
  match byteAt bs afterPos with
  | none => true
  | some b => isSpaceB b

def scanNameP (bs : ByteArray) (i : Nat) : Except String (String × Nat) :=
  let j := skipWsB bs i
  match byteAt bs j with
  | some b =>
    if isLowerB b then
      let e := takeWhileB bs isNameCharB (j + 1)
      .ok (sliceStr bs j e, e)
    else .error "expected a lowercase name"
  | none => .error "expected a lowercase name"

def scanKeywordP (bs : ByteArray) (kw : String) (i : Nat) : Except String Nat :=
  let j := skipWsB bs i
  let kb := kw.toUTF8
  if startsWithBytes bs kb j && isKeywordBoundary bs (j + kb.size) then
    .ok (j + kb.size)
  else
    .error s!"expected keyword '{kw}'"

def scanBalancedGo (bs : ByteArray) : Nat → Nat → Nat → Except String Nat
  | 0, _, _ => .error "unclosed parenthesis"
  | fuel + 1, pos, depth =>
    match byteAt bs pos with
    | none => .error "unclosed parenthesis"
    | some b =>
      if b.toNat == 40 then scanBalancedGo bs fuel (pos + 1) (depth + 1)
      else if b.toNat == 41 then
        if depth == 1 then .ok (pos + 1) else scanBalancedGo bs fuel (pos + 1) (depth - 1)
      else scanBalancedGo bs fuel (pos + 1) depth

def scanBalancedParens (bs : ByteArray) (i : Nat) : Except String Nat :=
  if byteAt bs i != some 40 then .error "expected '('" else scanBalancedGo bs bs.size (i + 1) 1

/-- `value` in `parse.rs`: head atom chars then optional attached balanced parens; verbatim slice. -/
def scanValueP (bs : ByteArray) (i : Nat) : Except String (String × Nat) :=
  let j := skipWsB bs i
  let eHead := takeWhileB bs isAtomCharB j
  if eHead == j then .error "expected a value"
  else
    if byteAt bs eHead == some 40 then
      match scanBalancedParens bs eHead with
      | .ok endP => .ok (sliceStr bs j endP, endP)
      | .error e => .error e
    else
      .ok (sliceStr bs j eHead, eHead)

/-- Exact `key=` prefix (no space before `=`); returns position right after `=`. -/
def fieldPrefixP (bs : ByteArray) (key : String) (i : Nat) : Except String Nat :=
  let j := skipWsB bs i
  let kb := key.toUTF8
  if startsWithBytes bs kb j then
    let afterK := j + kb.size
    if byteAt bs afterK == some 61 then .ok (afterK + 1)
    else .error s!"expected '{key}='"
  else .error s!"expected '{key}='"

def rawFieldP (bs : ByteArray) (key : String) (i : Nat) : Except String (String × Nat) :=
  match fieldPrefixP bs key i with
  | .ok afterEq => scanValueP bs afterEq
  | .error e => .error e

/-- `word` in `parse.rs`: lowercase ASCII letters only (`[a-z]+`); returns `(word, afterWordEnd, skipPos)`. -/
def peekWordP (bs : ByteArray) (i : Nat) : Option (String × Nat × Nat) :=
  let j := skipWsB bs i
  let e := takeWhileB bs isLowerB j
  if e == j then none else some (sliceStr bs j e, e, j)

/-- `atom_value` for dynamics args: ASCII alnum or `-_.`, no parens. -/
def atomValueP (bs : ByteArray) (i : Nat) : Except String (String × Nat) :=
  let j := skipWsB bs i
  let e := takeWhileB bs isAtomCharB j
  if e == j then .error "expected dynamics atom value" else .ok (sliceStr bs j e, e)

def parseDynArgs (bs : ByteArray) : Nat → Nat → List String → Except String (List String × Nat)
  | 0, _, _ => .error "dynamics arguments unclosed"
  | fuel + 1, pos, revArgs =>
    match scanNameP bs pos with
    | .error e => .error e
    | .ok (k, p1) =>
      let jEq := skipWsB bs p1
      if byteAt bs jEq != some 61 then .error "dynamics argument expected '='"
      else
        match atomValueP bs (jEq + 1) with
        | .error e => .error e
        | .ok (v, p2) =>
          let nextArgs := revArgs ++ [k ++ "=" ++ v]
          let jNext := skipWsB bs p2
          match byteAt bs jNext with
          | some b =>
            if b.toNat == 44 then parseDynArgs bs fuel (jNext + 1) nextArgs
            else if b.toNat == 41 then .ok (nextArgs, jNext + 1)
            else .error "dynamics arguments expected ',' or ')'"
          | none => .error "dynamics arguments expected ',' or ')'"

def parseDynamicsP (bs : ByteArray) : Nat → Nat → List DynAct → Except String (List DynAct × Nat)
  | 0, pos, acc => .ok (acc, pos)
  | fuel + 1, pos, acc =>
    let j := skipWsB bs pos
    if j >= bs.size then .ok (acc, j)
    else
      match scanNameP bs j with
      | .error e => .error e
      | .ok (action, p1) =>
        if action != "appears" && action != "disappears" && action != "change" then
          .error "dynamics: expected action (appears, disappears, change)"
        else
          let jOpen := skipWsB bs p1
          if byteAt bs jOpen != some 40 then .error "dynamics expected '('"
          else
            let afterOpen := skipWsB bs (jOpen + 1)
            if byteAt bs afterOpen == some 41 then
              parseDynamicsP bs fuel (afterOpen + 1) (acc ++ [{ action := action, args := [] }])
            else
              match parseDynArgs bs bs.size (afterOpen) [] with
              | .ok (args, nextPos) =>
                parseDynamicsP bs fuel nextPos (acc ++ [{ action := action, args := args }])
              | .error e => .error e

def finishLineP (bs : ByteArray) (i : Nat) : Except String Unit :=
  if skipWsB bs i >= bs.size then .ok () else .error "unexpected trailing tokens"

structure LocusBuild where
  kind : Option String := none
  aspect : Option String := none
  parent : Option String := none
  boundary : Option String := none
  integral : Option String := none
  dyn : List DynAct := []

def parseLocusRest (bs : ByteArray) (name : String) : Nat → Nat → List String → LocusBuild → Except String Decl
  | 0, pos, _, b =>
    if skipWsB bs pos >= bs.size then
      .ok (Decl.locus name b.kind b.aspect b.parent b.boundary b.integral b.dyn)
    else .error "locus loop fuel exhausted"
  | fuel + 1, pos, seen, b =>
    let j := skipWsB bs pos
    if j >= bs.size then
      .ok (Decl.locus name b.kind b.aspect b.parent b.boundary b.integral b.dyn)
    else
      match peekWordP bs j with
      | some (w, _, _) =>
        if w == "kind" || w == "aspect" || w == "parent" || w == "boundary" || w == "integral" then
          if seen.contains w then .error s!"locus field '{w}' declared twice"
          else
            match rawFieldP bs w j with
            | .error e => .error e
            | .ok (val, nextPos) =>
              let b' := match w with
                | "kind" => { b with kind := some val }
                | "aspect" => { b with aspect := some val }
                | "parent" => { b with parent := some val }
                | "boundary" => { b with boundary := some val }
                | _ => { b with integral := some val }
              parseLocusRest bs name fuel nextPos (seen ++ [w]) b'
        else if w == "dynamics" then
          if seen.contains "dynamics" then .error "locus field 'dynamics' declared twice"
          else
            -- advance past the keyword `dynamics` (its lowercase letters) from j:
            let kwEnd := takeWhileB bs isLowerB j
            match parseDynamicsP bs (bs.size + 1) kwEnd [] with
            | .ok (acts, nextPos) =>
              parseLocusRest bs name fuel nextPos (seen ++ ["dynamics"]) { b with dyn := acts }
            | .error e => .error e
        else .error s!"locus: unknown field '{w}'"
      | none => .error "locus: expected field keyword"

def parsePairFields (bs : ByteArray) (k1 k2 : String) : Nat → Nat → Option String → Option String → Except String (String × String × Nat)
  | 0, _, _, _ => .error "field loop fuel exhausted"
  | fuel + 1, pos, v1, v2 =>
    let j := skipWsB bs pos
    if j >= bs.size then
      match v1, v2 with
      | some a, some b => .ok (a, b, j)
      | _, _ => .error s!"missing required field ({k1}= and {k2}=)"
    else
      match peekWordP bs j with
      | some (w, _, _) =>
        if w == k1 then
          match rawFieldP bs k1 j with
          | .ok (val, np) => parsePairFields bs k1 k2 fuel np (some val) v2
          | .error e => .error e
        else if w == k2 then
          match rawFieldP bs k2 j with
          | .ok (val, np) => parsePairFields bs k1 k2 fuel np v1 (some val)
          | .error e => .error e
        else .error s!"unexpected field '{w}' (expected {k1}= and {k2}=)"
      | none => .error s!"expected field ({k1}= or {k2}=)"

def parseLineBytes (bs : ByteArray) : Except String Decl :=
  let kwStart := skipWsB bs 0
  let kwEnd := takeWhileB bs isLowerB kwStart
  let kw := sliceStr bs kwStart kwEnd
  if kw == "" then .error "expected a declaration keyword"
  else if kw == "globus" || kw == "kind" || kw == "aspect" || kw == "void" || kw == "edgekind" then
    match scanNameP bs kwEnd with
    | .error e => .error e
    | .ok (name, p1) =>
      match finishLineP bs p1 with
      | .error e => .error e
      | .ok _ =>
        if kw == "globus" then .ok (Decl.identity name none)
        else if kw == "kind" then .ok (Decl.kind name Law.default)
        else if kw == "aspect" then .ok (Decl.aspect name)
        else if kw == "void" then .ok (Decl.void name)
        else .ok (Decl.edgeKind name)
  else if kw == "locus" then
    match scanNameP bs kwEnd with
    | .ok (name, p1) => parseLocusRest bs name (bs.size + 1) p1 [] {}
    | .error e => .error e
  else if kw == "nest" then
    match scanKeywordP bs "rule" kwEnd with
    | .error e => .error e
    | .ok afterRule =>
      match scanNameP bs afterRule with
      | .error e => .error e
      | .ok (name, p1) =>
        match parsePairFields bs "parent" "child" (bs.size + 1) p1 none none with
        | .ok (pk, ck, _) => .ok (Decl.nestRule name pk ck)
        | .error e => .error e
  else if kw == "edge" then
    match scanNameP bs kwEnd with
    | .error e => .error e
    | .ok (edgeKind, p1) =>
      match parsePairFields bs "from" "to" (bs.size + 1) p1 none none with
      | .ok (f, t, _) => .ok (Decl.edge edgeKind f t)
      | .error e => .error e
  else if kw == "crossref" then
    match scanNameP bs kwEnd with
    | .error e => .error e
    | .ok (target, p1) =>
      match rawFieldP bs "via" p1 with
      | .error e => .error e
      | .ok (via, p2) =>
        match finishLineP bs p2 with
        | .ok _ => .ok (Decl.crossref target via)
        | .error e => .error e
  else .error s!"unknown declaration keyword '{kw}'"

/-- Strip `#` comment to end of line (`parse.rs` `find('#')`). -/
def stripHash (bytes : List UInt8) : List UInt8 :=
  match bytes with
  | [] => []
  | b :: bs => if b.toNat == 35 then [] else b :: stripHash bs

/-- Split on `\n` (`10`) after `eolNormalize`; strip comments and drop blank/whitespace-only lines. -/
def takeLineBytes : List UInt8 → List UInt8 × List UInt8
  | [] => ([], [])
  | x :: xs =>
    if x.toNat == 10 then ([], xs)
    else
      let (l1, l2) := takeLineBytes xs
      (x :: l1, l2)

/-- Non-structural inner recursion in `preprocessLines` bounded by list length via fuel. -/
def preprocessLinesGo : Nat → List UInt8 → List ByteArray
  | 0, _ => []
  | fuel + 1, bytes =>
    match bytes with
    | [] => []
    | _ =>
      let (cur, rest) := takeLineBytes bytes
      let cleaned := stripHash cur
      let tailLines := preprocessLinesGo fuel rest
      if cleaned.all isSpaceB then tailLines else ByteArray.mk cleaned.toArray :: tailLines

def preprocessLines (bytes : List UInt8) : List ByteArray :=
  preprocessLinesGo (bytes.length + 1) bytes

def parseLineList : List ByteArray → Except String (List Decl)
  | [] => .ok []
  | l :: ls =>
    match parseLineBytes l with
    | .ok d =>
      match parseLineList ls with
      | .ok ds => .ok (d :: ds)
      | .error e => .error e
    | .error e => .error e

/-- Parse already line-ending-normalized LF byte list. -/
def parseNormalized (normBytes : List UInt8) : Except String (List Decl) :=
  parseLineList (preprocessLines normBytes)

/-- Source entry point: normalizes `\r\n` → `\n` via `eolNormalize` before parsing. -/
def parseSource (src : ByteArray) : Except String (List Decl) :=
  parseNormalized (eolNormalize src.data.toList)

/-- Canonical content identity from parsed source bytes (`none` on parse failure). -/
def parseAndCanonicalId (src : ByteArray) : Option String :=
  match parseSource src with
  | .ok ds => some (contentIdentity ds)
  | .error _ => none

theorem eolNormalize_of_no_cr {xs : List UInt8} (h : ∀ x ∈ xs, x ≠ 13) :
    eolNormalize xs = xs := by
  induction xs with
  | nil => rfl
  | cons b xs ih =>
    have hb : b ≠ 13 := h b (List.mem_cons_self ..)
    have htail : ∀ x ∈ xs, x ≠ 13 := fun x hx => h x (List.mem_cons_of_mem _ hx)
    specialize ih htail
    cases xs with
    | nil => simp [eolNormalize]
    | cons c cs => simp [eolNormalize, hb, ih]

/-- **CRLF/LF canonical content-identity invariance** (parser-linked via `parseSource` EOL normalization). -/
theorem parseAndCanonicalId_crlf_eq_lf (lf : ByteArray)
    (h : ∀ x ∈ lf.data.toList, x ≠ 13) :
    parseAndCanonicalId (ByteArray.mk ((toCRLF lf.data.toList).toArray)) = parseAndCanonicalId lf := by
  unfold parseAndCanonicalId parseSource
  have hdata : (ByteArray.mk ((toCRLF lf.data.toList).toArray)).data.toList = toCRLF lf.data.toList := by
    simp
  rw [hdata, eolNormalize_toCRLF h, eolNormalize_of_no_cr h]

end Globus
