# Sprint 1 — Unit Test Results (structural checks over SPEC.md)

- **Head SHA tested:** `f6a06dba5dbdd75a1bb2c872c934f84ac460dcf27bbd1e9d5183140281862525` (includes the test-critique defect fixes C-001/C-002/C-004; earlier sweep at `a7683d52…` covered the pre-fix spec)
- **Canonical runner:** `cargo test` (same command set as `.github/workflows/sprint-loops-ci.yml`); structural checks are whitespace-normalized assertions over `SPEC.md` run in PowerShell — exact needles in the Assertion Inventory below.
- **Executed:** 2026-12-31T21:40:49Z (full 20-check sweep; suite re-run at same head).
- **Result:** **20/20 named checks green**; suite 41/41; zero failures.
- **Check-implementation corrections during verification (no spec defect):** two checks failed on the first unnormalized sweep for needle artifacts — `chk_status_header` and `chk_duality_clause` matched across line wraps (fixed by normalizing `\s+` → space), and `chk_strata`'s needle was paraphrased ('sort names are reserved' → actual text 'names are reserved'). All three were check-side corrections; none required a spec change.
- **Defect fixes from the test critique (SPEC.md, commit `f6a06db`):** C-001 dungeon edge endpoint `to=shrine` → `to=moradin-shrine`; C-002 measure-key definition (§15.2 "Measure keys", §18.1 exception clause, §21 C4 wording); C-004 §21 C8 rule ID (GLN-001) + `§14.4.4` → `§14.4 item 4` normalization (three sites).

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
| chk_combination_laws | Atomic loci; closed law set (`disjoint-union`, `additive-measure`, `topological-join`, `sequence`); operation semantics incl. the `measure=` key definition; GLN-015; order-independence | PASS |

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
| chk_registry | Exactly 8 unique registry rows GLN-012…GLN-019 in §19.3 (IDs enumerated: GLN-012, GLN-013, GLN-014, GLN-015, GLN-016, GLN-017, GLN-018, GLN-019); GLN-001…GLN-011 unchanged in Part I | PASS |

## T-109 — §20 worked examples

| Check | Proves | Result |
|-------|--------|--------|
| chk_examples | Earth + dungeon sketches in glob/loc separation; self-contained; `examples/` stay v0.1 pending INT-0003 | PASS |
| chk_examples_multi_parameter | ≥3 declared parameters; `@flood-level`/`@torch-fuel` guards; combination-law demonstration (`combine=additive-measure`) | PASS |
| chk_example_resolution | Every identifier reference in the §20 sketches resolves to a declaration of the right sort (23 declared names; 33 references; kind= → kind, aspect= → aspect, from/to= → locus, nest parent/child= → kind, frame → globus, @-refs → param) — added per test-critique C-001 | PASS |

## T-110 — §21 conformance checklist

| Check | Proves | Result |
|-------|--------|--------|
| chk_conformance_checklist | 9 checklist rows C1–C9 covering versioning, placement, binding, laws, parameters, identity, crossref, determinism, v0.1 preservation; each row carries section + rule reference | PASS (9 rows) |

## T-111 — §22 appendix

| Check | Proves | Result |
|-------|--------|--------|
| chk_prior_art | Coq/Urbit incumbents; GPX/localization incumbents; keep-names decision; rejected alternatives (`.globus`/`.loci`, `.glb`, `.gln`) | PASS |

## T-112 — consistency pass

| Check | Proves | Result |
|-------|--------|--------|
| chk_design_notes | Every chapter §13–§22 carries exactly one `Design notes` block with Rationale/Alternatives/Sources — verified **per chapter** (10/10 chapters; each notes=1 R=1 A=1 S=1) | PASS |
| chk_cross_refs | All 49 unique cited §-references resolve (Part I §1–§12 and Part II §13–§22 families; 32/32 subsections §13.1–§20.3 present); GLN refs ⊆ GLN-001…GLN-019 | PASS |
| chk_part1_frozen | `git diff f665e62..HEAD -- SPEC.md` shows exactly 2 hunks: header region (title+status) and the Part II insertion; §1–§12 body untouched | PASS (`@@ -1,8 +1,14 @@`, `@@ -242,3 +248,746 @@`) |

## Assertion Inventory (exact needles per check; whitespace-normalized: `\s+` → single space)

- **chk_status_header:** `GLN v0.2 definition (INT-0002)` · `durable home` · `Part I (§1–§12) is the realized v0.1 profile (INT-0001)` · `Part II (§13–§22) defines v0.2`
- **chk_two_file_kinds:** `` `.glob` — a **Globus** `` · `` `.loc` — a **Locus** `` · `valid **only under exactly one globus**`
- **chk_duality_clause:** `indefinite ranges or discontinuities` · `not derivable` · `when presented with it`
- **chk_part2_structure:** the ten §13–§22 chapter headings (titles as listed in the schema tree of the build plan)
- **chk_strata:** `type of type, then by the aspect they describe` · `names are reserved` · `GLN-019` · `strict refinement`
- **chk_combination_laws:** `` `disjoint-union` `` · `` `additive-measure` `` · `` `topological-join` `` · `` `sequence` `` · `GLN-015` · `order-independent` · `` measure=` is the single payload key ``
- **chk_evolution_params:** `zero, one, or many` · `conventional` · `GLN-016` · `conjunctive` · `deferred`
- **chk_composition:** `GLN-013` · `GLN-014` · `GLN-017` · `**Anchor.**` · `acyclic` · `self-reference`
- **chk_determinism:** `canonical form` · `SHA-256` · `GLN-018` · `deterministic generator` · `under replay` · `stable`
- **chk_versioning:** `version=0.2` · `GLN-012` · `remain valid` · `MUST NOT silently ignore`
- **chk_registry:** rows `^\| GLN-01[2-9] \|` — count = 8 and 8 unique
- **chk_examples:** `### 20.1` · `### 20.2` · `globus earth version=0.2` · `globus underdark version=0.2` · `frame earth` · `frame underdark` · `pending INT-0003`
- **chk_examples_multi_parameter:** `param torch-fuel` · `param flood-level` · `@flood-level` · `@torch-fuel` · `combine=additive-measure`
- **chk_example_resolution:** resolver over §20's indented sketch lines — declares globus/kind/aspect/param/locus/edgekind names; resolves frame/edge-kind/edge-endpoint/nest-rule/kind=/aspect=/@-references
- **chk_conformance_checklist:** rows `^\| C[1-9] \|` — count = 9
- **chk_prior_art:** `Coq emits` · `Urbit distributes` · `GPX` · `localization string` · `` Keep `.glob` and `.loc` `` · `` `.globus` / `.loci` `` · `` `.glb` `` · `` `.gln` ``
- **chk_design_notes:** per-chapter counter over §13–§22 (each requires notes=1, Rationale=1, Alternatives=1, Sources=1)
- **chk_cross_refs:** extraction of `§[0-9][0-9.]*` (49 unique) + subsection existence `^### <n> ` for the 32 subsections 13.1–20.3
- **chk_part1_frozen:** `git diff f665e62 HEAD -- SPEC.md | grep ^@@` — exactly the two permitted hunks
- **chk_v01_pin / chk_suite_regression:** `cargo test --test spec_conformance`; `cargo fmt --check`; `cargo clippy --all-targets -- -D warnings`; `cargo test`
