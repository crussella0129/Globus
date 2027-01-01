# Globus

### The Modular, Manifold-World Type System

Globus is a **world-description type system**: a specification language in which a global
object — a **Globus** (plural **Globi**) — declares the frame of a world, and its local
objects — **Loci** (singular **Locus**) — describe the places within it. The normative
definition is [SPEC.md](SPEC.md) (GLN v0.2; Part I preserves the realized v0.1 profile).
This README is written so that every statement is a definition, a rule, or a claim with a
recorded status — where a claim cannot yet be supported, it is labeled (aspiration, open
goal) rather than implied.

## The two senses of "Gödelian–Tarskian"

- **Tarskian — satisfaction, not reconstruction.** A world is a model that its declarations
  satisfy. The sum of all loci is equivalent to the globus **when presented with its
  frame** — but the frame is **not derivable** from the loci alone, because indefinite
  ranges or discontinuities need not be found by the accessible network of loci. Truth is
  relative to a declared frame; derivation does not recover it. ([SPEC §13.3](SPEC.md))
- **Gödelian — numbering.** Every world is assigned a number: its **content identity**, the SHA-256 digest of its canonical form, invariant under declaration order, comments, formatting, and CRLF/LF line-ending normalization (changing declaration content bytes, including a declared name, changes identity). ([SPEC §18.2](SPEC.md)) Extending this numbering into full self-reference —
  worlds that quantify over their own declarations, and the self-knowledge questions that
  follow — is an **open goal**, not a current claim.

## The core distinction

A **Globus file** (`.glob`) declares the frame: identity; a space of types (sorts → kinds →
aspects); rules (nesting, edges, combination laws); parameters; the hosting of its loci; and
references to other Globi. A **Locus file** (`.loc`) declares exactly one atomic place — a
definite, or partially definite, integration within or on its Globus — which may also
change, or completely appear/disappear, deterministically. A `.loc` is valid under exactly
one globus: its frame. ([SPEC §13](SPEC.md))

The relationship is asymmetric, and the asymmetry is the point:

- **Whole → parts (projection).** The frame determines what its loci may be —
  classification, combination law, parameter references, edge kinds. Total and checkable.
- **Parts → whole (gluing).** A consistent set of loci, presented with the frame, is
  equivalent to the frame; the frame itself is given, not a theorem of its loci.

## Rules of the system

Every violation is reported under a registered identifier — GLN-001…GLN-011 (v0.1
profile), extended by GLN-012…GLN-019 in v0.2 ([SPEC §10, §19](SPEC.md)):

| Rule | Statement | ID(s) |
|------|-----------|-------|
| Closed world | If it is not declared in the Globus, it does not exist — references resolve against the declared composition, or they are rejected. | GLN-001 |
| Stratification | Types are defined first by their type of type (sort, then kind), and then by what aspect of the Globus they describe. Every locus is classified under exactly one declared kind. | GLN-003, GLN-008, GLN-019 |
| Nesting | Containment is legality-gated by the frame's declared nesting rules, and acyclic. | GLN-004, GLN-005 |
| Combination | Loci are atomic; each kind declares a combination law from a closed set — `disjoint-union`, `additive-measure`, `topological-join`, `sequence` — and violations are rejected. | GLN-015 |
| Evolution | Change behaviour is declared as conjunctive guards over declared evolution parameters, zero or many; nothing is evaluated implicitly. | GLN-016 |
| Composition | A `.loc` binds to exactly one globus; identities are unique across a composition. | GLN-013, GLN-014 |
| Cross-Globus references | A reference to another Globus requires a definite anchor locus and an acyclic reference graph. | GLN-017 |
| Identity | Content identity is the SHA-256 of the canonical form; pinned references are checked. | GLN-018 |
| Versioning | v0.1 files remain valid, unchanged; v0.2 features are version-gated. | GLN-012 |

## Claims and their exact status

Each claim below is phrased so that it could be formalized; the status says exactly how far
it is backed today. "Implemented" refers to the executable validator in this repository
(the v0.1 profile). The rung-4 (Lean) column maps each row to machine-checked Lean
artifacts or explicitly labeled open items, cross-indexed in the [Lean traceability
map](docs/lean-traceability.md) and tracked by [INT-0004](docs/intents/INT-0004-lean-proof-essential.md).

| # | Claim (formal shape) | Status | Rung 4 (Lean) |
|---|----------------------|--------|---------------|
| 1 | Stratification: classification is total, and kind- and aspect-references are declared. | Rule; **implemented** (GLN-003, GLN-008); v0.2 placement rule (GLN-019) **specified**. | Theorems: [stratificationOk_sound, stratificationOk] — model kind-check soundness proved; Lean executable checker cross-checked against Rust v0.1 in conformance harness; v0.2 Rust placement check open under implementation intent. |
| 2 | Closed world: the validator rejects every reference to an undeclared name. | Axiom of validation; **implemented** (GLN-001). | Theorems: [closedWorldOk_sound] — closed-world check soundness machine-proved in Lean model; Rust v0.1 implemented and conformance-verified; v0.2 cross-composition Rust check open. |
| 3 | Nesting legality is rule-gated; the containment relation is acyclic. | **Implemented** (GLN-004, GLN-005). | Theorems: [checkAllAcyclic_sound, validateV01_no_gln005_acyclic] — acyclicity soundness machine-proved and tied to the Lean executable validator's cycle check; nesting legality modeled and conformance-checked; v0.2 Rust legality open. |
| 4 | Combination laws: `disjoint-union`, `additive-measure`, `topological-join` are commutative; `sequence` is not; a conflict (e.g., overlap under `disjoint-union`) is rejected. | **Specified** (GLN-015); commutativity holds by the set-union semantics; implementation pending. | Theorems: [du_region_comm, am_comm, tj_region_comm, tj_links_comm, sequence_not_comm] — all three commutative laws and sequence non-commutativity machine-proved on the Lean model (plus legality lemmas); Rust v0.2 checker open under implementation intent. |
| 5 | Evolution: guards are conjunctive, deterministic predicates over declared parameters; no implicit evaluation. | **Specified** (GLN-016); evaluation itself is deferred. | Theorems: [allGuards_conj, allGuards_order_invariant, paramRefsOk_sound] — guard conjunction, guard order invariance, and parameter reference soundness machine-proved; guard evaluation deferred (open). |
| 6 | Identity invariance: the canonical form is invariant under declaration order, formatting, and comments; identity = SHA-256 of the canonical form. | **Specified** (GLN-018); invariance is definitional; collision resistance is a standard cryptographic assumption. | Theorems: [canonical_perm_invariant, contentIdentity_perm_invariant, parseAndCanonicalId_crlf_eq_lf] — order/presentation/CRLF-LF invariance and content identity invariance machine-proved; SHA-256 collision resistance remains a cryptographic assumption, not a theorem. |
| 7 | Determinism: every valid world denotes a deterministic generator over its declared evolution space. | **Specified as the v0.2 metaproperty**; execution pending ([INT-0003](docs/intents/INT-0003-gln-v0-2-implementation.md)). | Theorems: [contentIdentity_perm_invariant] — canonical identity determinism proved and Lean checks are pure functions; full generator execution/replay over evolution tuples remains open (deferred under implementation intent). |
| 8 | Satisfaction ≠ reconstruction: a world's frame is not derivable from its loci alone. | **Design statement** ([SPEC §13.3](SPEC.md)); formalization open. | Theorems: [tarski_frame_not_unique] — partial: frame non-uniqueness given identical loci (SPEC §13.3 non-uniqueness bullet) machine-proved; the general non-derivability phrasing remains a design statement. |
| 9 | "Produces a logically and mathematically complete description of a world." | **Aspiration, not a claim.** No completeness theorem is asserted or proven; the near-term commitment is the verification ladder below. | Theorems: [] — open: no machine-checked completeness theorem exists or is claimed; completeness remains an explicit aspiration. |

## Verification ladder

"Correct" is a property of artifacts, not an adjective:

1. **Prose** — this README: claims stated in formalizable form.
2. **Specification** — [SPEC.md](SPEC.md): normative rules with registered identifiers.
3. **Executable checks** — the Rust validator (`globus validate`), its test suite, and the
   v0.2 conformance checklist ([SPEC §21](SPEC.md)); host CI runs on every push.
4. **Machine-checked proofs — essential** ([INT-0004](docs/intents/INT-0004-lean-proof-essential.md)).
   A **Lean 4** formalization (`lean/`, toolchain `v4.37.1`, pure core `Init`/`Std` without
   Mathlib) of strata, declarations, combination laws, containment acyclicity, canonical
   form, and SHA-256 content identity — with machine-checked theorem shortlist, pure SHA-256
   verified against FIPS 180-4 vectors at runtime, executable axiom audit and `leanchecker`
   kernel re-checks in CI, and a Lean↔Rust conformance harness on shared `.glob` fixtures
   executed by CI and locally. Per-item rung-4 status is stated per row in the claims register
   above and cross-indexed in [docs/lean-traceability.md](docs/lean-traceability.md).

Current rungs: **v0.1 — rung 3** (implemented in Rust, tested, CI-green); **v0.2 — rung 2**
(specified; its Rust implementation is pending [INT-0003](docs/intents/INT-0003-gln-v0-2-implementation.md));
**rung 4 — core algebraic, canonical-identity, acyclicity, and closed-world/stratification
proofs machine-checked on `v4.37.1`** (axiom-clean under `propext, Classical.choice, Quot.sound`,
with per-claim open remainders explicitly labeled above and in `docs/lean-traceability.md`),
**CI rung-4 build and proof tests wired for `ubuntu-latest` and `macos-latest`**, and **local
verification on `Windows` native and `WSL2` Ubuntu ext4**; other Unix platforms (including
BSD systems) are not CI-tested; v0.2 Rust validator realization remains pending INT-0003;
row 9 completeness remains an unproven aspiration.

## Worked examples

If a Globus described Planet Earth: nations and oceans — and anything else we draw
distinctions on the surface via — would be loci, and cities within those nations would be
loci within loci that fully nest via the frame's integration nesting rules — describing
integrals of coordinate spaces on a sphere mathematically. Borders of cities and nations
change, and cities and nations themselves rise and fall, all according to the declared
evolution parameter of '(proper) time'.

A DnD Game World Globus would be the description of the universe the game lives in and all
of its rules, types, characters, creatures, monsters, spells, weapons, and items; its lowest
level loci would be a 'room by room' play of the world, with wikilinked nodes connected by
'edges' determined by map topology — door, valley pass, hole to descend — each room a
mathematically described space that is renderable, and equally knowable and traversable by
its relative topology.

Both scenarios are written out in GLN, with the checks they must pass, in [SPEC §20](SPEC.md).

## Repository layout

- [SPEC.md](SPEC.md) — the normative language definition (GLN v0.1 profile + v0.2).
- `src/`, `tests/`, `examples/` — the Rust reference validator, its suite, and golden worlds.
- [docs/](docs/) — the project Book: intents, sprint records, and research, including the
  [duality survey](docs/sprints/s1/sprint-research/duality-survey.md) and the
  [v0.2 test report](docs/sprints/s1/sprint-tests/test-report.md).
- [INT-0003](docs/intents/INT-0003-gln-v0-2-implementation.md) — the v0.2 implementation
  intent (next).

## Glossary (normative pointers)

**Globus** — the frame: identity, type space, rules, parameters, hosting. ·
**Locus** — one atomic place; an integration under a frame. ·
**Sort / kind / aspect** — type-of-type, then class, then dimension. ·
**Combination law** — a kind's declared algebra over atomic loci. ·
**Evolution parameter** — a declared dimension along which declarations vary
(`proper-time` is the conventional name, not a reserved word). ·
**Content identity** — the canonical-form SHA-256 number of a world.
