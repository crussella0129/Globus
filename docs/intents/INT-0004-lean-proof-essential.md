# INT-0004 — Full Lean proof is essential to the system

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0004
- **State:** proposed
- **Work evidence:** none
- **Completion evidence:** none
- **Code evidence:** none
- **Test evidence:** none
- **Documentation evidence:** none

## Intent

Establish **machine-checked proof (Lean 4) as an essential, non-optional rung of the
Globus verification ladder**: the system's core claims must be expressed as formal
statements and carry machine-checked proofs, with the proof development and its build
wired into this repository and its CI.

Coverage ("full") means: every claim in the README's claims register and every normative
rule of the specification (GLN-001…GLN-019) is mapped to exactly one of —

1. a Lean 4 definition/theorem (machine-checked),
2. a specified decision procedure whose soundness/completeness claims are machine-checked, or
3. an explicitly labeled open item in the claims register —

and no claim remains unlabeled. The core to be formalized includes at least:
stratification (sorts → kinds → aspects); the closed-world validation relation; nesting
legality and acyclicity; the combination laws and their algebraic properties; evolution
guards; canonical form and content identity; and the deterministic-generator denotation
over declared evolution spaces.

Boundaries: this intent does not claim or prove *completeness* of the system (README
claims-register row 9 remains an aspiration) — "full" scopes to the claims the project
actually makes. It does not fix a proof-engineering order (adoption stages the work), and
it does not replace the executable validator, whose decisions must remain consistent with
the Lean definitions.

## Acceptance criteria

1. A Lean 4 development lives in-repo (e.g. `lean/`) and builds in host CI with a pinned
   toolchain; CI is green including the proof build.
2. Core definitions are formalized: declarations and strata; atomic loci; combination laws
   as structures with their stated laws; the containment relation; canonical form; content
   identity.
3. Key propositions carry machine-checked proofs, including at least: commutativity of the
   commutative laws and a counterexample proof of `sequence` non-commutativity; acyclicity
   of the containment relation under GLN-005 enforcement; canonical-form invariance
   (order/format/comment insensitivity); and soundness statements for the closed-world and
   stratification checks.
4. Traceability: every README claims-register row and every GLN rule ID maps to a
   machine-checked artifact or an explicitly labeled open item — the mapping itself is
   recorded and kept current (the claims register is the checklist).
5. The verification ladder (README) reports rung 4 per item, and the reference validator's
   core decisions are demonstrated consistent with the Lean definitions (verified checker,
   extraction, or a conformance harness).

## Rationale

The project's own standard — stated in the README's verification ladder — is that
"correct" is a property of artifacts. Rungs 1–3 (prose, specification, executable checks)
leave the core's mathematical propositions — commutativity, acyclicity, invariance,
determinism — verified only by example and by hand. The Gödelian–Tarskian framing invites
proof-theoretic scrutiny, and the system should meet the standard it sets for the worlds it
describes. The owner has directed that full Lean proof is **essential** to the system: not
an aspiration to mention, but a committed rung the repository's lifecycle must reach.

## Alternatives

- **Prose + tests only** — rejected: samples do not prove the propositions the claims
  register states; the system would fail its own standard.
- **Model checking (TLA+/Alloy) instead of a proof assistant** — rejected as the primary
  tool: valuable for protocol models, but the core claims are propositional/algebraic over
  defined structures, where Lean's dependent types fit directly; model checking may serve
  as secondary evidence.
- **A different proof assistant (Coq/Agda/Isabelle)** — considered; Lean 4 chosen for its
  active ecosystem (Mathlib), metaprogramming, and practical CI story. (A tooling
  criterion, not a semantic one; recorded for the decision record.)
- **Formalizing only the "critical" theorems** — rejected: "full" is the directive;
  partial coverage must be labeled in the claims register rather than silently scoped down.
- **Extracting the validator from Lean immediately** — deferred: the conformance harness
  (AC 5) is the near-term consistency mechanism; migration can follow the proofs.

## Consequences

- CI gains a Lean toolchain (download size, build time); caching becomes part of the
  substrate work.
- The specification becomes proof-coupled: changing SPEC semantics will require updating
  proofs — accepted deliberately, because that coupling is what keeps the system honest
  (prose drift will fail a second, stronger gate).
- Contributor skill requirements rise; adoption advances in stages, and this intent is
  realized over multiple sprints, not one.
- Claims-register maintenance becomes load-bearing: new claims must arrive labeled
  (definition / rule / theorem / conjecture / open).

## Transition history

- 2026-12-31: created as `proposed` (owner direction: full Lean proof is essential to the
  system; promotes the README verification ladder's rung 4 from a generic open goal to a
  committed rung tracked by this chapter).
