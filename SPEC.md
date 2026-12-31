# Globus Notation (GLN) — Specification v0.1

Status: normative for Sprint 0 realization (INT-0001). This document is the
durable home of the Globus file format; the Rust reference validator in this
repository implements exactly the semantics defined here.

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
