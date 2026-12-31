# Duality Survey — Local/Global Framings for GLN v0.2

Research artifact for Sprint 1 (INT-0002). Surveys six formal traditions that give the
Locus/Globus duality a precise reading, plus engineering precedents for composition and
determinism, and records the decisions carried into SPEC v0.2. Adoption stances:

- **adopted** — the design follows the framework's structure.
- **adapted** — the idea is reshaped to fit a small, hand-checkable, closed-world format.
- **inspiration** — vocabulary or intuition only; no normative force.

## 1. Session types — whole → parts is a projection

Multiparty session types write **one global type** describing the whole protocol from a
bird's-eye view, then *project* it deterministically onto per-participant **local types**
— "an obligation on each endpoint". Well-formedness conditions (sanity, local choice,
linearity) make the projection well-behaved; end-point programs are checked against
their local types. Typed, directed communication channels map naturally onto GLN's
directed, typed edges.

**Mapping:** Globus ≈ global type (the world's shared contract); Locus ≈ local type (a
place's obligation/structure); the Globus declaration determines what loci may look
like. This grounds the whole-to-parts direction of the duality as *deterministic
projection* — but note it is the opposite direction from "derive the whole from parts".

**Stance:** adapted. v0.2 borrows the *shape* (global defines local; projection is
deterministic and checkable) without importing session-type machinery, traces, or
linearity proofs.

## 2. Hybrid logic — named worlds and the `@` operator

Modal logic evaluates formulas over frames (worlds + relations); **hybrid logic** adds
**nominals** — names true at exactly one world — and the satisfaction operator `@ᵢφ`
("at the world named `i`, φ holds"). It can express, in one logic, both local claims
(at this place) and global ones (there exists a reachable place where…).

**Mapping:** loci are worlds; edges are the accessibility relation; a locus name is a
nominal; `@` is the spec's ability to make definite claims about a named place from
anywhere. This is the formal reading of "wikilinked nodes".

**Stance:** inspiration for v0.2's vocabulary (named places, local vs global claims,
definite reference). No modal proof system ships in GLN.

## 3. Cohesive type theory — local/global as modalities

Lawvere cohesion, internalized in cohesive homotopy type theory as an adjoint triple of
modalities `ʃ ⊣ ♭ ⊣ ♯` — *shape* (the global form of a thing), *flat* (it viewed
locally/discretely), *sharp* (it viewed codiscretely/globally). Local and global views
become typed operations that compose, with laws relating them.

**Mapping:** the Globus is the shape-like view (the integral whole); a Locus is the
flat-like view (local, discrete content); the triple's laws are the precise sense in
which "the whole and its parts" need not be inter-derivable — the modalities relate
them without collapsing them.

**Stance:** inspiration. It supplies the vocabulary of views and the *asymmetry* (§7);
GLN v0.2 does not implement modal type formers.

## 4. Sheaves — parts → whole is gluing

A sheaf assigns local data to every patch of a base space such that (i) data on a patch
determines data on every sub-patch (restriction) and (ii) compatible data on an open
cover glue to a **unique** global section (gluing). Where local data cannot be glued,
the failure is an *obstruction*. Crucially, the base space is *given*, not recovered
from the sections.

**Mapping:** loci are local sections over patches; a globus's consistency conditions
are gluing conditions; "fully nested / enveloped" loci are patches whose data must
agree on overlaps; the README's "indefinite ranges or discontinuities not found by that
accessible network of loci" is exactly data the sections cannot see. Gluing yields the
world *up to isomorphism when presented*; it never recovers the frame itself.

**Stance:** adapted. v0.2 adopts gluing-shaped consistency rules (overlap/composition
checks) and the given-frame stance; it does not build a site or compute cohomology.

## 5. Temporal type theory — time as a declared dimension

Schultz–Spivak's temporal type theory models *behavior types* as sheaves over the
interval domain: time is a structural dimension of the type theory, and "a system is a
collection of interacting components", each with behavior types that vary over it. Time
is not a hardcoded clock; it is one choice of base dimension.

**Mapping:** v0.1's reserved `proper-time` becomes, in v0.2, one *instance* of a
declared **evolution parameter** — a typed dimension along which declarations may
vary. Zero parameters (static worlds), one, or many (proper-time plus heat, decay,
narrative arc) are all first-class; the dynamics declarations are guards over declared
parameter tuples.

**Stance:** adapted. v0.2 adopts "evolution is a declared dimension" as the
generalization of `proper-time`; it does not adopt the interval topos — evaluation
remains deferred (INT-0003+).

## 6. Directed homotopy type theory — directed space and causality

Directed HoTT introduces directed paths (`hom`) as a type former, for reasoning about
concurrency and causal order: not every path can be reversed; direction is structure.
GLN v0.1's edges are already directed as written (`from` → `to`).

**Mapping:** v0.2 keeps directed edges as first-class and states that traversal and
reachability semantics are directional (and deterministic); the "wikilinked" reading of
map topology is a directed-graph reading, not a symmetric one.

**Stance:** inspiration for v0.2's directionality statement. No higher paths or groupoid
structure ships.

## 7. The asymmetry — the README's Tarski note made precise

Both directions of the duality exist, but they are not symmetric:

- **Whole → parts (projection).** The Globus's declared type space and rules determine
  what its loci can be — deterministic, checkable (session types, §1).
- **Parts → whole (gluing).** A consistent set of loci glues to a world *when presented
  with the frame*, and the result is unique up to the frame's isomorphisms (sheaves,
  §4). But the frame — its type space, parameter dimensions, and possible
  discontinuities — is **given, not derivable** from the loci.

This is the conservative normative restatement of the owner's README refinement: *the
sum of all loci is a valid equivalency to the globus when presented with it, yet a
globus cannot be derived with certainty from the loci alone, because indefinite ranges
or discontinuities need not be found by the accessible network of loci.* v0.2 states
this as a satisfaction-vs-reconstruction clause, not as a completeness claim.

## 8. Flat atomic loci — loss analysis (owner question)

The owner asked whether atomic per-file loci (option: one flat locus per file) lose
anything *other than* redundancy/readability, given that tooling can always synthesize
conveniences later. Analysis:

**Preserved (nothing semantic is lost):**

- *Containment/nesting* — already relations (`parent=`, nest rules); hierarchy is data,
  not file layout. Flat files change nothing here.
- *Identity* — under content-addressing, names are labels; scoping/renaming fragility
  disappears (Unison, §9).
- *Combination* — loci become the algebraic atoms; per-kind combination laws (§10, D5)
  compose them by union/sum/join. "Vec and add" is exactly a per-kind algebra over
  atomic elements; file granularity never blocks an algebra.
- *Fractal sub-worlds* — a place that is itself a world with its own type space was
  never expressible inside one v0.1 file; it is the `crossref`/anchor relation (§10,
  D7), which flat atomic files support at least as well.
- *Determinism* — Merkle composition over atomic files (world identity = hash over the
  set of locus hashes + relations) is finer-grained and order-independent by
  construction.

**Given up (all authoring-level, all tooling-synthesizable):** lexical scoping
shorthand, bundled context (a "map" as one authored artifact), and implicit
conveniences of nested files. An editor/viewer/parser (owner: future separate repo) can
present virtual hierarchies over flat atomic stores.

**Memory-efficiency nuance:** raw file count is not the main memory factor for a text
format; the real wins of atomic content-addressed loci are *deduplication* (canonical
places shared across worlds), *incremental loading*, and *merge-friendliness*.
Thousands of tiny files cost filesystem overhead; a packed form is a later
optimization, not a reason to change the algebra.

**New obligation:** each kind must declare its **combination law** (how its integrals
combine — disjoint union, additive measure, topological join, sequence), otherwise
"add two loci" is undefined for that kind. Making the law explicit is what makes
composition deterministic rather than ad hoc.

**Recommendation:** adopt atomic loci as the base unit. Owner-ratified alongside this
survey.

## 9. Engineering precedents — content addressing and deterministic simulation

- **Unison**: identity = hash of the normalized syntax tree; references carry hashes,
  not names; renaming is free and composition is grafting. v0.2 adopts canonical form +
  content identity for worlds and loci (D8). *(The repository itself is a SHA-256
  object DB — Git's Merkle structure is the same pattern in miniature.)*
- **Deterministic lockstep simulation**: fixed step, one seeded (or no) source of
  entropy, stable iteration order, no wall-clock reads; same initial state + same
  inputs ⇒ identical results on every replica. v0.2 adopts this as the generation
  metaproperty: deterministic resolution, composition, and denotation over whatever
  evolution space a world declares (D9).

## 10. Decisions carried into SPEC v0.2

| # | Decision | Sources | Stance |
|---|----------|---------|--------|
| D1 | Two file kinds: `.glob` (type space, rules, hosting) and `.loc` (atomic place). | README `f665e62`; §1 | adopted |
| D2 | Satisfaction-vs-reconstruction clause restates the Tarski asymmetry. | README `f665e62`; §4, §7 | adopted |
| D3 | Type strata stated precisely: sorts → kinds → aspects, classification + disjointness rules. | v0.1 §3.2; INT-0001 survey | adapted |
| D4 | Atomic loci as the algebraic base unit. | §8; owner decision | adopted |
| D5 | Per-kind combination law declarations. | §8; measure-algebra reading | new design |
| D6 | Evolution parameters as declared types, zero-to-many; `proper-time` becomes a conventional instance. | §5; v0.1 §7 | adapted |
| D7 | Composition + cross-Globus references: hosting/binding rules; `crossref` promoted from reserved-rejected to structured (anchor locus; acyclic). | v0.1 §9; README "reference spaces"; §2 | adapted |
| D8 | Canonical form + SHA-256 content identity (pure-std implementable). | §9; Unison; Git | adopted |
| D9 | Determinism as metaproperty: deterministic resolution, composition, denotation, and diagnostics; generation over the declared evolution space. | §9; lockstep; v0.1 §3.7 | adopted |
| D10 | Keep `.glob`/`.loc` extensions; record prior art. | `extension-prior-art.md` | decided |

**Decision annotation format (house rule for SPEC v0.2):** every v0.2 chapter closes
with a `Design notes` block carrying *Rationale*, *Alternatives*, and *Sources*
(artifact links and URLs). This is what the sprint's test plan traces acceptance
criterion 2 against.
