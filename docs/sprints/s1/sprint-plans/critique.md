# Plan Critique — Sprint 1

## Concerns

### Round 1 — initial adversarial review (verdict: proceed-with-caveats)

#### C-001: `chk_part2_structure` and `chk_v01_pin` are cited but never defined
- **Where:** `test-plan.md` Intent Traceability (AC1, AC5, compatibility rows) vs the T-102–T-112 unit-check sections.
- **Quote:** AC1 row: "`chk_part2_structure`, `chk_status_header`, …"; T-112 section: "the pinned strings of `tests/spec_conformance.rs` survive verbatim (proved independently by `chk_v01_pin`)."
- **Failure mode:** plan-test-mismatch
- **Why it matters:** Two named checks used as verification — one of them the sprint's additivity linchpin (SPEC-pin survival) — have no defined assertion or command anywhere in the plan, so they cannot be executed or falsified at Test time; `chk_suite_regression` runs `cargo test`, but the plan's own trace rows present `chk_v01_pin` as the pin-specific verification. The table is also out of sync in the other direction: `chk_duality_clause` is defined under T-102 but appears in no trace row.
- **Suggested response:** fix-in-plan — define both checks (e.g., `chk_part2_structure`: §13–§22 headings present, ordered, intended titles; `chk_v01_pin`: `cargo test --test spec_conformance` green at the tested head), or fold `chk_v01_pin` explicitly into `chk_suite_regression` and drop the dangling ID; reconcile the AC1 row at the same time.

#### C-002: Crossref self-reference/acyclicity rejections have no registered rule ID
- **Where:** `build-plan.md` T-106 EARS clause 2 / T-108 EARS clause 2 / T-110 clause 2.
- **Quote:** T-106: "forbid self-reference, and require the globus-reference graph to be acyclic"; T-108: "register GLN-012..GLN-019 exactly once each with one-line meanings (… 017 crossref anchor …)"; T-110: "each item traceable to the Part II section and rule ID that defines it."
- **Failure mode:** plan-test-mismatch
- **Why it matters:** §17 mandates rejections — self-reference and cycles — that none of the eight fixed registry meanings can name (the anchor rule covers "missing/invalid anchor" only), so the §21 checklist item for crossref structure cannot satisfy T-110's own rule-ID trace, and INT-0003 inherits a violation class with no registered ID in a spec whose diagnostic contract requires one.
- **Suggested response:** fix-in-plan — widen GLN-017's registered meaning (e.g., "crossref structure: anchor, self-reference, acyclicity") or state explicitly which ID fires for cycles/self-reference, and mirror that in T-110's checklist item.

#### C-003: T-103 clause 2's per-stratum rules have no matching check
- **Where:** `build-plan.md` T-103 EARS clause 2 / `test-plan.md` T-103 unit checks.
- **Quote:** T-103: "every locus is classified under exactly one declared kind (GLN-003 lineage); aspects are declared names, optional per locus (GLN-008 lineage); sort names are reserved and cannot be redeclared"; `chk_strata`: "§14 defines sorts → kinds → aspects in order, restates 'type of type, then aspect', and cites GLN-019 for placement violations."
- **Failure mode:** plan-test-mismatch
- **Why it matters:** `chk_strata` verifies ordering/vocabulary and the GLN-019 citation but asserts none of clause 2's normative rules — the "classification, disjointness, and closed-world rules for each stratum" content INT-0002 §2 calls out — so a §14 that omits them would still pass the sprint's checks and the build phase gets no guardrail on the chapter's core content.
- **Suggested response:** fix-in-plan — extend `chk_strata` to assert the per-stratum rules (one-kind classification, optional aspects, reserved sort names) and confirm the intent's "disjointness … rules for each stratum" wording is realized or explicitly reworded; sweep the remaining unit-check descriptions for the same pattern (e.g., T-105 clause 3's deferred-evaluation marker, T-109 clause 4's self-containment).

#### C-004: The Part I freeze clause and its check do not reconcile with T-102's mandated status-header rework
- **Where:** `build-plan.md` T-102 EARS clause 1 / T-112 EARS clause 3 / `test-plan.md` `chk_part1_frozen`.
- **Quote:** T-102: "the status header **SHALL** identify GLN v0.2 (INT-0002)"; T-112: "the only changes **SHALL** be the Part II boundary insertion — all pinned v0.1 strings survive verbatim"; check: "`git diff f665e62..<head> -- SPEC.md` shows Part I content unchanged except the Part II boundary insertion".
- **Failure mode:** plan-test-mismatch
- **Why it matters:** T-102 requires rewriting the current status text ("normative for Sprint 0 realization (INT-0001)"), so the whole-file diff the check names will also show header hunks beyond the boundary insertion; a literal reading of "the only changes" can only be satisfied by either failing the check or suppressing the header rework that `chk_status_header` demands. The additivity property is the sprint's linchpin, so its verification wording should be exact — and the title line ("— Specification v0.1") is left unaddressed entirely.
- **Suggested response:** fix-in-plan — scope the freeze clause and check explicitly to §1–§12 (e.g., an extracted-range diff), enumerate the permitted non-Part-I edits (status-header rework preserving "durable home"/"INT-0001"), and state the title-line policy.

### Primary-agent responses to Round 1 (all fix-in-plan)

- **C-001: applied.** `test-plan.md` gained a `### Cross-cutting structural checks` subsection defining `chk_part2_structure` (ordered §13–§22 headings with intended titles) and `chk_v01_pin` (`cargo test --test spec_conformance` green at the tested head); the AC1 trace row now includes `chk_duality_clause`.
- **C-002: applied.** GLN-017's registered meaning widened to "crossref structure — anchor presence, self-reference, acyclicity" (T-108); T-106 clause 2 now names GLN-017 for all three structural violations; `chk_registry` and `chk_composition` carry the same scope so T-110's rule-ID trace is coherent.
- **C-003: applied.** `chk_strata` asserts the per-stratum rules; `chk_evolution_params` adds the deferred-evaluation marker; `chk_examples` carries self-containment + the examples-stay-v0.1 statement (rebalanced with `chk_examples_multi_parameter`).
- **C-004: applied.** T-102 clause 1 enumerates the permitted non-Part-II edits (title line + status block; §1–§12 body byte-identical); T-112 clause 3 and `chk_part1_frozen` are rescoped to hunks (title line, status block, Part II insertion opening after §12); `chk_status_header` matches the title-line/status-block scope.

### Round 2 — verification re-review: all concerns RESOLVED

- C-001 RESOLVED — `test-plan.md` now defines "### Cross-cutting structural checks" (`chk_part2_structure`: ordered §13–§22 headings; `chk_v01_pin`: "`cargo test --test spec_conformance` is green at the tested head") and the AC1 row adds `chk_duality_clause`; a sweep of all 20 check IDs cited in the eight trace rows found no remaining dangling ID (the only non-row-cited IDs, `chk_ac_traceability` and `chk_book_valid`, are defined under Integration Tests).
- C-002 RESOLVED — T-106 clause 2 states "all three structural violations named by GLN-017 (registered in T-108)"; T-108's registry row reads "017 crossref structure — anchor presence, self-reference, acyclicity"; `chk_registry` and `chk_composition` carry the same scope, so T-110's rule-ID traceability for the crossref checklist item is coherent; no stale "017 crossref anchor" text remains.
- C-003 RESOLVED — `chk_strata` asserts the per-stratum rules (one-kind classification; declared, optional aspects; reserved sort names); `chk_evolution_params` adds "marks evaluation as deferred (behavior specified, execution out of scope)"; `chk_examples` carries self-containment + the examples-stay-v0.1 statement, rebalanced with `chk_examples_multi_parameter`.
- C-004 RESOLVED — T-102 clause 1 scopes edits ("the title line and status block are the **only** permitted edits to existing text outside Part II — Part I's §1–§12 body stays byte-identical"); T-112 clause 3 rescopes to hunks; `chk_part1_frozen` mirrors it — consistent with `chk_status_header` and with `chk_v01_pin` covering the pinned strings (incl. "INT-0001").
- New concerns: two minor residual clause/check gaps surfaced by the clause-by-clause sweep (one-line check extensions, suggested fixing before finalize): (1) T-103 clause 3's strict-refinement commitment not asserted by `chk_strata`; (2) T-104 clause 2's "operation semantics of each defined" not asserted by `chk_combination_laws`.

### Round 3 — residual-fix confirmation: both closed

- Residual 1 (T-103 strict refinement): CLOSED — `chk_strata` now ends "…cites GLN-019 for placement violations, and states the strict-refinement property (every v0.1 declaration form remains valid for v0.2 files — no form is invalidated)", matching T-103 clause 3's normative content.
- Residual 2 (T-104 operation semantics): CLOSED — `chk_combination_laws` now reads "…names the closed set (`disjoint-union`, `additive-measure`, `topological-join`, `sequence`) and defines the operation semantics of each law…", matching T-104 clause 2's "with the operation semantics of each defined".
- New concerns: none — the two edits are confined to the checks named; trace rows, cross-references, and all other check descriptions are unchanged and remain internally consistent. The plans are clean per the failure-mode screen; no further action required before finalize.

## Confidence

clean
