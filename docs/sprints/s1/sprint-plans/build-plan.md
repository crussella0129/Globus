Finalized - DO NOT EDIT

# Sprint 1 Build Plan

## Intents

- [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) — state: planned; acceptance criteria covered: AC1 Part II chapters (T-102–T-111), AC2 decision traceability via `Design notes` blocks (T-102–T-112), AC3 worked examples incl. multi-parameter world (T-109), AC4 extension prior art appendix (T-111), AC5 version gating + rule-registry extension (T-108), AC6 conformance checklist (T-110). All six covered; none weakened.
- [INT-0003](../../../intents/INT-0003-gln-v0-2-implementation.md) — state: proposed (NOT advanced this sprint); referenced by T-110's checklist and the test plan's E2E unlocking rationale.

Sprint scope (owner-ratified): **research + spec only**. No `src/`, `tests/`, `examples/`,
or workflow changes. SPEC.md evolves **additively**: Part I (§1–§12, the realized v0.1
profile) is preserved (it is pinned by `tests/spec_conformance.rs`); Part II (§13–§22)
defines v0.2. v0.2 rule IDs GLN-012..GLN-019 extend the registry without renumbering.

## Schema Tree

- Sprint Goal
  - Part II scaffolding and the duality
    - T-102: Status header rework + Part II preamble + §13 file kinds and the Globus/Locus duality
  - Type-system chapters
    - T-103: §14 type strata (sorts → kinds → aspects)
    - T-104: §15 atomic loci and combination laws
    - T-105: §16 evolution parameters
    - T-106: §17 composition and cross-Globus references
    - T-107: §18 determinism and generation semantics
    - T-108: §19 versioning, compatibility, and the v0.2 rule registry
  - Evidence and closing matter
    - T-109: §20 worked examples (Earth, dungeon, multi-parameter world)
    - T-110: §21 conformance checklist (INT-0003's test oracle)
    - T-111: §22 appendix — extension prior art
  - Consistency
    - T-112: Cross-reference and traceability consistency pass over Part II

## Execution Sequence

### T-102: Status header rework + Part II preamble + §13 file kinds and the Globus/Locus duality

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** (none)
- **Acceptance criterion:** AC1 (chapters exist) and AC2 (Design notes); starts AC5's compatibility framing.
- **Success criterion (EARS):**
  - **WHEN** a reader opens SPEC.md, **THEN** the title line and status block **SHALL** identify GLN v0.2 (INT-0002), preserve the document's "durable home" designation and its INT-0001 anchor, and declare Part I (§1–§12) as the realized v0.1 profile, preserved; the title line and status block are the **only** permitted edits to existing text outside Part II — Part I's §1–§12 body stays byte-identical, with a boundary marker after §12 opening Part II.
  - **WHEN** §13 is read, **THEN** it **SHALL** define exactly two v0.2 file kinds — `.glob` (identity, type space, rules, hosting) and `.loc` (atomic places) — state which declarations each kind may carry, and define the hosting relation (a `.loc` is valid only under exactly one globus).
  - **WHEN** the duality's asymmetry is stated, **THEN** §13 **SHALL** contain the satisfaction-vs-reconstruction clause: the sum of all loci is equivalent to the globus when presented with it, yet a globus is not derivable from its loci alone — naming indefinite ranges/discontinuities as the reason.
  - **WHEN** §13 closes, **THEN** it **SHALL** carry exactly one `Design notes` block (Rationale / Alternatives / Sources citing `duality-survey.md` D1–D2).
- **Notes:** Do not alter Part I prose beyond inserting the Part II boundary marker after §12; the pinned strings of `tests/spec_conformance.rs` must survive verbatim in Part I. Conservative restatement only — the README's refined sentence stays the owner's prose.

### T-103: §14 type strata (sorts → kinds → aspects)

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-102
- **Acceptance criterion:** AC1 (type strata chapter).
- **Success criterion (EARS):**
  - **WHEN** §14 is read, **THEN** it **SHALL** define the three strata in order — sorts (built-in: globus, locus, void, rule, parameter, …), kinds (declared classes of loci), aspects (declared dimensions) — and restate the README's "defined first by their type of type, then by aspect" as the classification rule.
  - **WHEN** classification is specified, **THEN** §14 **SHALL** state per-stratum rules: every locus is classified under exactly one declared kind (GLN-003 lineage); aspects are declared names, optional per locus (GLN-008 lineage); sort names are reserved and cannot be redeclared.
  - **WHEN** v0.1 lexical forms are compared, **THEN** §14 **SHALL** be a strict refinement: every v0.1 declaration form remains valid for v0.2 files (no form is invalidated), and any new placement rule carries its own rule ID (GLN-019 for kind-placement violations).
- **Notes:** Adapts duality-survey D3; reuse v0.1 rule IDs where the rule is unchanged, new IDs only for genuinely new violations.

### T-104: §15 atomic loci and combination laws

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-103
- **Acceptance criterion:** AC1 (atomic loci + combination laws chapter).
- **Success criterion (EARS):**
  - **WHEN** §15 is read, **THEN** it **SHALL** define an atomic locus as exactly one integration declaration (an integral descriptor) plus its classification, relations, and dynamics — and state that `.loc` files carry loci atomically (one place per file, per owner decision), with composition expressed through relations.
  - **WHEN** a kind is declared, **THEN** §15 **SHALL** require a combination law drawn from a closed set — at least `disjoint-union`, `additive-measure`, `topological-join`, and `sequence` — with the operation semantics of each defined.
  - **WHEN** loci are composed, **THEN** §15 **SHALL** define conflict handling (e.g., overlapping regions under `disjoint-union`) as a registered violation, GLN-015, and state that composition is order-independent for laws that are commutative.
- **Notes:** Adapts duality-survey §8 + D4–D5 (the owner's "vec and add" made principled). Keep the closed set small; extensibility stated as a versioned future concern.

### T-105: §16 evolution parameters

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-104
- **Acceptance criterion:** AC1 (evolution-parameter chapter).
- **Success criterion (EARS):**
  - **WHEN** §16 is read, **THEN** it **SHALL** define evolution parameters as declared, typed dimensions of a globus; zero, one, or many may be declared (a world with no evolution is valid).
  - **WHEN** dynamics declarations are specified, **THEN** their guards **SHALL** range over declared parameters only — a reference to an undeclared parameter is GLN-016 — and `proper-time` **SHALL** be defined as a conventional parameter name, not a reserved word.
  - **WHEN** a world declares multiple parameters, **THEN** §16 **SHALL** define guard semantics over the parameter tuple (conjunctive guards) and mark evaluation as deferred (specification of behavior, not execution).
- **Notes:** Adapts duality-survey D6; supersedes v0.1 §7's reserved-word treatment for v0.2 files while Part I keeps the v0.1 treatment for v0.1 files.

### T-106: §17 composition and cross-Globus references

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-105
- **Acceptance criterion:** AC1 (composition + cross-Globus chapter).
- **Success criterion (EARS):**
  - **WHEN** §17 is read, **THEN** it **SHALL** define hosting/binding: a `.glob` hosts loci (inline or via `.loc` binding); a `.loc` binds to exactly one globus by identity; unknown or ambiguous bindings are GLN-013, and duplicate entity identity across composed files is GLN-014.
  - **WHEN** `crossref` is used, **THEN** §17 **SHALL** require a definite anchor locus declared in the referring globus, forbid self-reference, and require the globus-reference graph to be acyclic — all three structural violations named by GLN-017 (registered in T-108).
  - **WHEN** resolution and loading are discussed, **THEN** §17 **SHALL** state that v0.2 specifies structure and validation only; loading/resolution of referenced globi is deferred to INT-0003.
- **Notes:** Promotes v0.1 §9's reserved-and-rejected slot (GLN-010) to reserve-and-structure for v0.2 files; Part I's GLN-010 stays as the v0.1 profile's behavior. Adapts duality-survey D7.

### T-107: §18 determinism and generation semantics

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-106
- **Acceptance criterion:** AC1 (determinism + generation chapter).
- **Success criterion (EARS):**
  - **WHEN** §18 is read, **THEN** it **SHALL** define canonical form (declaration order, comments, and formatting do not affect meaning) and content identity (SHA-256 over the canonical serialization), with a pinned-hash mismatch being GLN-018.
  - **WHEN** resolution, composition, and diagnostics are described, **THEN** §18 **SHALL** state their guarantees: resolution is total (no ambiguity; ambiguity is an error), composition follows the kind's combination law deterministically, and diagnostics are emitted in a stable order extending v0.1 §3.7.
  - **WHEN** generation is described, **THEN** §18 **SHALL** state the metaproperty: every valid world denotes a deterministic generator over its declared evolution space (zero-to-many parameters) — the same world and parameter assignment produce the same result under replay (generation is "compilable" by construction; execution is deferred).
- **Notes:** Adapts duality-survey D8–D9 + §9 (Unison, lockstep). SHA-256 is chosen for pure-std implementability (FIPS 180-4); the choice is recorded with alternatives (FNV, BLAKE-style, external crates — rejected).

### T-108: §19 versioning, compatibility, and the v0.2 rule registry

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-107
- **Acceptance criterion:** AC5 (rule-ID registry extended; v0.1 compatibility explicit).
- **Success criterion (EARS):**
  - **WHEN** a GLN file's version is determined, **THEN** §19 **SHALL** define the version declaration as an optional field on the identity declaration (`globus <name> version=0.2`), with absence meaning v0.1; invalid or conflicting values are GLN-012.
  - **WHEN** the rule registry is read, **THEN** Part II **SHALL** register GLN-012..GLN-019 exactly once each with one-line meanings (012 version declaration; 013 binding; 014 cross-file duplicate identity; 015 combination law; 016 evolution parameter; 017 crossref structure — anchor presence, self-reference, acyclicity; 018 content identity; 019 file-kind placement), and GLN-001..GLN-011 **SHALL** remain unchanged as the v0.1 profile registry.
  - **WHEN** compatibility is stated, **THEN** §19 **SHALL** state: v0.1 files remain valid unchanged; v0.2 features are version-gated; tooling that does not implement v0.2 reports the version rather than silently applying v0.1 semantics.
- **Notes:** v0.1 §12 anticipated exactly this ("the identity line will gain an optional version field in a later revision") — cite it. `version=0.2` parses under v0.1 lexical rules (NUMBER).

### T-109: §20 worked examples (Earth, dungeon, multi-parameter world)

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-108
- **Acceptance criterion:** AC3 (examples re-expressed, internally consistent, multi-parameter present).
- **Success criterion (EARS):**
  - **WHEN** §20 is read, **THEN** it **SHALL** contain the Earth scenario re-expressed as a `.glob` type space with atomic `.loc` sketches (nations/cities as loci with combination laws), internally consistent with §§13–19 — each construct used exists in those chapters with the same spelling.
  - **WHEN** the dungeon scenario appears, **THEN** it **SHALL** show `.glob` + `.loc` composition with typed edges and at least one combination-law declaration.
  - **WHEN** evolution appears in the examples, **THEN** at least one example **SHALL** declare two or more evolution parameters and guard dynamics over the parameter tuple — with `proper-time` used as a conventional name, not a reserved word.
  - **WHEN** examples are compared with `examples/*.glob`, **THEN** §20 **SHALL** be self-contained (v0.2 sketches inline) and state that the repository's `examples/` remain v0.1 files pending INT-0003.
- **Notes:** No new files under `examples/` — sketches are inline so the v0.1 suite stays untouched (owner-ratified spec-only scope).

### T-110: §21 conformance checklist (INT-0003's test oracle)

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-109
- **Acceptance criterion:** AC6 (conformance checklist exists).
- **Success criterion (EARS):**
  - **WHEN** §21 is read, **THEN** it **SHALL** enumerate checkable conformance items INT-0003 must implement — at least: version declaration handling; file-kind placement; glob↔loc binding; combination-law checks; evolution-parameter references; content identity/canonical form; crossref structure — each item traceable to the Part II section and rule ID that defines it.
  - **WHEN** an item is checked, **THEN** §21 **SHALL** state its expected observable outcome (accept/reject with which rule ID), so the checklist doubles as INT-0003's acceptance test inventory.
- **Notes:** Links forward to the proposed [INT-0003](../../../intents/INT-0003-gln-v0-2-implementation.md); no acceptance criteria are defined there that §21 contradicts.

### T-111: §22 appendix — extension prior art

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-110
- **Acceptance criterion:** AC4 (prior art recorded; naming decision + rationale).
- **Success criterion (EARS):**
  - **WHEN** §22 is read, **THEN** it **SHALL** record the `.glob` incumbents (Coq globalization data, Urbit bundles) and `.loc` incumbents (GPS waypoint files, game localization tables), condensed from `extension-prior-art.md`.
  - **WHEN** the naming decision is stated, **THEN** §22 **SHALL** record: keep `.glob`/`.loc`; rejected alternatives (`.globus`/`.loci`, `.glb`, `.gln`) with reasons.
- **Notes:** Artifact is the full survey; the appendix is the durable condensed record (decision D10).

### T-112: Cross-reference and traceability consistency pass over Part II

- **Intent:** [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md)
- **Touches:** SPEC.md
- **Depends on:** T-111
- **Acceptance criterion:** AC1 (chapters complete) and AC2 (traceability holds end-to-end).
- **Success criterion (EARS):**
  - **WHEN** Part II is reviewed end-to-end, **THEN** every chapter §13–§22 **SHALL** carry exactly one `Design notes` block containing Rationale, Alternatives, and Sources (artifact references or recorded arguments).
  - **WHEN** internal cross-references and rule IDs are checked, **THEN** every cited section number and GLN-ID **SHALL** resolve within the document (no dangling references; registry IDs unique).
  - **WHEN** SPEC.md is diffed against `f665e62`, **THEN** every hunk outside Part II **SHALL** lie in the title line or the status block (both reworked per T-102), the §1–§12 body **SHALL** be byte-identical, and every pinned v0.1 string **SHALL** survive verbatim (proved by `chk_v01_pin`).
- **Notes:** Final editorial pass; the Test phase re-verifies all three clauses with scripted checks (see test plan).
