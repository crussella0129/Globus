# Test Critique — Sprint 1

## Concerns

### Round 1 — initial adversarial review (verdict: block)

#### C-001: §20.2's dungeon edge targets an undeclared locus — the worked example is not internally consistent, yet `chk_examples` passed
- **Where:** `SPEC.md` §20.2 (dungeon sketch) vs `docs/sprints/s1/sprint-tests/unit-tests.md` T-109 `chk_examples`; linked: build-plan T-109 EARS clause 1, INT-0002 AC3, `e2e-tests.md` follow-up inventory ("v0.2 validation of §20 examples").
- **Quote:** "`edge door from=great-hall to=shrine`" — but the hosted locus is "`locus moradin-shrine kind=shrine …`", and `shrine` is otherwise declared only as "`kind shrine combine=disjoint-union`"; §20.2's own note claims "its endpoints are loci hosted from other files".
- **Failure mode:** weak-assertion
- **Why it matters:** `to=shrine` resolves to the kind `shrine`, not a declared locus — a rejection under the diagnostic contract (§3.6: an endpoint that "resolves to any other entity kind (void, kind, …)" is GLN-006) — so a conformant v0.2 validator rejects the spec's own worked example, contradicting T-109 clause 1 ("internally consistent with §§13–19") and INT-0002 AC3. `chk_examples` recorded PASS, so the evidence as written supports a false pass for AC3, and the deferred INT-0003 E2E corpus is seeded with a world that cannot validate clean.
- **Suggested response:** add-test — script identifier resolution across the §20 sketches (`from=`/`to=`, `parent=`, `boundary=`, `frame`, `@`-references) against declared names in the composed universe, and fix the mismatch (rename the endpoint `moradin-shrine`, or the locus `shrine`).

#### C-002: `additive-measure`'s "kind's measure field" has no defined placement or syntax
- **Where:** `SPEC.md` §15.2 / §21 C4 / §18.1; `unit-tests.md` T-104 `chk_combination_laws`; build-plan T-104 clause 2.
- **Quote:** §15.2: "operands carry the kind's measure field; a missing field is GLN-015"; §21 C4: "reject law violations (… missing measure under `additive-measure`)"; the only place the field is ever spelled is §20.1's prose — "sums the declared `measure=` payload" — while §18.1 says "descriptor payloads (`integral=`, `id=`, paths) are preserved verbatim as raw text".
- **Failure mode:** weak-assertion
- **Why it matters:** `chk_combination_laws` passed on phrase presence ("defines the operation semantics of each law"), but §15 defines neither where the measure field lives (locus field? descriptor key?) nor how a validator reads it, and §18.1 makes payloads opaque — so GLN-015's additive-measure branch and §21 C4 are not implementable as written; T-104 clause 2's "operation semantics of each defined" is unproved by the check that stands for it. INT-0003 inherits a rule the checklist promises is checkable.
- **Suggested response:** tighten-assertion — state the measure field's concrete placement and syntax in §15.2 (reconciling with §18.1's raw-text rule), and assert that definition in the check/report.

#### C-003: `chk_design_notes` (and sibling count checks) prove totals, not the per-item claim
- **Where:** `unit-tests.md` T-112 `chk_design_notes` (also T-108 `chk_registry`, T-110 `chk_conformance_checklist`).
- **Quote:** `chk_design_notes`: "PASS (10 chapters, 10 blocks, R/A/S = 1/1/1 each)", with the recorded command "`(Select-String -Path SPEC.md -Pattern '^### Design notes').Count           # expect 10`" — while the clause is "every chapter §13–§22 **SHALL** carry exactly one `Design notes` block" (T-112 clause 1).
- **Failure mode:** weak-assertion
- **Why it matters:** A global count of 10 is satisfied by one chapter carrying two blocks and another carrying none — the assertion cannot fail on the distribution the clause requires (same shape for "GLN-012..GLN-019 exactly once each" and the checklist's per-row traceability). At this head the per-item facts do hold (verified: exactly one block per §13–§22 chapter, 8 unique registry rows), but the record should assert them from item-level evidence, not a chapter-unbound total.
- **Suggested response:** tighten-assertion — enumerate blocks with their chapter (and registry IDs / checklist rows with line numbers) in the record so each sentence matches an item-level assertion.

#### C-004: §21 C8 breaks the checklist's own rule-ID trace; the `§14.4.4` citations resolve to no section
- **Where:** `SPEC.md` §21 C8 and C2 source cell (also §17.2, §19.3 GLN-019 row); `unit-tests.md` `chk_conformance_checklist`, `chk_cross_refs`; `integration-tests.md` AC6 row; build-plan T-110 clauses 1–2, T-112 clause 2.
- **Quote:** C8: "Emit diagnostics in the stable order of §18.3 and resolve totally — no silent ambiguity resolution. | (resolution discipline) | §18.3" — versus the integration record's "§21 C1–C9, each traced to section + rule ID + accept/reject outcome"; and `chk_cross_refs` claims "All cited §refs resolve (33 unique refs)" while the document cites "`(§14.4.4)`", for which no §14.4.4 heading exists (§14.4's item 4 is the placement rule).
- **Failure mode:** EARS-coverage
- **Why it matters:** T-110 promises each checklist item traceable to a section and rule ID with an accept/reject outcome; C8 has no rule ID (the §19.3 registry defines none for determinism) and is not accept/reject-framed, so that clause is unmet while the row-count check passes and the record asserts traceability it does not have. T-112 clause 2's "every cited section number … SHALL resolve" is likewise unproven for §14.4.4 (three occurrences), which an exact resolver would flag.
- **Suggested response:** tighten-assertion — either name C8's governing rule (e.g., ambiguity reported under GLN-001 per §6) or mark it explicitly as a tool-behavior item with no violation ID; normalize §14.4.4 to "§14.4 item 4"; record per-reference resolution evidence.

#### C-005: the unit record's headline count does not reconcile with its own table, and the checks are not fully re-runnable
- **Where:** `unit-tests.md` header result line, "Commands (representative…)", and the needle-correction note.
- **Quote:** "**Result:** 20/20 named checks green" — the file enumerates 19 `chk_*` checks (verified by count), so no 20th named check exists anywhere in the record; "one needle correction in the check implementation — wrapped-prose normalization — no spec defect" is not tied to a named check.
- **Failure mode:** evidence-drift
- **Why it matters:** The report will attach this file as the structural-check evidence; a headline count that cannot be reconciled with its own table, plus assertion needles recorded only "representatively", makes the green result unverifiable claim-by-claim at the level the sprint claims ("named, reproducible checks").
- **Suggested response:** tighten-assertion — reconcile the count (name the extra check or correct to the enumerated set), record the complete assertion set (or the checker script), and identify the corrected needle.

### Primary-agent responses to Round 1 (all addressed)

- **C-001: applied (fix + add-test).** SPEC §20.2 endpoint corrected to `to=moradin-shrine` (commit `f6a06db`); a new `chk_example_resolution` check resolves every identifier reference in the §20 sketches against declarations of the right sort — it would reject the pre-fix `to=shrine` (a kind, not a locus) and records 23 declared names / 33 references, all resolving.
- **C-002: applied (tighten-assertion).** §15.2 gained a "Measure keys" definition (`measure=<name>` in the integral payload; "the single payload key v0.2 tools read"; missing or mismatched keys ⇒ GLN-015); §18.1 carries the matching exception clause; §21 C4 and the §20.1 note reworded to the same semantics; `chk_combination_laws` now asserts the definition needle.
- **C-003: applied (tighten-assertion).** The unit record now verifies design notes **per chapter** (10/10, each notes=1 R=1 A=1 S=1), enumerates the 8 registry IDs and the 9 checklist rows, and adds a complete Assertion Inventory (exact needles for all 20 checks).
- **C-004: applied (tighten-assertion).** §21 C8 now names its rule — "GLN-001 (unresolved references, §6)" — and is accept/reject-framed ("anything unresolved is reported, never guessed"); all three `§14.4.4` citations normalized to `§14.4 item 4`; `chk_cross_refs` records the full 49-reference set (all resolving) and 32/32 subsections.
- **C-005: applied (tighten-assertion).** Headline reconciled to the enumerated set — now genuinely **20/20** (19 original + `chk_example_resolution`); the check-implementation corrections are described concretely (wrap-normalization for `chk_status_header`/`chk_duality_clause`; `chk_strata` needle paraphrase); full assertion inventory recorded; no "representative" gaps remain.

### Round 2 — verification re-review: all concerns RESOLVED

- C-001 RESOLVED — SPEC §20.2 now reads `edge door from=great-hall to=moradin-shrine`, and `chk_example_resolution` resolves `frame`→globus, edge-kind→edgekind, `from=`/`to=`→**locus**, nest parent/child→kind, `kind=`/`aspect=`/`@`-refs→declarations, so the pre-fix `to=shrine` (a declared kind, not a locus) could not have passed it; the recorded "23 declared names; 33 references" reconciles with an independent count (24 declarations → 23 distinct names; 33 references = 14 Earth + 19 dungeon, all resolving).
- C-002 RESOLVED — §15.2 defines "Measure keys" (`measure=<name>` in the integral payload; "the single payload key v0.2 tools read"; missing/mismatched ⇒ GLN-015), §18.1 carries the matching exception clause, §21 C4 reads "missing or mismatched `measure=` keys", and §20.1's note states the same semantics — the four sites are mutually consistent and the GLN-015 check is purely syntactic (key present; one shared quantity name), implementable without evaluating integrals.
- C-003 RESOLVED — `chk_design_notes` is chapter-bound ("verified **per chapter** (10/10 chapters; each notes=1 R=1 A=1 S=1)"), `chk_registry` enumerates GLN-012…GLN-019, `chk_conformance_checklist` covers the 9 rows with per-row section + rule references, and the Assertion Inventory records exact needles for all 20 checks — the evidence is item-level.
- C-004 RESOLVED — §21 C8 now carries "GLN-001 (unresolved references, §6)" with source "§18.3, §6"; all three `§14.4.4` citations (§17.2, §19.3 GLN-019 row, §21 C2) are normalized to `§14.4 item 4` (zero `14.4.4` occurrences remain); `chk_cross_refs` records 49 unique refs — independently reproduced — and 32/32 subsections §13.1–§20.3.
- C-005 RESOLVED — header reads "20/20 named checks green" and the file enumerates exactly 20 rows (19 original + `chk_example_resolution`); the two check-implementation corrections are described concretely; the full Assertion Inventory is present.
- New concerns: none — amendments internally consistent (fix diff `a7683d5..f6a06db` touches only the C-001/C-002/C-004 sites; `git diff f665e62..HEAD -- SPEC.md` still shows exactly the two permitted hunks `@@ -1,8 +1,14 @@` and `@@ -242,3 +248,746 @@`; §1–§12 byte-identical).

## Confidence

clean
