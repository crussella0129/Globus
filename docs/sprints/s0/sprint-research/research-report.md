# Sprint 0 Research Report

## Intents Reviewed

- [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) — created; relevance: the README is the repository's only semantic source and motivates a machine-checkable minimal core before any expansion; current state: `proposed`.

No other intent chapters exist (fresh Book); no prior sprint failure report exists (Sprint 0 is first).

## 1. Sprint Goal

Establish the normative v0.1 core of the Globus file format as a versioned specification plus an executable Rust reference validator, bounded strictly by INT-0001: identity declaration, stratified type-of-type classification, Locus as the first always-declared type, void/boundary types, nesting rules producing local taxonomies, typed edges between loci, deterministic appearance/disappearance declarable, and the closed-world rule "not declared ⇒ does not exist." The goal is proven by two README-derived golden examples (spherical-Earth integral nesting; dungeon room-graph with topology-kind edges) validating cleanly while seeded invalid cases are rejected with rule-naming diagnostics. Relativistic effects, parameter evaluation beyond declaration slots, cross-file resolution, rendering, and bound-solving are explicitly out of scope.

## 2. Existing Code Survey

| File | Relevance | Notes |
|------|-----------|-------|
| README.md | high | Sole normative source; defines Globus/Loci/type-of-type/aspects/integrals/nesting rules/void types/edges/proper-time vocabulary and the two worked examples that become golden tests |
| LICENSE | medium | Apache-2.0 — any crate/code shipped must remain compatible; no CLA noted |
| .github/dependabot.yml | low | Pre-existing dependency automation; no bearing on format decisions; keep enabled |
| docs/.sprint-loop-book | medium | Book schema v2 / substrate contract v4 marker governing this workflow |
| docs/work/remote-profile.md | medium | provider=github, base=main, work=dev, mergePolicy=human-approve — constrains the end-of-sprint checkpoint to an explicit human-approved PR |
| docs/work/tasks.md | low | Empty persistent backlog; Plan phase seeds T-NNN task entries here |

Zero source files exist. Substrate convergence reports `converged (no pending steps)` and generated **no** host CI workflow (no languages were detected at convergence time), so the first checkpoint would otherwise be green because nothing ran; CI generation or a manual workflow must land with the code.

## 3. External Sources

- [The GOLEM Ontology for Narrative and Fiction](https://www.mdpi.com/2076-0787/14/10/193) — computationally tractable narrative/fictional-world ontology (CIDOC CRM/DOLCE alignment); confirms demand-side patterns for storyworld-as-data and inspires example design, but its OWL open-world semantics conflict with Globus closed-world existence, so it informs test cases rather than syntax.
- [A type-theoretical approach for ontologies: The case of roles](https://doi.org/10.3233/ao-2012-0113) — dependent-type universe stratification ("types of types") maps directly onto the README's "defined first by their type of type"; validates a small stratified lattice without importing full dependent-type machinery in v0.1.
- [A Typed Approach for Contextualizing the Part-Whole Relation](https://acm-prod.literatumonline.com/doi/10.5555/2954073.2954075) — context-indexed part-of in dependently typed logic supports modeling nesting rules as typed relations rather than prose.
- [The Coherence–Reservoir–Kernel Ontology](https://doi.org/10.5281/zenodo.21121800) — axiomatic capability-based classification of fictional entities; demonstrates the axiom-statement style a later Globus revision could adopt; outside v0.1 scope.

None of these override the README's vocabulary or change the bounded goal; they corroborate the stratification/nesting design decisions and supply negative-test inspiration.

## 4. Risks, Unknowns, Dependencies

- **Risk:** ambition creep — the README gestures at logical/mathematicic completeness; unbounded scope would never finish a sprint. Mitigation: strict non-goals recorded in INT-0001.
- **Risk:** bespoke serialization reinventing wheels poorly. Mitigation: choose a boring, parseable representation (or a tiny grammar) in Plan, stdlib-only.
- **Risk:** Gödelian/Tarskian framing tempts self-referential/completeness semantics early; defer all such proofs beyond v0.1.
- **Unknown:** exact expression of "mathematical rules and bounds" — recommend declarative data strings with reserved names in v0.1, no evaluation.
- **Unknown:** whether cross-Globus reference slots ship syntactically in v0.1 unresolved — recommend reserving the keyword and rejecting resolution attempts with a diagnostic.
- **Dependency:** Rust toolchain verified present (rustc/cargo 1.99.1, checked 2026-12-30); GitHub remote reachable; no third-party crates required for the v0.1 core.
- **Dependency:** host CI absent until languages are detected at convergence; re-running substrate deployment after code lands, or adding a workflow manually, is required before the first checkpoint.

## 5. Recommended Approach

Primary: author a SPEC v0.1 markdown document plus a Rust workspace containing a validator library and CLI (stdlib-only parsing per the chosen serialization), two golden example files mirroring the README scenarios, and seeded negative tests; extend repo CI once the language exists. Alternative considered: (a) hand-written examples with no tooling; (b) adopting an OWL/JSON-LD ontology stack; (c) implementing a full stratified dependent-type kernel immediately; (d) big-bang catalog of every README type category. Rationale: (a) leaves claims unfalsifiable and silently regressible; (b) brings heavyweight dependencies and open-world semantics contrary to "declared ⇒ exists" and the owner's Rust-first preference; (c)/(d) exceed one sprint's budget while blocking nothing downstream — an executable core first keeps every later expansion testable.

## Artifacts

- `glossary-seed.md` — README term extraction with open questions feeding the Plan phase.
- `../../../intents/INT-0001-minimal-globus-core.md` — created intent chapter, state `proposed`, linked from `docs/SUMMARY.md`.
