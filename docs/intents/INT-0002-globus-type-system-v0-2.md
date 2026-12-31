# INT-0002 — Globus type system v0.2: Locus/Globus duality, composition, determinism

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0002
- **State:** realized
- **Work evidence:** [T-102–T-112 Sprint 1 build plan](../sprints/s1/sprint-plans/build-plan.md)
- **Completion evidence:** [T-102–T-112 completion log](../work/completed-tasks.md)
- **Code evidence:** none
- **Test evidence:** [Sprint 1 test report](../sprints/s1/sprint-tests/test-report.md) — 20/20 structural checks + 41/41 suite at head `f6a06db`; two-round test critique clean
- **Documentation evidence:** [SPEC.md — GLN v0.2 definition (Part II)](../../SPEC.md)

## Intent

Re-found the Globus type system as the **GLN v0.2 specification**, asserting the
Locus/Globus duality as the format's core and making composition and determinism
first-class, system-level properties:

1. **File kinds and the duality.** `.glob` files declare a Globus — its identity, type
   space, rules, and the hosting of its loci. `.loc` files declare atomic loci — places
   (a playable map, knowledge about a place) — valid only under exactly one globus's
   type space. The Tarski-compatibility asymmetry is stated normatively (conservative
   restatement of the owner's README refinement): the sum of all loci is a valid
   equivalency to the globus *when presented with it*, but a globus is not derivable
   from its loci alone — indefinite ranges or discontinuities need not be found by the
   accessible network of loci.
2. **Type strata.** "Type of type" is defined precisely — sorts → kinds → aspects —
   with classification, disjointness, and closed-world rules for each stratum.
3. **Atomic loci and combination laws.** Loci are the algebraic atoms of a world; each
   kind declares its **combination law** (disjoint union, additive measure, topological
   join, …) so that "compose two loci" is well-defined, checkable, and deterministic.
4. **Evolution parameters as declared types.** Zero, one, or many evolution parameters
   may be declared; `proper-time` becomes a conventional instance, not a reserved word;
   dynamics declarations are guards over declared parameter tuples; multi-parameter
   worlds are first-class.
5. **Composition and cross-Globus references.** Hosting/binding rules connect `.loc`
   files to their `.glob`; `crossref` is promoted from reserved-and-rejected (v0.1
   GLN-010) to a structurally specified higher-order reference via a definite anchor
   locus (resolution/loading deferred).
6. **Determinism and generation semantics.** Determinism is a metaproperty: canonical
   form, content identity, deterministic resolution, composition, denotation, and
   diagnostics — holding for whatever evolution space a world declares — so that every
   valid world is "compilable/generable" in a replay-stable way.

**Boundaries and non-goals:** no implementation (the validator work is INT-0003); no
rendering, geometry solving, or evaluation engine; no change to realized v0.1
semantics — v0.2 is an additive revision with an explicit version declaration and a
v0.1 compatibility statement.

## Acceptance criteria

1. SPEC.md v0.2 exists as Part II of the evolving normative document (Part I = the
   realized v0.1 profile, preserved), with normative chapters for: file kinds and the
   duality; type strata; atomic loci and combination laws; evolution parameters;
   composition and cross-Globus references; determinism and generation semantics;
   versioning and v0.1 compatibility.
2. Every normative v0.2 decision carries a `Design notes` block (rationale,
   alternatives, sources) traceable to this sprint's research artifacts or an explicit
   recorded argument.
3. The Earth and dungeon scenarios are re-expressed under v0.2 as glob + atomic locus
   sketches, and at least one multi-parameter evolution example appears; examples are
   internally consistent with the chapters that cite them.
4. Extension prior art (`.glob`/`.loc` incumbents) is recorded in the spec's appendix
   with the naming decision and rationale.
5. The rule-ID registry is extended (GLN-012+) without renumbering v0.1 IDs, and the
   v0.1 → v0.2 compatibility statement is explicit (v0.1 files remain valid; v0.2
   features are version-gated).
6. A conformance checklist chapter exists that INT-0003 can implement against,
   covering at least: version declaration, file-kind separation, binding, combination
   laws, evolution parameters, and identity.

## Rationale

The realized v0.1 core (INT-0001) fixed the vocabulary but carried a thin type system:
kind/aspect were shallow strata, loci lived inside one file's flat namespace, crossref
was reserved-and-rejected, and dynamics had a single reserved `proper-time`. The owner's
README refinement (`f665e62`, an extra-sprintular commit) states the duality and the
Tarski asymmetry that v0.1 did not capture: the Globus (type space) and its Loci
(atomic descriptions) are distinct kinds of thing, related by a deterministic
whole-to-parts structure and a conditional parts-to-whole gluing. Research
(session-type projection, hybrid logic, cohesion, sheaves, temporal and directed type
theory, content addressing, deterministic simulation — see
`../sprints/s1/sprint-research/duality-survey.md`) supplies the vocabulary and confirms
the design: atomic content-addressed loci compose as an algebra, evolution is a
declared dimension (temporal type theory), and determinism is structural (lockstep
practice). A spec-only sprint re-founds the system before implementation commits to it;
INT-0003 implements once the definition is stable.

## Alternatives

- **Separate `SPEC-v0.2.md` file** — rejected: two normative homes for one format;
  SPEC.md §12 designates one evolving document, and the additive structure keeps the
  existing conformance pin (`tests/spec_conformance.rs`) meaningful for the realized
  subset.
- **Hierarchical `.loc` bundles** — rejected: atomic loci lose no semantics (nesting,
  edges, and anchoring are relations; names become labels under content-addressing);
  authoring conveniences belong to future tooling (owner decision; loss analysis in
  `duality-survey.md` §8).
- **Determinism as an enumerated feature list** — rejected per the owner's reframing:
  determinism is a metaproperty over whatever evolution space a world declares
  (zero-to-many parameters), not a fixed feature menu.
- **Implementing v0.2 in this sprint** — deferred to INT-0003 by owner scoping decision
  (research + spec only).
- **A fixed external type-theory kernel (e.g., full cohesive-HoTT semantics)** —
  rejected: frameworks inform vocabulary and structure; the format stays small,
  hand-checkable, and stdlib-implementable.

## Consequences

- The v0.1-only validator will not accept v0.2 files until INT-0003 lands; `examples/`
  remain v0.1-valid and untouched.
- Versioning discipline (version declaration + compatibility rules) becomes
  load-bearing earlier than v0.1 §12 anticipated — accepted as the cost of two file
  kinds in one format family.
- Combination laws add one declaration per kind; worlds must state their algebra
  explicitly rather than inheriting an implicit one — accepted as the price of
  deterministic composition.
- The README remains the owner's prose; the spec restates the refined Locus sentence
  conservatively and its grammatical repair is flagged for the owner rather than
  silently applied.

## Transition history

- 2026-12-31: created as `proposed` (Sprint 1 research phase).
- 2026-12-31: `proposed` → `planned`; Sprint 1 adopts the intent; work evidence attached (T-102–T-112 build plan).
- 2026-12-31: `planned` → `active`; Sprint 1 Build phase began executing T-102–T-112; work evidence retained.
- 2026-12-31: `active` → `realized`; all six acceptance criteria verified by the Sprint 1 test report (20/20 structural checks at head `f6a06db`; 41/41 suite; two-round test critique ending `clean`); completion, test, and documentation evidence attached.
