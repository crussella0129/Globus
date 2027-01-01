# Globus Notation (GLN) — Specification v0.2

Status: GLN v0.2 definition (INT-0002). This document is the
durable home of the Globus file format. **Part I (§1–§12) is the realized v0.1
profile (INT-0001)** — normative for files that declare no version, and the
semantics the Rust reference validator in this repository implements today.
**Part II (§13–§22) defines v0.2**, an additive revision: version-gated file
kinds (`.glob` / `.loc`), atomic loci with combination laws, evolution
parameters as declared types, and deterministic generation semantics. v0.1 files
remain valid unchanged; v0.2 features apply only to files that declare
`version=0.2` (Part II §19).

## 1. Scope and format rationale (AC2)

GLN v0.1 is a small hand-written line/block grammar for declaring a **Globus**:
a global object file that declares its identity, a space of typed entities
(loci, voids, edge kinds), nesting rules, typed edges between loci, and
declaration-only dynamics slots. The closed-world existence rule is normative:
**if it is not declared in the Globus file, it does not exist.**

Serialization decision (recorded in INT-0001 as stable intent): v0.1 uses this
bespoke grammar parsed by a pure-`std` Rust implementation. External formats
(TOML/YAML/JSON via parser crates) were rejected because they would drag
third-party dependencies into a project whose deliverable is the format's own
semantics; the supply chain stays trivial (zero crates, zero dev-dependencies).
If GLN expressiveness proves insufficient in later sprints, revisiting this
decision is an intent-level change, not a silent implementation drift.

Non-goals for v0.1 (INT-0001 boundaries): evaluation of dynamics or physical
parameters, bound-solving for integrals, cross-Globus resolution, relativistic
effect types, rendering. Reserved syntax exists where cheap (§9).

## 2. Lexical conventions

- One declaration per line; UTF-8; `\n` line endings.
- `#` starts a comment running to end of line. Blank lines are ignored.
- `NAME` := `[a-z][a-z0-9-]*` (kebab-case, ASCII).
- `NUMBER` := `-?[0-9]+(\.[0-9]+)?`.
- Whitespace separates tokens. Parenthesised descriptors (`(...)`) must be
  balanced within a single line.
- Every declaration carries a source span (line, column range) used by
  diagnostics; declaration order is preserved by the parser and is significant
  only for presentation — validation is order-independent after symbol
  collection.

## 3. Declaration reference

### 3.1 Globus identity

    globus <name>

Declares the name/identity of this Globus. **Exactly one** identity declaration
per file is required; zero or more-than-one is a violation of rule GLN-002.
The identity anchors the closed world: all entity references resolve against
declarations in this same file (§8).

### 3.2 Kinds and aspects — type-of-type classification

    kind <name>
    aspect <name>

Types are classified first by their **type of type** (a `kind`) and then by the
**aspect** of the Globus they describe. `kind` and `aspect` declarations
register names in those two classifications; they declare nothing about
instances themselves.

Every `locus` MUST carry exactly one `kind=<name>` field classifying it under a
declared kind (stratification requirement). Violations — a locus classified
under an undeclared kind, or a locus missing its kind classification — are rule
GLN-003. An optional `aspect=<name>` field, when present, must reference a
declared aspect: GLN-008. In v0.1 aspects are declarative metadata only (no
behaviour attaches to them).

### 3.3 Locus — the first always-declared type

    locus <name> kind=<kind> [aspect=<aspect>] [parent=<locus>]
                  [boundary=<void>] [integral=<descriptor>] [dynamics ...]

A **Locus** describes a definite or partially definite integration within or on
the Globus. Fields:

- `kind=` — required; see §3.2 (GLN-003).
- `aspect=` — optional; see §3.2 (GLN-008).
- `parent=<locus>` — optional containment link; the parent MUST resolve to a
  declared locus (GLN-001 otherwise) and the pair MUST satisfy the nesting
  rules (§5: GLN-004) and the containment graph MUST remain acyclic
  (GLN-005). A locus MAY NOT be its own parent.
- `boundary=<void>` — optional; references a declared void (§3.4), giving the
  locus a declared boundary. Unresolved references are GLN-001.
- `integral=<descriptor>` — optional; a balanced-parenthesis descriptor
  (e.g. `integral=sphere(r=6371, units=km)`). Integrals are **declared as
  data**: the parser stores the raw descriptor text; v0.1 never solves,
  evaluates, or renders them.
- `dynamics ...` — optional declaration-only dynamics slots (§7).

Loci form the local taxonomy of the Globus: fully-nested chains of loci linked
by `parent=` are the literal analog of categories containing members, governed
by §5.

### 3.4 Void / empty types

    void <name>

Declares an **empty (void) type**, useful for defining boundaries. A void
carries no integral content and participates in no containment; it exists in
the symbol table so that references (e.g. a locus `boundary=` field) resolve
under the closed-world rule, and so boundaries can be declared before any
content exists inside them.

### 3.5 Nesting rules

    nest rule <name> parent=<kind> child=<kind>

Declares a nesting rule: a containment pair `(p, c)` with `p.parent`-style link
`c parent=p` is legal **iff** at least one declared rule matches
`(p.kind, c.kind)` exactly. The rule name is citable in diagnostics. Nesting
rules say nothing about geometry — "fully nested"/enveloped semantics over
integrals are deferred beyond v0.1; v0.1 nesting operates purely on the
containment relation and kind classification.

### 3.6 Typed edges

    edgekind <name>
    edge <kind> from=<locus> to=<locus>

`edgekind` declares a map-topology connection kind (door, valley pass, hole to
descend, …). An `edge` connects two loci with a declared kind:

- both endpoints MUST resolve to declared **loci**; an endpoint that is
  unknown or resolves to any other entity kind (void, kind, …) is GLN-006;
- the edge kind MUST be declared: GLN-007.

Edges are directed as written (`from` → `to`). Edge sets form the traversal
topology of the Globus (e.g. room-by-room play spaces); v0.1 validates but does
not traverse them.

### 3.7 Comments and ordering

Comments (§2) carry no semantics. Declarations may appear in any order; the
validator collects all symbols first, then checks (deterministic diagnostic
order: source order of declarations, then graph-level checks).

## 4. Diagnostic contract

Every validation failure yields:

    Diagnostic { rule_id: "GLN-nnn", message: <human text>, span: <line, cols> }

The CLI prints every diagnostic to stderr as
`[GLN-nnn] message (line L:C-C)`. Exit codes (§10). Parse failures produce a
`ParseError` with line, column, and expected-token context instead of a rule
diagnostic.

## 5. Nesting semantics and taxonomies

Containment links (`parent=`) induce a forest over loci. A forest edge
(child → parent) is legal only when some declared `nest rule` matches the
pair's kinds. Loci connected by legal containment chains form **local
taxonomies**: the ancestor is the literal analog of the larger category. Any
cycle in the containment relation — including a locus naming itself as parent —
is rejected outright (GLN-005); recursive/self-nesting structures are a
future-version concern gated by nesting-rule extensions.

## 6. Closed-world existence rule (normative)

An identifier referenced by any declaration MUST be declared in the same file
(before or after the reference — order is irrelevant). Nothing else exists:
imports, external resolution, and implicit declarations are not part of v0.1.
Unresolved references are reported as GLN-001, except where a more specific
rule applies (kind → GLN-003, aspect → GLN-008, edge endpoint → GLN-006, edge
kind → GLN-007). Specificity wins; diagnostics never double-report the same
violation under two rules.

## 7. Dynamics — declaration-only slots

A locus MAY declare deterministic change behaviour:

    dynamics appears(at=<value>) disappears(at=<value>) change(<field>=<value>) ...

Actions are restricted to `appears`, `disappears`, `change` (any other action
word is a parse error). These action declarations appear **only as the trailing
`dynamics` field of a locus declaration** (§3.3); there is no free-standing
`dynamics` line. Arguments are `key=value` pairs whose values are NUMBER,
NAME, or the reserved parameter `proper-time`. The reserved parameter name
`proper-time` denotes the Globus proper-time parameter governing change;
v0.1 stores dynamics verbatim and **never evaluates them** — deterministic
appearance/disappearance/change is declarable now, computable later (INT-0001
boundaries). Borders that "rise and fall" over proper time are therefore
expressible in v0.1 files even though evaluation is deferred.

## 8. Symbol table and uniqueness

All declared names share one flat namespace per file (identity name included):
`kind`, `aspect`, `void`, `locus`, `nest rule`, and `edgekind` names MUST each
be unique, and no entity may shadow the identity name. A repeated declaration
of any name is GLN-011 (duplicate entity); repeated identity is GLN-002.

## 9. Reserved slots (v0.1 syntax, rejected semantics)

    crossref <target-globus> via=<locus>

Syntax for referencing another Globus File through a definite locus contained
within a higher-order Globus. **Resolution is out of scope for v0.1**: any use
of `crossref` is rejected with GLN-010 rather than silently accepted. The slot
exists so files written today keep forward-compatible shape.

## 10. Rule-ID registry and CLI contract

| Rule ID | Meaning |
|---------|---------|
| GLN-001 | Undeclared reference (general catch-all per §6 specificity order) |
| GLN-002 | Globus identity declaration count ≠ 1 |
| GLN-003 | Locus classified under undeclared kind, or missing kind classification |
| GLN-004 | Containment pair violates declared nesting rules |
| GLN-005 | Cyclic containment (including self-parentage) |
| GLN-006 | Edge endpoint does not resolve to a declared locus |
| GLN-007 | Edge topology kind not declared |
| GLN-008 | Aspect reference undeclared |
| GLN-009 | *Reserved — intentionally unused in v0.1* |
| GLN-010 | Cross-Globus reference used (resolution out of scope, §9) |
| GLN-011 | Duplicate declaration of an entity name |

CLI: `globus validate <file>`

- Valid file → exit **0**; stdout summary line:
  `checked <N> declarations, 0 diagnostics`.
- Validation diagnostics → exit **1**; every diagnostic printed to stderr.
- Parse error → exit **2**; `ParseError` (line, column, expected context)
  printed to stderr.

## 11. Worked micro-example

    # minimal valid fragment
    globus demo
    kind room
    kind passage
    aspect play
    void threshold
    locus hall kind=room aspect=play integral=box(w=4, d=6, h=3)
    locus crypt kind=room boundary=threshold dynamics appears(at=proper-time) change(sealed=true)
    edgekind door
    edge door from=hall to=crypt

## 12. Versioning

This document specifies v0.1. Future revisions extend additively (new rules,
new declaration kinds) or bump the major version on semantic change; the
identity line will gain an optional version field in a later revision. Deleting
generated substrate files remains the opt-out mechanism for tooling artifacts —
unrelated to this format spec.

---

# Part II — GLN v0.2

Part II is an **additive revision** of the notation, following §12's policy: it
extends the notation and gates every new semantic behind an explicit version
declaration. One compatibility rule governs the whole of Part II (stated
normatively in §19): a file that declares `version=0.2` on its identity line is
a **v0.2 file**, read under Part II; a file with no version declaration is a
**v0.1 file**, read under Part I exactly as before. No Part I declaration form
is invalidated (§14.5); Part I's rule registry (§10) remains normative for v0.1
files, and Part II's registry (§19) is normative for v0.2 files.

Part II chapters:

- §13 — file kinds and the Globus/Locus duality
- §14 — type strata
- §15 — atomic loci and combination laws
- §16 — evolution parameters
- §17 — composition and cross-Globus references
- §18 — determinism and generation semantics
- §19 — versioning, compatibility, and the v0.2 rule registry
- §20 — worked examples
- §21 — conformance checklist
- §22 — appendix: extension prior art

v0.2 rule IDs are `GLN-012`…`GLN-019`, registered in §19. Every chapter closes
with a *Design notes* block recording its rationale, the alternatives
considered, and its sources.

## 13. File kinds and the Globus/Locus duality

### 13.1 Two file kinds

GLN v0.2 separates two kinds of file:

| File kind | Declares | Role |
|-----------|----------|------|
| `.glob` — a **Globus** | Identity; the type space (sorts, kinds, aspects); rules (nesting rules, edge kinds, combination laws); declared evolution parameters; the hosting of its loci | The world's frame: what can exist, and how it behaves |
| `.loc` — a **Locus** | Exactly one atomic place (§15): a single integration declaration with its classification, relations, and dynamics | A playable map, or knowledge about one place |

A `.glob` file MAY also carry locus declarations inline (the v0.1 form; see
§19 for compatibility). A `.loc` file carries exactly one atomic locus and is
valid **only under exactly one globus**: its declarations are meaningful only
relative to the type space that globus declares. A `.loc` names its frame with a
`frame <globus>` declaration; binding rules and their violations are §17.

### 13.2 The duality

Globus and Locus are distinct kinds of thing, related by a two-directional but
asymmetric correspondence:

- **Whole → parts (projection).** A globus's declared type space and rules
  determine what its loci may be: classification, combination law, parameter
  references, and edge kinds are all decided by the globus. This direction is
  total and checkable: every locus is projected from its globus's declarations.
- **Parts → whole (gluing).** A consistent set of loci, presented *with* their
  globus, is equivalent to that globus. This equivalence is conditional and
  non-invertible: it holds under the declared consistency conditions (nesting
  rules, combination laws, binding; §17) and only when the frame is given.

### 13.3 The asymmetry, stated normatively (Tarski compatibility)

Even though the sum of all loci *is* a valid equivalency to the globus **when
presented with it**, a globus is **not derivable** from its loci alone with
certainty: the type space is a frame that the loci merely satisfy, and
indefinite ranges or discontinuities of the world need not be found by the
accessible network of loci. Concretely:

- the same set of loci can satisfy different globi — the frame is not unique;
- a world may contain declared structure — boundaries, ranges, parameters —
  that no locus evidences;
- therefore tooling MUST treat the globus file as the frame's source of truth,
  and MUST NOT attempt to reconstruct the frame from loci alone.

This is v0.2's restatement of the README's Tarski-compatibility remark (owner
refinement, commit `f665e62`). It is a statement about *derivability*, not a
completeness claim: it asserts nothing about the notation beyond the
satisfaction/derivation asymmetry stated here.

### 13.4 Closed world, per composition

The closed-world rule of §6 applies per composition: for a v0.2 world, the
declared universe is the globus's type space plus the union of its hosted loci
(inline and `.loc`-bound). "If it is not declared, it does not exist" checks
against that composition; each v0.2 rule states its own scope where it is
defined.

### Design notes
- **Rationale:** the README's refined Locus paragraph (`f665e62`) states a
  duality the v0.1 single-file model did not capture. Splitting file kinds makes
  "the Globus describes the Locus type" a concrete, checkable interface
  (duality-survey D1), and the asymmetry clause keeps the frame's authority
  explicit while remaining a conservative restatement of the owner's prose (D2).
- **Alternatives:** a single file kind with a mode flag (rejected: file kinds
  are structural, not flags — a `.loc`'s declarations are a different class);
  a separate normative document per kind (rejected: §12 designates one evolving
  document).
- **Sources:** `docs/sprints/s1/sprint-research/duality-survey.md` §§1, 4, 7,
  D1–D2; README at `f665e62`.

## 14. Type strata

### 14.1 Sorts — the built-in strata

Every declaration in GLN has a **sort**: the built-in class of thing it is.
Sorts are not declared; they are the notation's fixed vocabulary, and their
names are reserved. The v0.2 sorts are:

| Sort | Declaration form | Introduces |
|------|------------------|-----------|
| `globus` | `globus <name> [version=<v>]` | the frame itself (exactly one identity per `.glob`) |
| `kind` | `kind <name> [combine=<law>]` | a class of loci (§14.2, §15.2) |
| `aspect` | `aspect <name>` | a descriptive dimension (§14.3) |
| `parameter` | `param <name>` | an evolution parameter (§16) |
| `void` | `void <name>` | an empty type (§3.4 lineage) |
| `rule` | `nest rule …`, `edgekind …`, `edge …` | structural rules (§3.5, §3.6 lineage) |
| `locus` | `locus <name> …` | an integration (§3.3 lineage) |
| `host` | `host path=<path> [id=…]` | composition (§17) |
| `crossref` | `crossref <globus> via=<locus>` | higher-order reference (§17) |

### 14.2 Kinds

A **kind** is a declared class of loci — the first classification of every
locus declaration, and the stratum that carries a **combination law**
(§15.2) stating how loci of the kind compose. Every locus carries exactly one
kind; multiple classification is not legal.

### 14.3 Aspects

An **aspect** is a declared descriptive dimension of the globus (geography,
play, physics, …). Aspects are optional per locus: zero or one aspect is legal,
and an aspect reference, when present, must resolve to a declared aspect.

### 14.4 Classification and disjointness rules

Restating the README's core claim precisely — types are *defined first by their
type of type, then by the aspect they describe* — v0.2 states:

1. **Classification.** Every locus is classified under exactly one declared
   kind (GLN-003 lineage, unchanged).
2. **Aspect resolution.** An aspect field, when present, references a declared
   aspect (GLN-008 lineage, unchanged).
3. **Disjointness.** The strata are disjoint: every declared name belongs to
   exactly one sort, and one name cannot serve two strata — for example, being
   both a kind and an aspect. The v0.1 flat-namespace rule (GLN-011 lineage) is
   preserved per composition, and declaring a kind, aspect, parameter, or void
   whose name equals a reserved sort name is also GLN-011.
4. **Placement.** Each declaration form is legal only in its file kind: the
   type-space declarations (`kind`, `aspect`, `param`, `void`, `nest rule`,
   `edgekind`, `edge`, `host`, `crossref`) belong to the `.glob`; a `.loc`
   carries its locus declaration plus an optional `frame`. Placement
   violations are GLN-019.
5. **Closed world per stratum.** Every stratum's references resolve against the
   composition (§13.4); nothing undeclared exists (§6).

### 14.5 Strict refinement

v0.2 is a strict refinement of v0.1: every v0.1 declaration form remains valid
for v0.2 files, with the same spelling and the same meanings — no form is
invalidated. v0.2 adds optional fields (`version=`, `combine=`), the `frame`
and `host` declarations, and the `.loc` file kind. v0.1 files remain governed
by Part I (§19).

### Design notes
- **Rationale:** the README's "type of type, then aspect" was two strata in
  v0.1 (kind, aspect) with no name for the built-in layer; v0.2 adds the
  *sort* stratum so classification is well-founded (a kind is itself classified
  — by its sort — rather than being a "type of type of a type"), and it states
  disjointness via the flat-namespace property v0.1 already enforced.
- **Alternatives:** full dependent-type universes (rejected — INT-0001
  alternatives; the small stratified lattice is sufficient, duality-survey D3);
  separate namespaces per stratum (rejected — it would break the v0.1
  uniqueness property and buys nothing at this scale).
- **Sources:** `duality-survey.md` D3; INT-0001 research (stratified
  dependent-type universes; context-indexed part-of relations); README
  ("defined first by their type of type, and then by what aspect of the Globus
  they describe").

## 15. Atomic loci and combination laws

### 15.1 Atomic loci

A **locus** is a single integration declaration (§3.3 lineage): exactly one
`integral=<descriptor>` describing the place, together with its classification
(kind, optional aspect; §14), its relations (`parent=`, `boundary=`, edges),
and its dynamics guards (§16). A locus is **atomic**: no declaration nests
inside another — structure is carried by relations, not by file nesting or
sub-declarations. A `.loc` file carries exactly one atomic locus (§13.1); a
`.glob` may carry any number inline.

A locus denotes a **region**: the integration its integral descriptor
describes, over the frame its globus declares. Containment (`parent=`, §5),
boundary (`boundary=`), and connection (edges, §3.6) are *relations between*
loci. They are not composition; composition is the operation the locus's kind
declares.

### 15.2 Combination laws

Every kind has a **combination law** stating how loci of that kind combine into
a combined region:

    kind <name> combine=<law>

The law is declared explicitly, or defaults to `disjoint-union` when the field
is omitted — the default keeps every v0.1 declaration form valid (§14.5). The
closed set of laws is:

| Law | Combining operands *a*, *b* | Legality condition |
|-----|------------------------------|--------------------|
| `disjoint-union` | region = *a* ∪ *b* | *a* and *b* are disjoint; overlap is GLN-015 |
| `additive-measure` | region = *a* ∪ *b*; the combined measure is the sum of the operands' `measure=` values | each operand's integral payload carries a `measure=<name>` key; missing or mismatched keys are GLN-015 |
| `topological-join` | region = *a* ∪ *b*; edges and boundary links of both operands apply to the combined region | — |
| `sequence` | ordered concatenation *a* ⧺ *b* joined at a declared boundary | operands are ordered; non-commutative |

**Measure keys.** Integral payloads are otherwise opaque raw text (§18.1);
`measure=` is the single payload key v0.2 tools read. Combining under
`additive-measure` sums the operands' values for one shared `<name>`; an
operand whose payload lacks a `measure=` key, or whose key names a different
quantity, is GLN-015.

### 15.3 Composition

Composition applies wherever a set of same-kind loci is assembled as one
region — hosting (§17) is its surface in files; the law gives the operation its
meaning. Composition is:

- **deterministic** — the result is a function of the operands (§18);
- **order-independent** for the commutative laws (`disjoint-union`,
  `additive-measure`, `topological-join`); `sequence` is order-sensitive by
  definition;
- **checked** — a combination that violates its law's legality condition is
  GLN-015.

### 15.4 Not in scope

Combination does not evaluate integrals into geometry, does not render, and
does not resolve bounds. v0.2 defines the *algebra* of composition, not its
execution (deferred; §18.4, INT-0003).

### Design notes
- **Rationale:** atomic loci plus per-kind laws make "combine two places" a
  defined, checkable operation and give content to the owner's "vec and add":
  the law *is* the kind's algebra. Flat atomic granularity loses no semantics
  (duality-survey §8): structure lives in relations, and names are labels.
- **Alternatives:** implicit addition for every kind (rejected — undefined for
  non-measure kinds); composition carried by hierarchical files (rejected —
  relations preserve meaning and enable content-addressed dedup); an open law
  set (rejected — a closed set keeps conformance and determinism checkable;
  extension is a versioned change).
- **Sources:** `duality-survey.md` §8, D4–D5; README ("loci, dimensions,
  parameters, fields ... mathematical rules and bounds"); owner decisions
  recorded in the Sprint 1 research report §5.

## 16. Evolution parameters

### 16.1 Declared dimensions

An **evolution parameter** is a declared dimension of a globus along which its
declarations may vary:

    param <name>

A globus declares zero, one, or many parameters. A world declaring none is
static — nothing in it varies; a world declaring several varies jointly over
their product. A parameter is characterized only by its declaration: apart from
the convention below, no name is special and no parameter exists without being
declared.

The name `proper-time` is the notation's **conventional** name for a time-like
parameter. It is a convention, not a reserved word: any declared name is an
evolution parameter, and the conventional name is read as the conventional
time-like parameter in every v0.2 file — with or without declaration (Part I
§7 compatibility). A file MAY declare `param proper-time` explicitly (asserting
the conventional reading); the convention applies whether or not it is
declared.

### 16.2 Parameter references in guards

Dynamics declarations (§7 lineage) attach to a locus and describe deterministic
change:

    dynamics appears(at=<value>) disappears(at=<value>) change(<field>=<value>) ...

In v0.2 files, a `<value>` may be a parameter reference, marked explicitly:

    at=@proper-time          # reference: must resolve to a declared parameter
    at=@climate-index        # (except the conventional name; §16.1)

Every `@`-marked value MUST resolve to a declared evolution parameter of the
locus's globus; an unresolved reference is GLN-016. The conventional name
`proper-time` may also appear unmarked (Part I spelling) and keeps its
conventional reading. Any other unmarked NAME value is a literal label, exactly
as in Part I — no v0.1 declaration form changes meaning (§14.5). The action
words remain `appears`, `disappears`, `change`.

### 16.3 Multi-parameter guards

A locus MAY carry guards over several parameters. Guard semantics are
**conjunctive**: a declared change occurs exactly at the parameter assignments
satisfying every condition of its declaration — e.g.

    dynamics change(border=@climate-index) appears(at=@proper-time)

denotes a change that applies when the climate index and the conventional time
assignments satisfy the guard. The guard is a deterministic predicate over the
declared parameter tuple (§18.4).

### 16.4 Evaluation deferred

v0.2 specifies *when* declared changes occur — as pure functions of the
parameter tuple — but does not execute them: evaluation, simulation, and
replay tooling are deferred (INT-0003). Declarations remain checkable in the
meantime: parameter references, guard well-formedness, and the parameter tuple
itself are validated (§21).

### Design notes
- **Rationale:** v0.1 fixed a single reserved `proper-time`; the owner's
  reframing makes a time-like dimension one *option* among possible evolution
  dimensions, with determinism as the system-level property that survives any
  choice, and several dimensions composable. Temporal type theory (behavior
  over a declared base dimension) grounds the reading; the `@` marker makes
  references checkable without changing any v0.1 form's meaning.
- **Alternatives:** keeping `proper-time` reserved (rejected — privileges one
  dimension and contradicts declared-evolution); a fixed enumeration of
  parameter kinds (rejected — declared names suffice at this scale; typing
  parameters is a possible later refinement); implicit references without a
  marker (rejected — uncheckable: labels and references would be
  indistinguishable, so GLN-016 could never fire).
- **Sources:** `duality-survey.md` §5, D6; Temporal Type Theory (Schultz &
  Spivak); README ("all of which happen according to the parameter of
  '(proper) time'"); owner reframing recorded in the Sprint 1 research report
  §5.

## 17. Composition and cross-Globus references

### 17.1 Hosting and binding

A `.glob` **hosts** its loci — inline (the Part I form) or by referencing
`.loc` files:

    host path=<path> [id=<content-id>]

- `path=` names a `.loc` file relative to the hosting `.glob`'s directory
  (a raw token; no whitespace). A hosted file is read as part of the
  composition.
- `id=` is optional; when present, the hosted file's content identity (§18.2)
  MUST match — a mismatch is GLN-018.

**Cross-platform path rules (normative).** `path=` values use `/` path
separators (never `\` backslash separators), are relative POSIX-style paths
with no `..` parent traversal segments, and must not collide with another
`host` path in the same globus up to ASCII case: case-colliding host paths are
GLN-014 duplicate/colliding binding violations. Repository fixture paths
(`examples/`, `tests/fixtures/`) avoid Windows-reserved device names (`CON`,
`PRN`, `AUX`, `NUL`, `COM1`–`COM9`, `LPT1`–`LPT9`).

A `.loc` declares its frame on its first line:

    frame <globus-name>

**Binding.** A `.loc` is valid only under exactly one globus (§13.1): the
globus whose identity matches its `frame` declaration. Violations:

- **GLN-013** — binding violation: the frame declaration is missing, names no
  globus in the composition, or does not match the hosting globus's identity
  (a `.loc` validated without a resolvable hosting globus is this same rule).
- **GLN-014** — duplicate entity identity across composed files: a name declared
  more than once across the globus and its hosted loci, or two `host` paths in
  the same globus differing only by ASCII case (cross-platform path rules above).

### 17.2 Cross-Globus references

    crossref <globus> via=<locus>

A **cross-Globus reference** declares that the world refers to another
Globus — the README's "reference spaces to other Globus Files (via a definite
locus contained within a higher order Globus)". It is legal only in a `.glob`
(§14.4 item 4) and requires:

- **Anchor.** `via=` MUST name a locus declared in the referring globus — the
  *definite locus* through which the reference is made.
- **No self-reference.** A globus MUST NOT reference itself.
- **Acyclicity.** The globus-reference graph MUST be acyclic.

All three structural violations are **GLN-017** ("crossref structure").

### 17.3 Resolution deferred

v0.2 specifies cross-Globus *structure* and validates it; resolving or loading
the referenced globus — mapping the target's type space into the anchor
locus's context — is deferred to the implementation (INT-0003). A v0.2
validator MUST validate the three structural conditions above, and MUST NOT
silently resolve, import, or reject the target as if unresolved.

### 17.4 Composition and the closed world

The declared universe of a world is: the globus's type space ∪ inline loci ∪
bound loci (§13.4). Unresolved references anywhere in that composition are
GLN-001 (§6) unless a more specific v0.2 rule applies (GLN-013–GLN-019).

### Design notes
- **Rationale:** composition becomes file-level — a glob hosts, a loc binds by
  identity — which is the fractal seam v0.1 could not represent inside one
  file (duality-survey §8). `crossref` is promoted from v0.1's
  reserved-and-rejected slot to a structured, checkable declaration, preserving
  the README's anchor mechanism.
- **Alternatives:** cross-file resolution in v0.2 (rejected — loading
  semantics deserve implementation experience; INT-0003 owns them); binding
  by content hash only, no paths (rejected for v0.2 — hashing is defined
  (§18.2) and `id=` pinning is offered, but paths keep files usable without
  tooling); allowing crossrefs from `.loc` files (rejected — references belong
  to the frame's type space).
- **Sources:** `duality-survey.md` D7; README ("reference spaces to other
  Globus Files (via a definite locus contained within a higher order
  Globus)"); v0.1 §9 (reserved slot).

## 18. Determinism and generation semantics

Determinism in v0.2 is a **metaproperty**, not a feature list: it must hold for
whatever evolution space a world declares — zero, one, or many parameters — and
it is secured by four pieces: canonical form, content identity, deterministic
resolution/composition/diagnostics, and a stated generation denotation.

### 18.1 Canonical form

A v0.2 file's *meaning* is independent of presentation: canonical identity is
invariant under declaration order, comments, formatting, and CRLF/LF line-ending normalization.
For identity purposes a **canonical form** is defined:

- **Sort label.** Each declaration has a sort label `sortLabel`: `name` for
  `globus` (`identity`), `kind`, `aspect`, `param`, `void`, `nest rule` (`nestRule`),
  `edgekind` (`edgeKind`), and `locus`; edge kind `<kind>` for `edge`; `path=`
  value for `host`; and target globus name for `crossref`.
- **Sort order.** In a `.glob`, declarations are ordered by the tuple
  `(sort rank per §14.1, sortLabel UTF-8 bytes, full canonical declaration line UTF-8 bytes)`
  compared lexicographically with byte-lexicographic comparison on each byte
  component. Because the full canonical line is the final component, no two
  distinct canonical declaration lines tie on the full sort key, so sorting is
  a total order on canonical lines and is permutation-invariant.
- **`.loc` placement of `frame`.** A `.loc` canonical form consists of its
  `frame <globus>` line as fixed first line followed by its single `locus`
  canonical line (`frame` is not assigned a §14.1 sort-table position). A `.glob`
  canonical form is its declarations sorted by the tuple above.
- **Canonical field order and defaults.** Each declaration renders one line in
  fixed canonical field order per form, omitting absent optional fields except
  where a default is materialized:
  - `globus`: `globus <name>` followed by ` version=<v>` when present;
  - `kind`: `kind <name> combine=<law>` — `combine=` is always rendered
    explicitly, with omitted `combine=` materialized as `combine=disjoint-union`
    (the §15.2 default);
  - `aspect`, `param`, `void`, `edgekind`: `<keyword> <name>`;
  - `nest rule`: `nest rule <name> parent=<pk> child=<ck>`;
  - `edge`: `edge <kind> from=<from> to=<to>`;
  - `locus`: `locus <name>` followed by present fields in order `kind=`,
    `aspect=`, `parent=`, `boundary=`, `integral=` omitting absent options, then
    `dynamics` when non-empty;
  - `host`: `host path=<path>` followed by optional ` id=<pin>`;
  - `crossref`: `crossref <target> via=<via>`;
  - `frame` (in `.loc`): `frame <globus>` on the fixed first line.
- **Dynamics canonicalization.** Within each `dynamics` action, `key=value`
  argument items are sorted by UTF-8 byte order and joined with `,`; action
  items are rendered in parenthesized form `action(arg1,arg2)` (or `action()`
  when empty) and sorted by their canonical action rendering UTF-8 byte order,
  joined with a single space, preceded by ` dynamics `.
- **Bytes and line endings.** Canonical bytes are UTF-8 without BOM, whitespace
  is single-spaced, lines are joined by `\n` (`0x0A`, no extra trailing newline),
  and comments are removed. Descriptor payloads (`integral=`, `id=`, paths) are
  preserved verbatim as raw text — with one defined exception: the `measure=`
  key (§15.2) is the single payload spelling tools read.

Canonical form is a normalization of the parsed declaration tree — not a
reformatting pass over the source — so two files carrying the same declarations
in different orders normalize to identical bytes.

### 18.2 Content identity

The **content identity** of a v0.2 file is the SHA-256 digest (FIPS 180-4) of
its canonical form encoded as UTF-8, written:

    sha256:<lowercase-hex>

Content identity is the format's naming mechanism: references may pin it
(`host path=… id=sha256:…`, §17.1), and a pinned reference whose target does
not match is GLN-018. Pinning composes merkle-style: a world that pins all its
hosts has a composite identity covering the composition; unpinned hosts leave
identity file-local. Content identity is invariant under declaration order, comments, formatting, and CRLF/LF line-ending normalization.
Changing declaration content bytes — including renaming a declared name —
changes canonical bytes and therefore changes content identity; identities
are not renaming-invariant. Content-addressed `id=` pins bind content bytes
rather than host file paths ("names are labels" describes external pins, not
immunity of content bytes to name edits).

### 18.3 Deterministic resolution, composition, diagnostics

- **Resolution is total:** every reference resolves or is a reported violation;
  ambiguity is never resolved silently (§6 specificity order applies to v0.2
  rule IDs unchanged).
- **Composition is deterministic:** combining loci under a kind's combination
  law (§15) yields a unique result; commutative laws are order-independent by
  §15.3.
- **Diagnostics are stable:** emitted in declaration source order first and
  graph-level checks after — extending v0.1 §3.7 to compositions, where files
  are processed in a canonical order (the glob first, then its hosts in
  canonical host order), so the same world always yields the same diagnostics
  in the same order.

### 18.4 Generation semantics

Every valid v0.2 world denotes a **deterministic generator**: for every
assignment of its declared evolution parameters (§16), the world's declared
content — regions, relations, dynamics — is a pure function of the world
itself. The same world and the same parameter assignment produce the same
result under replay; no wall-clock, entropy, or environment input may
influence it. This holds for every evolution space a world declares, including
none (a static world is the trivial generator).

v0.2 specifies this denotation; it does not execute it. Evaluation, simulation,
and replay tooling are deferred (INT-0003); v0.2 tooling validates the
declarations that make the denotation well-defined (§21).

### Design notes
- **Rationale:** determinism as a metaproperty is the owner's reframing
  generalized: declared parameters choose the evolution space; determinism is
  what survives every choice. Canonical form + content identity make names
  labels (Unison); total resolution and stable diagnostics extend v0.1's proven
  pattern; generation purity is lockstep discipline stated declaratively.
- **Alternatives:** order-sensitive identity (rejected — identical declarations
  must be identical); non-cryptographic hashing (rejected — collision
  resistance is cheap and tamper-evidence is wanted for pinning); external
  crypto crates (rejected — stdlib-only project; SHA-256 is implementable in
  pure Rust, per the research report).
- **Sources:** `duality-survey.md` §§9, D8–D9; Unison (content-addressed
  identity); deterministic lockstep practice; v0.1 §3.7 (diagnostic order).

## 19. Versioning, compatibility, and the v0.2 rule registry

### 19.1 Version declaration

    globus <name> version=<v>

The identity declaration (§3.1 lineage) gains an optional `version=` field. Its
value is a v0.1-NUMBER token (`0.2` parses under Part I lexical rules):

- **absent** — the file is a **v0.1 file**; Part I governs it, unchanged;
- `version=0.2` — the file is a **v0.2 file**; Part II governs it;
- any other or malformed value, a repeated `version=` field, or a version
  field on any non-identity declaration — **GLN-012**.

This implements Part I §12's anticipation that "the identity line will gain an
optional version field in a later revision".

### 19.2 Compatibility

- v0.1 files remain valid, unchanged, and are read under Part I (§14.5).
- v0.2 features apply only to v0.2 files — every Part II semantic is
  version-gated.
- Tooling MUST NOT silently ignore a version declaration it does not implement:
  it must report the version and refuse the file, rather than applying its own
  semantics to it. (The in-repo v0.1 validator refuses v0.2 files at parse
  time — the version field is not Part I syntax — which is refusal, not silent
  acceptance; INT-0003 implements the v0.2 reading.)

### 19.3 The v0.2 rule registry

| Rule ID | Meaning (v0.2 files) |
|---------|----------------------|
| GLN-012 | Invalid or conflicting version declaration (§19.1) |
| GLN-013 | Binding violation: a `.loc`'s frame is missing, unknown, or mismatched (§17.1) |
| GLN-014 | Duplicate entity identity across composed files (§17.1) |
| GLN-015 | Combination-law violation (§15.2) |
| GLN-016 | Unresolved evolution-parameter reference (§16.2) |
| GLN-017 | crossref structure violation: anchor, self-reference, or acyclicity (§17.2) |
| GLN-018 | Content-identity mismatch against a pinned `id=` (§18.2) |
| GLN-019 | File-kind placement violation (§14.4 item 4) |

Part I's registry (§10, GLN-001–GLN-011) is unchanged and remains normative for
v0.1 files; it also continues to apply to v0.2 files wherever Part II does not
define a more specific rule (§6 specificity order).

### 19.4 Versioning policy onward

Future revisions extend additively — new rules, new declaration kinds, new
laws — or bump the major version on semantic change, per §12's policy. A
revision that adds rules beyond GLN-019 allocates the next free IDs; existing
IDs are never renumbered or reused.

### Design notes
- **Rationale:** §12 anticipated the version field; two file kinds and
  version-gated semantics make it load-bearing now. A closed, uniquely
  allocated registry keeps diagnostics citable and conformance checkable
  (§21), and refusing unknown versions avoids the silent-wrong-answer mode the
  closed-world ethos rejects.
- **Alternatives:** full semantic versioning with minor gates (rejected — one
  explicit version dimension suffices; `0.2` is the notation's second
  definition); per-file-kind version fields (rejected — one identity, one
  version); one flat renumbered registry (rejected — Part I's IDs are pinned
  and externally citable).
- **Sources:** Part I §12 (version-field anticipation); `duality-survey.md`
  D8–D9; Sprint 1 build plan (registry set GLN-012–GLN-019).

## 20. Worked examples

The sketches below are written in GLN v0.2 and are deliberately small; they are
normative illustrations — every construct used here is defined in §§13–19 with
the same spelling. The repository's `examples/` directory holds v0.1 files;
these v0.2 sketches are inline, and INT-0003 is expected to turn them into
executable test inputs.

### 20.1 Earth — projection and binding

`earth.glob` — the frame:

    globus earth version=0.2

    kind globe   combine=topological-join
    kind ocean   combine=additive-measure
    kind nation  combine=disjoint-union
    kind city    combine=disjoint-union

    aspect geography
    aspect sovereignty

    param proper-time

    nest rule globe-holds-nation parent=globe child=nation
    nest rule nation-holds-city  parent=nation child=city

    host path=loci/eurasia.loc
    host path=loci/pacific.loc

    locus terraqueous-globe kind=globe aspect=geography integral=sphere(radius=6371km)

`loci/eurasia.loc` — one atomic place:

    frame earth
    locus eurasia kind=nation aspect=sovereignty integral=coordinate-patch(lat=-10..81, lon=-10..180) dynamics change(border=@proper-time)

`loci/pacific.loc`:

    frame earth
    locus pacific kind=ocean aspect=geography integral=basin(surface=ellipsoid, depth-max=10994m, measure=area) dynamics change(extent=@proper-time)

Notes: `ocean` is `additive-measure`, so combining ocean basins sums the
operands' `measure=` values for one shared quantity (§15.2) — an operand
without the key, or with a different quantity name, would be GLN-015.
`nation` is `disjoint-union`, so nations must be pairwise disjoint to combine.
The loci bind to the frame by `frame earth` (§17.1); the sum of the loci is
equivalent to the world as presented (§13.2), while the frame — kinds, laws,
parameters — is not derivable from the loci alone (§13.3).

### 20.2 Dungeon — composition with multi-parameter evolution

`underdark.glob` — the frame:

    globus underdark version=0.2

    kind room   combine=topological-join
    kind shrine combine=disjoint-union

    aspect play
    aspect hazard

    param proper-time
    param torch-fuel
    param flood-level

    edgekind door
    edgekind descent

    nest rule shrine-in-room parent=room child=shrine

    host path=rooms/great-hall.loc
    host path=rooms/flooded-gallery.loc
    host path=rooms/shrine.loc

    edge door from=great-hall to=moradin-shrine

`rooms/great-hall.loc`:

    frame underdark
    locus great-hall kind=room aspect=play integral=hall(vaulted=ceiling, w=40ft, d=60ft, h=20ft) dynamics change(water-level=@flood-level)

`rooms/flooded-gallery.loc`:

    frame underdark
    locus flooded-gallery kind=room aspect=hazard integral=gallery(length=120ft, water-depth=variable) dynamics change(water-level=@flood-level) appears(at=@proper-time)

`rooms/shrine.loc`:

    frame underdark
    locus moradin-shrine kind=shrine aspect=play integral=alcove(niche=statue) dynamics disappears(at=@torch-fuel) change(glow=@torch-fuel)

Notes: three declared evolution parameters, all referenced with `@` markers
(§16.2), several of them conjunctively on one locus (`appears` over time and
`change` over flood level). The `edge door` in the globus resolves against the
composed universe (§13.4) — its endpoints are loci hosted from other files.
Host pinning (`host … id=sha256:…`, §17.1) is available but omitted here for
readability; a pinned world is replay-stable by identity (§18.2).

### 20.3 Notes on the sketches

- Both sketches separate frame (`.glob`) from places (`.loc`) exactly as §13
  requires; neither uses any construct outside §§13–19.
- Combination laws appear in both (`topological-join`, `additive-measure`,
  `disjoint-union`); `sequence` is defined but not illustrated — an ordered
  traversal is its intended use.
- The v0.1 files in `examples/` remain valid v0.1 files and are untouched
  pending INT-0003.

### Design notes
- **Rationale:** the README's two scenarios are re-expressed in v0.2 so the
  duality, combination laws, binding, and multi-parameter guards are shown
  together and remain checkable by inspection until INT-0003 makes them
  executable.
- **Alternatives:** new files under `examples/` (rejected for this sprint —
  the v0.1 suite scans that directory; spec-only scope); a single example
  (rejected — the duality needs both a projection-flavored and a
  composition-flavored case).
- **Sources:** README worked scenarios (Earth, DnD); `duality-survey.md` §8;
  Sprint 1 build plan T-109.

## 21. Conformance checklist

A v0.2 tool is **conformant** when it exhibits all of the following observable
behaviors. This checklist is the test inventory for the INT-0003 implementation:
each item names its normative source and its observable outcome.

| # | Behavior (accept / reject) | Rule(s) | Source |
|---|---------------------------|---------|--------|
| C1 | **Versioning.** Accept `version=0.2` files as v0.2 and unversioned files as v0.1; reject malformed, repeated, or misplaced version fields. | GLN-012 | §19.1 |
| C2 | **File-kind placement.** Accept type-space declarations only in `.glob`; accept `frame` plus exactly one locus in `.loc`; reject misplaced declarations. | GLN-019 | §14.4 item 4 |
| C3 | **Binding.** Accept a `.loc` whose `frame` matches its hosting globus and resolve names across the composition; reject missing, unknown, or mismatched frames, and duplicate names across composed files. | GLN-013, GLN-014 | §17.1 |
| C4 | **Combination laws.** Accept the closed law set and the `disjoint-union` default; reject law violations (overlap under `disjoint-union`; missing or mismatched `measure=` keys under `additive-measure`). | GLN-015 | §15.2–15.3 |
| C5 | **Evolution parameters.** Accept declared parameters plus the conventional `proper-time`, with conjunctive guards; reject unresolved `@`-references. | GLN-016 | §16.1–16.2 |
| C6 | **Crossref structure.** Accept a crossref with a valid anchor and an acyclic reference graph; reject missing/invalid anchors, self-reference, and cycles. | GLN-017 | §17.2 |
| C7 | **Content identity.** Compute canonical form and its SHA-256 identity; identical declarations in different orders yield identical identities; reject a pinned `id=` mismatch. | GLN-018 | §18.1–18.2 |
| C8 | **Determinism.** Emit diagnostics in the stable order of §18.3 and resolve totally — no silent ambiguity resolution; anything unresolved is reported, never guessed. | GLN-001 (unresolved references, §6) | §18.3, §6 |
| C9 | **v0.1 preserved.** Files without a version declaration validate exactly as under Part I — the Sprint 0 suite stays green. | GLN-001…GLN-011 | §19.2 |

### Design notes
- **Rationale:** the checklist turns the definition into an implementation
  oracle: every row is observable as accept/reject with a citable rule ID, so
  INT-0003's test plan can consume it directly and no v0.2 claim stays
  unfalsifiable once implementation begins.
- **Alternatives:** a prose list without rule IDs (rejected — not traceable or
  testable); folding the items into their chapters (rejected — one checklist is
  easier to consume and audit); executable checks now (out of scope — spec-only
  sprint; INT-0003 owns execution).
- **Sources:** Sprint 1 build plan T-110;
  [INT-0003](../../intents/INT-0003-gln-v0-2-implementation.md); §19.3
  registry.

## 22. Appendix: extension prior art

Context for the file extensions, condensed from the Sprint 1 artifact
`extension-prior-art.md` (full survey and links there).

**`.glob` incumbents.** Coq emits machine-generated *globalization data*
(`.glob`) alongside compiled modules — proof-toolchain metadata, never
hand-authored. Urbit distributes client bundles (HTML/JS/CSS) as a single
`.glob` archive. "Glob" is also general programming vocabulary for wildcard
pattern matching. Neither incumbent is a hand-authored text format in this
problem domain.

**`.loc` incumbents.** GPS tooling uses `.loc` for waypoint data (TopoGrafix
lineage; superseded by GPX) — a friendly association for a format about
places. Several game engines and toolsets use `.loc` for localization string
tables. Neither conflicts semantically.

**Decision.** Keep `.glob` and `.loc` (Sprint 1 decision D10): no dominant
consumer format is displaced, the incumbents live in unrelated domains, and
both names carry the right semantics (global object; place). Globus files are
self-describing from their first line. Rejected alternatives:

- `.globus` / `.loci` — unambiguous but longer; kept as a fallback should a
  future namespace conflict ever matter;
- `.glb` — collides worse (glTF Binary, a widely used 3D asset format);
- `.gln` — conflates the format with the notation's own name.

### Design notes
- **Rationale:** the owner asked for a collision check before the names
  harden; recording the survey in the spec makes the choice auditable and
  revisitable.
- **Alternatives:** renaming now (rejected — no advantage found); deferring the
  survey (rejected — the names already appear throughout Part II).
- **Sources:** `docs/sprints/s1/sprint-research/extension-prior-art.md`;
  Sprint 1 research report §3.
