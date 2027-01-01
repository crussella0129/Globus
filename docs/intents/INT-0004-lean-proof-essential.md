# INT-0004 — Full Lean proof is essential to the system

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0004
- **State:** realized
- **Work evidence:** [Sprint 2 build plan (T-201–T-211)](../sprints/s2/sprint-plans/build-plan.md)
- **Completion evidence:** [T-201 completion log](../work/completed-tasks.md#t-201-sprint-2)
- **Code evidence:** [Globus/Combine.lean](../../lean/Globus/Combine.lean), [Globus/Canonical.lean](../../lean/Globus/Canonical.lean), [Globus/Checks.lean](../../lean/Globus/Checks.lean), [Globus/Parse.lean](../../lean/Globus/Parse.lean)
- **Test evidence:** [Sprint 2 test report](../sprints/s2/sprint-tests/test-report.md)
- **Documentation evidence:** [Lean traceability map](../lean-traceability.md), [SPEC.md §18 (corrected)](../../SPEC.md)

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

1. A Lean 4 development lives in-repo (`lean/`) and builds in host CI with a pinned
   toolchain (`lean/lean-toolchain` = `leanprover/lean4:v4.37.1`), installed from official
   release archives verified against pinned SHA-256 digests. CI runs the proof build
   green on `ubuntu-latest` and `macos-latest` (per INT-0005), including the bundled
   independent kernel checker (`leanchecker`) and an axiom-cleanliness audit whose allowlist is only
   `propext`, `Classical.choice`, and `Quot.sound` (rejecting `sorryAx` and any
   `native_decide` axiom — in Lean `v4.37.1`, `native_decide` introduces
   per-declaration `_native.native_decide` axioms outside that allowlist). CI uses direct archive download +
   extraction, not an unpinned `elan` master unpack path (see Consequences).
2. Core definitions are formalized in pure Lean over bundled `Init`/`Std` (no Mathlib
   dependency): declarations and strata (`GlnSort` per §14.1); atomic loci; combination
   laws with their legality conditions; the containment relation; canonical form using a
   computable total-order sort and a total canonical sort key with byte tie-break;
   pure Lean 4 SHA-256 (FIPS 180-4, verified against published test vectors at runtime)
   and content identity `sha256:<lowercase-hex>`.
3. Key propositions carry machine-checked proofs, including at least: commutativity of
   the commutative laws (`disjoint-union` legality and region, `additive-measure`
   measure/key result, `topological-join` region and link relation) and a counterexample
   proof of `sequence` non-commutativity; acyclicity of the containment relation under
   GLN-005 enforcement (soundness of the executable bounded-walk checker for `¬ TransGen`
   cycles on the closed declared set); canonical-form invariance (order/format/comment
   insensitivity and LF/CRLF line-ending normalization) under the total canonical sort
   key — paired with machine-checked counterexample proofs showing that (a) sorting only
   by `(sort, name)` without a total tie-break is not permutation-invariant when
   declarations share or lack names (`host`, `edge`), and (b) content identity is not
   invariant under renaming a declared identifier; and soundness statements for the
   closed-world and stratification checks (plus evolution-parameter reference and
   conjunctive-guard soundness/order-invariance for §16).
4. Traceability: every README claims-register row and every GLN rule ID (`GLN-001`…`GLN-019`)
   maps to a machine-checked artifact (exact Lean theorem/definition name) or an explicitly
   labeled open item — the mapping itself is recorded in the repository, checked by an
   automated test for completeness, and kept current (the claims register is the checklist).
5. The verification ladder (README) reports rung 4 per claims-register item, and the
   reference validator's core decisions are demonstrated consistent with the Lean
   definitions via a conformance harness: a Lean executable running the Lean checkers on
   shared `.glob` fixtures and a Rust test comparing its accept/reject and core rule-ID
   verdicts against `globus validate` (`src/validate`), executed in CI and in local
   Windows + WSL verification.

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
- Zero-Mathlib choice (Sprint 2 research): core lemmas come from Lean's bundled `Init`/`Std`
  and small local proofs (e.g., a computable insertion sort with permutation/pairwise
  proofs, predicate-based `Region α := α → Prop` sets since `Set` is Mathlib-only). Builds
  need no multi-GB Mathlib cache and take seconds, matching INT-0001's stdlib-only
  supply-chain rationale; the cost is writing local list/sort lemmas and not having
  Mathlib's `Finset`/order libraries out of the box. Small specialized definitions
  (canonical sort key, `Region`) are owned in-repo where INT-0003 can mirror them.
- Toolchain install in CI uses official `lean-4.37.1-<os>` archives verified against
  pinned SHA-256 digests (GitHub release asset digests) and extracted with standard
  archive tools. `leanprover/lean-action` and default elan 4.5.0 unpacking are not used
  in CI: `lean-action`'s `install_elan.sh` bootstraps elan from `master` and routes
  toolchain unpacking through elan, and elan 4.5.0's Linux `.tar.zst` unpack produced
  zero-filled leading blocks (`libleanshared.so`, `libleanshared_1.so` invalid ELF headers)
  under WSL2 in Sprint 2 research. Direct archive + digest verification avoids that
  failure mode deterministically and avoids `actions/checkout` (SHA-256 git repo).

## Transition history

- 2026-12-31: created as `proposed` (owner direction: full Lean proof is essential to the
  system; promotes the README verification ladder's rung 4 from a generic open goal to a
  committed rung tracked by this chapter).
- 2026-12-31: revised during Sprint 2 research (state unchanged, `proposed`): pinned
  `leanprover/lean4:v4.37.1`, zero-Mathlib over `Init`/`Std`; made AC1 specify pinned
  SHA-256-verified archive CI install + `leanchecker` + axiom audit on Linux and macOS
  (with INT-0005); sharpened AC3 canonical-form invariance to a total sort key and added
  explicit counterexample obligations for naive `(sort, name)` sorting and renaming,
  surfaced by SPEC §18.1/§18.2 contradictions; sharpened AC4/AC5 with automated traceability
  completeness check and a concrete Lean↔Rust conformance harness on shared fixtures.
- 2026-12-31: `proposed` → `planned`; Sprint 2 Plan phase adopts INT-0004 for full
  realization (T-201–T-211 build plan); Work evidence attached.
- 2026-12-31: plan-phase precision update (state unchanged, `planned`): AC1 phrasing
  records verified Lean 4.37.1 fact that `native_decide` uses per-declaration
  `_native.native_decide` axioms (rather than one fixed native-decide axiom constant), all
  rejected by the 3-axiom allowlist; `CollectAxioms` helpers other than public
  `Lean.collectAxioms` are module-private, so audit executable uses public
  `Lean.collectAxioms` in `StateT Lean.Environment IO` (verified on 4.37.1). Also verified on a compiled `lean_exe` in WSL: `main` must call `Lean.initSearchPath (← Lean.findSysroot) [(← IO.appDir).parent.get! / "lib" / "lean"]` first (compiled executables do not initialize search paths like `lean_main` does, and deriving package `lib/lean` from `IO.appDir` makes direct non-`lake` invocation work without `LEAN_PATH`), and `importModules` uses default `loadExts := false` (see `docs/sprints/s2/sprint-research/compiled-audit-recipe.md`).
- 2026-12-31: `planned` → `active`; Sprint 2 Build phase began executing T-201–T-211; Work evidence retained.
- 2026-12-31: `active` → `realized` (post-checkpoint Loop): all five acceptance criteria (AC1–AC5)
  verified on the locked criterion of AC4 (every README claim row and GLN-001…019 mapped to a
  machine-checked Lean artifact/theorem or explicitly labeled open item; row 9 remains labeled
  aspiration) and AC5 (per-item README rung 4 + Lean↔Rust conformance harness executed in CI and
  locally). Local Windows native and WSL2 ext4 suites green at `995a98d` (65 Rust tests per `cargo
  test --all` + 6 strict conformance per OS, 0 skips; 913-decl axiom audit clean; `leanchecker` green).
  Hosted CI green at checkpoint head `c07276709f` (code/tests/workflow identical to `995a98d`):
  runs [53063240500](https://github.com/crussella0129/Globus/actions/runs/53063240500) (push) and
  [53063247336](https://github.com/crussella0129/Globus/actions/runs/53063247336) (pull_request) — all
  `rust` and `lean` jobs on `ubuntu-latest` and `macos-latest` `success` (also runs 53063220728 and
  53063225791 on `1f92a69` all `success`). INT-0005 remains `active` separately per its AC5.

