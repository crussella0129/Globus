# INT-0001 — Minimal Globus File core specification

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0001
- **State:** realized
- **Work evidence:** [T-001–T-009 Sprint 0 build plan](../sprints/s0/sprint-plans/build-plan.md)
- **Completion evidence:** [T-001–T-009 completion log](../work/completed-tasks.md)
- **Code evidence:** [GLN reference implementation](../../src/lib.rs)
- **Test evidence:** [Sprint 0 test report](../sprints/s0/sprint-tests/test-report.md) — 41/41 green at head 7fada32; hosted-CI caveat recorded therein
- **Documentation evidence:** [SPEC.md v0.1](../../SPEC.md) — grammar, semantics, rule registry, format rationale

## Intent

Establish the normative v0.1 core of the Globus file format as a versioned,
machine-checkable specification plus an executable reference implementation,
derived strictly from the project README. The core must cover: Globus
identity declaration; stratified type classification ("types defined first by
their type of type, then by aspect"); the Locus as the first always-declared
type describing definite or partially definite integrations; empty/void types
for boundaries; nesting rules that turn fully-nested loci into local
taxonomies; typed edges between declared loci (map-topology connections); and
the closed-world existence rule ("if it is not declared in the Globus, it does
not exist"). Deterministic appearance/disappearance/change of loci must be
declarable, even if dynamics evaluation is deferred.

Boundaries and non-goals for this intent: no relativistic-effect types, no
evaluation of physical parameters beyond declaration slots, no cross-Globus
file resolution, no rendering, no executable bound-solving engines (bounds may
be declared as data). Expressiveness claims about completeness stay out of
scope until the core exists.

## Acceptance criteria

1. A versioned v0.1 specification document exists defining syntax and
   semantics for: Globus identity; type-of-type classification; Locus;
   void/empty types; nesting rules; typed edges; and the closed-world
   existence rule.
2. The serialization format is chosen and documented with rationale.
3. Two example Globus files validate against v0.1: (a) a spherical-Earth-style
   integral nesting case (e.g., nation containing city via nesting rules);
   (b) a dungeon room-graph case whose edges carry topology kinds (door, pass,
   descent) with validated endpoints.
4. An executable reference validator accepts both examples and rejects at
   least four seeded invalid cases, each rejection diagnostic naming the
   violated rule.
5. Tests run in-repo with a single standard toolchain command, and CI
   executes them once host CI configuration exists for the project's
   languages.

## Rationale

The repository currently contains prose only (README.md). Every downstream
claim — taxonomy, physics descriptors, renderability — needs a falsifiable
core before it can be built or reviewed. External survey work (stratified
dependent-type universes; context-indexed part-of relations; narrative
ontologies such as GOLEM and CRK-O) confirms that stratification and typed
nesting are proven patterns, which supports a small bespoke core rather than
adopting a heavyweight ontology stack whose open-world semantics conflict with
the "declared ⇒ exists" closed-world rule. Rust is the default language per
project owner preference; the toolchain is verified present (rustc/cargo
1.99.1). The serialization decision is recorded here as stable intent: v0.1
uses a small hand-written line/block grammar (GLN — Globus Notation) parsed by
a pure-std Rust implementation, and SPEC.md is the durable home of the full
format documentation required by AC2.

## Alternatives

- Hand-written examples with no tooling: rejected — claims would remain
  unfalsifiable and regress silently.
- Adopt OWL/JSON-LD/DOLCE-based stack: rejected — mismatched closed-world
  semantics, heavy runtime dependencies contrary to the Rust-first preference.
- Full stratified dependent-type kernel up front: rejected — exceeds one
  sprint's budget and blocks nothing downstream if the core spec lands first.
- Big-bang catalog of all README type categories at once: rejected — scope
  creep risk on a system whose ambition is explicitly expansive.
- External serialization formats (TOML/YAML/JSON via parser crates): rejected
  for v0.1 — they would drag third-party dependencies into a project whose
  deliverable is the format's own semantics; revisit only if GLN expressiveness
  proves insufficient.

## Consequences

- The bespoke format carries its own documentation burden (spec + examples
  must stay in sync with the validator).
- Excluded features (relativity, cross-file references, dynamics) will force
  forward-compatible versioning decisions now; v0.1 reserves keywords/slots
  where cheap.
- Host CI does not exist yet because substrate convergence detected no
  languages; CI generation or a manual workflow must land alongside code so
  the first checkpoint is not green merely because nothing ran.

## Transition history

- 2026-12-30: created as `proposed`.
- 2026-12-30: `proposed` → `planned`; Sprint 0 adopts the intent; work evidence attached to the Sprint 0 build plan (T-001–T-009).
- 2026-12-30: revised Rationale and Alternatives (plan-phase critique C-004): recorded the stdlib-only GLN grammar decision and designated SPEC.md as the durable AC2 home; no state change.
- 2026-12-30: `planned` → `active`; Sprint 0 Build Phase began executing T-001–T-009; Work evidence retained.
- 2026-12-31: `active` → `realized`; all five acceptance criteria verified by the Sprint 0 test report (41/41 green at head 7fada324b6740e3a6f227388e601a1166fa65e4a0110ee2594a5161d8796e82e, two-round critique ending `clean`); completion, code, and documentation evidence attached. Hosted-CI execution remains pending the Loop-phase checkpoint PR (human-approve boundary).
