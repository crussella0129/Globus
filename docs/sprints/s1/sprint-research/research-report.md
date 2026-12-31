# Sprint 1 Research Report

## Intents Reviewed

- [INT-0001](../../../intents/INT-0001-minimal-globus-core.md) — selected; relevance: the realized v0.1 core fixed the vocabulary v0.2 must extend without contradiction (identity, type-of-type classification, Locus, void types, nesting rules, typed edges, closed-world rule); current state: `realized`.
- [INT-0002](../../../intents/INT-0002-globus-type-system-v0-2.md) — created; relevance: this sprint's outcome — the v0.2 type system re-founded on the Locus/Globus duality, atomic-composition algebra, declared evolution parameters, and system-level determinism/generation semantics; current state: `proposed`.
- [INT-0003](../../../intents/INT-0003-gln-v0-2-implementation.md) — created; relevance: successor implementation intent (validator support for v0.2); NOT advanced this sprint (owner decision: research + spec only); current state: `proposed`.

## 1. Sprint Goal

Re-found the Globus type system as **GLN v0.2**: separate the Globus (`.glob`, the type
space and rules of a world) from the Locus (`.loc`, an atomic place — a playable map or
piece of knowledge about a place) as first-class file kinds; define the type strata
("type of type" then aspect) precisely; make composition algebraic via per-kind
combination laws over atomic loci; generalize evolution from the reserved `proper-time`
into declared evolution parameters (zero-to-many); and state determinism as a
system-level metaproperty — canonical form, content identity, and generation semantics
that hold for whatever evolution space a world declares. The sprint is **spec-only** by
owner decision: it delivers the research report, INT-0002/INT-0003, and the additive
SPEC v0.2 revision; the validator implementation is INT-0003's future sprint. Success is
a critic-reviewed definition, not code — the v0.1 suite must stay green unchanged,
demonstrating the revision is additive.

## 2. Existing Code Survey

| File | Relevance | Notes |
|------|-----------|-------|
| README.md (at `f665e62`) | high | Owner-refined Locus paragraph supplies the duality and the Tarski-compatibility asymmetry: the sum of all loci *is* a valid equivalency to the globus when presented, but a globus cannot be derived from its loci alone (indefinite ranges/discontinuities). Sole prose source of the v0.2 direction; its refined sentence is grammatically broken and must be restated conservatively, not silently edited (owner's prose). |
| SPEC.md | high | v0.1 normative core; §12 versioning policy ("extend additively … or bump the major version on semantic change"); rule-ID registry GLN-001..011 that v0.2 must extend, not renumber; §9 reserved `crossref` (rejected under GLN-010) is the v0.2 promotion target. |
| tests/spec_conformance.rs | high | Pins SPEC.md prose fragments (section headings, GLN-001..011, "type-of-type", "crossref", "proper-time", "hand-written", "TOML/YAML/JSON", "durable home", "INT-0001"). The v0.2 revision must therefore be **additive** (keep the v0.1 profile text; append a v0.2 part) so the pin keeps verifying the realized subset. |
| src/gln/ast.rs | medium | v0.1 `Decl` enum — the declaration surface v0.2 generalizes (file kinds, parameter types, combination laws). |
| src/gln/parse.rs | medium | Hand-written line-oriented parser; v0.2 syntax sketches must remain implementable the same way (INT-0003), but are not parsed this sprint. |
| src/validate/mod.rs | medium | Closed-world checks and deterministic diagnostic ordering — the precedent v0.2 cross-file determinism rules extend. |
| src/validate/symbols.rs | low | Flat per-file namespace; v0.2 introduces file-kind separation and cross-file binding. |
| examples/earth.glob | medium | Golden Earth scenario to re-express as glob + atomic loci in the v0.2 worked examples. |
| examples/dungeon.glob | medium | Golden dungeon scenario; its dynamics slots become parameter-guarded declarations under v0.2. |
| tests/golden_examples.rs · tests/cli.rs · tests/fixture_suite.rs | medium | The v0.1 realization suite (41 tests); regression-run as a whole — a spec-only sprint must leave it green at every commit. |
| docs/work/remote-profile.md | low | github / main←dev / human-approve — constrains the sprint's single checkpoint. |
| .github/workflows/sprint-loops-ci.yml | low | Host CI runs fmt + clippy + test on push to `dev` and PRs; the green-by-nothing guard from Sprint 0 stays in place. |

No `src/` or `tests/` file is modified this sprint. The suite is both regression evidence
and a structural constraint on how SPEC.md may evolve.

## 3. External Sources

- [A Very Gentle Introduction to Multiparty Session Types](https://mrg.cs.ox.ac.uk/publications/a-very-gentle-introduction-to-multiparty-session-types/corrected.pdf) — a *global type* is the whole protocol from a bird's-eye view; a projection maps it deterministically to per-participant *local types* ("an obligation on each endpoint"); well-formedness conditions make projection well-behaved. Grounds the Globus→Locus direction of the duality and the deterministic whole-to-parts mapping.
- [Hybrid logic](https://en.wikipedia.org/wiki/Hybrid_logic) — nominals are names true at exactly one world; the `@` operator evaluates a formula at the named world. Grounds "wikilinked nodes": named loci and edges form a frame the definition can reason over locally and globally in one logic.
- [cohesive homotopy type theory (nLab)](https://ncatlab.org/nlab/show/cohesive+homotopy+type+theory) — Lawvere cohesion internalized as an adjoint triple of modalities `ʃ ⊣ ♭ ⊣ ♯` (shape / flat / sharp). Grounds local ("flat") vs global ("shape") views as typed operations rather than metaphor.
- [Applied Sheaf Theory (Eric Schmid)](https://people.cs.uchicago.edu/~ericschmid/schmid-applied-sheaf-theory.pdf) — the restriction + gluing axioms: compatible local data determine a *unique* global section; failures to glue are obstructions. Grounds the parts-to-whole direction and why gluing needs stated consistency conditions.
- [Temporal Type Theory (Schultz & Spivak)](https://arxiv.org/abs/1710.10258) — behavior types as sheaves over the interval domain; time is a structural dimension of the type theory, not a hardcoded clock. Grounds evolution parameters as declared types (zero-to-many) instead of a reserved `proper-time`.
- [Towards a directed homotopy type theory (North)](https://arxiv.org/abs/1807.10566) — directed paths (`hom`) as a type former for reasoning about concurrency and causal order. Grounds directed edges and deterministic traversal semantics.
- [Unison — Hashes](https://www.unison-lang.org/docs/language-reference/hashes/) — every definition is identified by a hash of its normalized syntax tree; names are labels. Grounds content-addressed identity and rename-free composition.
- [Floating Point Determinism (Gaffer On Games)](https://gafferongames.com/post/floating_point_determinism/) — deterministic simulation practice: same initial state + same inputs ⇒ same result on every replica. Grounds the generation/replay metaproperty and canonical ordering requirements.
- [Coq globalization data (`.glob`)](https://datatypes.net/ext/glob) — prior-art incumbent: Coq emits machine-generated `.glob` globalization files alongside `.vo` objects. Different domain (proof assistant metadata), low confusion risk for a hand-authored world format.
- [Urbit globs](https://docs.urbit.org/build-on-urbit/userspace/dist/glob) — prior-art incumbent: a `.glob` is a client bundle (HTML/JS/CSS) distributed as one archive. Also different domain.
- [LOC — GPS Location File Format](https://docs.fileformat.com/gis/loc/) — prior-art incumbent: `.loc` is GPS waypoint data (TopoGrafix lineage, superseded by GPX); the "location" association is semantically friendly for a format about places.

See `extension-prior-art.md` for the full survey (including game-localization `.loc` usage) and
`duality-survey.md` for the framework-by-framework mapping with adoption stances. No external
source overrides the README; each is cited against a specific v0.2 decision in §5.

## 4. Risks, Unknowns, Dependencies

- **Risk:** formal-framework sprawl — six traditions converge on "local/global" and could overload a small hand-checkable format. Mitigation: `duality-survey.md` marks each framework *adopted / adapted / inspiration*; only decisions (with rationale, alternatives, citation) enter SPEC.md.
- **Risk:** v0.1 conformance pin — a restructured SPEC.md would fail `tests/spec_conformance.rs` or force its rewrite. Mitigation: additive structure — Part I preserves the v0.1 profile verbatim; Part II adds v0.2; the pin continues to verify the realized subset; `cargo test` runs at every commit boundary.
- **Risk:** spec-only sprints yield inspection-based evidence. Mitigation: each INT-0002 acceptance criterion maps to a named structural check (scripted where possible) plus two critic rounds; §5 records decision-to-source traceability for the test plan to verify.
- **Risk:** the owner's refined README sentence is grammatically broken (`…network of loci),.`); a too-strong normative restatement would overclaim. Mitigation: restate conservatively (equivalence-when-presented ≠ derivability), flag for owner review, and do not edit the owner's prose unrequested.
- **Unknown:** the minimal combination-law surface (which operations per kind). Recommended: a small closed set (disjoint union, additive measure, topological join, sequence) with per-kind declaration; alternatives recorded in the spec.
- **Unknown:** cross-Globus resolution depth. Recommended: v0.2 specifies structure (anchor locus required, acyclicity, binding rules) but defers loading/resolution to INT-0003, mirroring v0.1 §9's reserve-and-reject pattern upgraded to reserve-and-structure.
- **Unknown:** identity scheme details (canonical serialization + hash choice). Recommended: SHA-256 over a canonical form, pure-std implementable (FIPS 180-4 is ~120 lines); fixed in the spec, implemented in INT-0003.
- **Dependency:** Rust toolchain (1.99.x) — regression runs only; no code changes planned.
- **Dependency:** remote profile `github / main←dev / human-approve` — one checkpoint PR at Loop, human-merged.

## 5. Recommended Approach

**Primary:** author SPEC.md v0.2 as an additive revision — Part I (v0.1 profile, kept
verbatim as the realized subset) plus Part II (v0.2) with chapters: (1) file kinds and
the Globus/Locus duality; (2) type strata — sorts → kinds → aspects with classification
and disjointness rules; (3) atomic loci and per-kind combination laws; (4) evolution
parameters as declared types (zero-to-many; `proper-time` becomes a conventional
instance); (5) composition and cross-Globus references (hosting/binding; `crossref`
promoted to structured); (6) determinism and generation semantics (canonical form,
content identity, deterministic resolution/composition/denotation, projection vs gluing
asymmetry); (7) versioning and v0.1 compatibility, with the rule registry extended
(GLN-012+, v0.1 IDs unchanged) and a conformance checklist INT-0003 implements against.
Reworked examples: Earth and dungeon re-expressed as `.glob` + atomic `.loc` sketches,
plus at least one multi-parameter evolution world. Extension prior art is recorded as a
spec appendix pointing at `extension-prior-art.md`.

**Alternative considered:** (a) a separate `SPEC-v0.2.md` — rejected: two normative homes
for one format; SPEC.md §12 designates one evolving document, and the additive structure
keeps the conformance pin meaningful. (b) Hierarchical `.loc` bundles — rejected: atomic
loci lose no semantics (nesting/edges/anchoring are relations; names become labels under
content-addressing), and authoring conveniences belong to future tooling — the analysis in
`duality-survey.md` §6 records what is deferred and why. (c) Determinism as an
enumerated feature list — rejected per the owner's reframing: determinism is a
metaproperty over whatever evolution space a world declares, zero-to-many parameters.
(d) Implementing v0.2 this sprint — deferred to INT-0003 by owner decision.

**Rationale:** one normative, evolving document with an explicit realized subset keeps
spec, tests, and future implementation aligned; atomic content-addressed loci make
composition an algebra and determinism structural; declared evolution parameters
generalize the v0.1 `proper-time` reserve without breaking it.

## Artifacts

- `duality-survey.md` — six-framework survey (session types, hybrid logic, cohesion, sheaves, temporal TT, directed HoTT), per-framework mapping and adoption stance, the flat-atomic-loci analysis, and the annotation format decision.
- `extension-prior-art.md` — `.glob`/`.loc` incumbent survey (Coq, Urbit, GPS, game localization) and the keep-the-names decision with rationale.
- `../../../intents/INT-0002-globus-type-system-v0-2.md` — created intent chapter (`proposed`), the sprint's outcome.
- `../../../intents/INT-0003-gln-v0-2-implementation.md` — created successor intent chapter (`proposed`), not advanced this sprint.

## Budget Override

This is a research-first, specification-founding sprint whose deliverable is a type-system
definition: the design decisions genuinely draw on independent formal traditions
(session-type projection, hybrid logic, cohesive modalities, sheaf gluing, temporal and
directed type theories) plus applied determinism/content-addressing precedents and prior-art
verification for the two file extensions. The 5-source cap would force dropping load-bearing
foundations of the design. Eleven sources are cited, each against a specific decision in §5
or the artifacts; the survey is bounded and closed — no further sources are anticipated for
this sprint.
