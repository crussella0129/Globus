# Sprint 1 — Unit Test Results (structural checks over SPEC.md)

- **Head SHA tested:** `a7683d52766cb510a5f5c1c2a1e9d3206b64a70a396bb2feaec7569f99966228`
- **Canonical runner:** `cargo test` (same command set as `.github/workflows/sprint-loops-ci.yml`); the structural checks are whitespace-normalized `Contains` assertions over `SPEC.md` run in PowerShell (commands recorded below).
- **Executed:** 2026-12-31T21:31:44Z (structural sweep 21:31–21:33Z; suite re-run at same head).
- **Result:** 20/20 named checks green; zero content changes required during verification (one needle correction in the check implementation — wrapped-prose normalization — no spec defect).
- **Method note:** prose is line-wrapped, so each check normalizes `\s+` → single space before matching; check needs are the exact phrases from `test-plan.md` §Unit Tests.

## Cross-cutting structural checks

| Check | Proves (EARS clause) | Result |
|-------|----------------------|--------|
| chk_part2_structure | Ordered Part II headings §13–§22 present with intended titles (T-102–T-111) | PASS |
| chk_v01_pin | `cargo test --test spec_conformance` green at tested head — v0.1 pin survives | PASS (2 passed) |

## T-102 — §13 file kinds and duality

| Check | Proves | Result |
|-------|--------|--------|
| chk_status_header | Title line + status block identify GLN v0.2 (INT-0002), preserve "durable home" + INT-0001 anchor, declare Part I = realized v0.1 profile | PASS |
| chk_two_file_kinds | §13 defines exactly `.glob` (Globus) and `.loc` (Locus); binding "valid only under exactly one globus" | PASS |
| chk_duality_clause | Satisfaction-vs-reconstruction clause incl. "indefinite ranges or discontinuities" and "not derivable" | PASS |

## T-103 — §14 type strata

| Check | Proves | Result |
|-------|--------|--------|
| chk_strata | Sorts → kinds → aspects in order; "type of type, then by the aspect they describe"; names reserved; per-stratum rules; GLN-019; strict refinement | PASS |

## T-104 — §15 atomic loci and combination laws

| Check | Proves | Result |
|-------|--------|--------|
| chk_combination_laws | Atomic loci; closed law set (`disjoint-union`, `additive-measure`, `topological-join`, `sequence`); GLN-015; order-independence | PASS |

## T-105 — §16 evolution parameters

| Check | Proves | Result |
|-------|--------|--------|
| chk_evolution_params | Declared dimensions, zero-to-many; `proper-time` conventional (non-reserved); GLN-016; conjunctive guards; evaluation deferred | PASS |

## T-106 — §17 composition and cross-Globus references

| Check | Proves | Result |
|-------|--------|--------|
| chk_composition | Binding GLN-013; cross-file duplicates GLN-014; crossref anchor/self-reference/acyclicity GLN-017; resolution deferred | PASS |

## T-107 — §18 determinism and generation semantics

| Check | Proves | Result |
|-------|--------|--------|
| chk_determinism | Canonical form; SHA-256 identity GLN-018; total resolution; stable diagnostics; deterministic-generator denotation over replay | PASS |

## T-108 — §19 versioning and registry

| Check | Proves | Result |
|-------|--------|--------|
| chk_versioning | `version=0.2` declaration; absence ⇒ v0.1; GLN-012; compatibility statement; refuse-don't-ignore rule | PASS |
| chk_registry | Exactly 8 unique registry rows GLN-012…GLN-019 in §19.3; GLN-001…GLN-011 unchanged in Part I | PASS (rows: GLN-012,013,014,015,016,017,018,019) |

## T-109 — §20 worked examples

| Check | Proves | Result |
|-------|--------|--------|
| chk_examples | Earth + dungeon sketches in glob/loc separation; self-contained; `examples/` stay v0.1 pending INT-0003 | PASS |
| chk_examples_multi_parameter | ≥3 declared parameters; `@flood-level`/`@torch-fuel` guards; combination-law demonstration (`combine=additive-measure`) | PASS |

## T-110 — §21 conformance checklist

| Check | Proves | Result |
|-------|--------|--------|
| chk_conformance_checklist | 9 checklist rows C1–C9 covering versioning, placement, binding, laws, parameters, identity, crossref, determinism, v0.1 preservation | PASS (9 rows) |

## T-111 — §22 appendix

| Check | Proves | Result |
|-------|--------|--------|
| chk_prior_art | Coq/Urbit incumbents; GPX/localization incumbents; keep-names decision; rejected alternatives (`.globus`/`.loci`, `.glb`, `.gln`) | PASS |

## T-112 — consistency pass

| Check | Proves | Result |
|-------|--------|--------|
| chk_design_notes | Every chapter §13–§22 carries exactly one `Design notes` block with Rationale/Alternatives/Sources | PASS (10 chapters, 10 blocks, R/A/S = 1/1/1 each) |
| chk_cross_refs | All cited §refs resolve (33 unique refs); 32 subsections 13.1–20.3 present; GLN refs ⊆ GLN-001…019 | PASS |
| chk_part1_frozen | `git diff f665e62..HEAD -- SPEC.md` shows exactly 2 hunks: header region (title+status) and Part II insertion; §1–§12 body untouched | PASS (`@@ -1,8 +1,14 @@`, `@@ -242,3 +248,738 @@`) |

Commands (representative, run at the tested head from the project root):

```powershell
$spec = (Get-Content SPEC.md -Raw) -replace '\s+',' '
$spec.Contains('Part I (§1–§12) is the realized v0.1 profile (INT-0001)')   # chk_status_header needle
(Select-String -Path SPEC.md -Pattern '^\| GLN-01[2-9] \|').Count           # chk_registry: expect 8
(Select-String -Path SPEC.md -Pattern '^\| C[1-9] \|').Count                # chk_conformance_checklist: expect 9
(Select-String -Path SPEC.md -Pattern '^### Design notes').Count            # expect 10
git diff f665e62 HEAD -- SPEC.md | Select-String '^@@'                      # expect 2 permitted hunks
```
