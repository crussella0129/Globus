# Sprint 1 — Integration Test Results

- **Head SHA tested:** `a7683d52766cb510a5f5c1c2a1e9d3206b64a70a396bb2feaec7569f99966228`
- **Executed:** 2026-12-31T21:31:44Z (suite + Book gates at the same head).
- **Result:** all green; zero failures.

## chk_ac_traceability — INT-0002 acceptance criteria vs artifacts

| AC | Artifact at tested head | Verdict |
|----|-------------------------|---------|
| AC1 — Part II chapters (duality, strata, combination laws, evolution, composition, determinism, versioning) | SPEC.md §13–§19 (+ §20 examples, §21 checklist, §22 appendix) — `chk_part2_structure` PASS | **covered** |
| AC2 — every normative decision carries Design notes (rationale, alternatives, sources) | 10/10 chapters, each exactly one block, R/A/S labels — `chk_design_notes` PASS; sources cite `duality-survey.md`/`extension-prior-art.md` or record explicit arguments | **covered** |
| AC3 — Earth + dungeon re-expressed as glob + atomic locus; ≥1 multi-parameter example | §20.1 (Earth: glob + 2 `.loc` sketches), §20.2 (dungeon: glob + 3 `.loc` sketches, 3 params, `@`-guards) — `chk_examples`, `chk_examples_multi_parameter` PASS | **covered** |
| AC4 — extension prior art + naming decision recorded | §22 appendix + `extension-prior-art.md` artifact — `chk_prior_art` PASS | **covered** |
| AC5 — registry extended GLN-012+; v0.1 compatibility explicit | §19.3 (8 rows, unique), §19.2 compatibility, Part I registry untouched — `chk_registry`, `chk_versioning`, `chk_v01_pin` PASS | **covered** |
| AC6 — conformance checklist for INT-0003 | §21 C1–C9, each traced to section + rule ID + accept/reject outcome — `chk_conformance_checklist` PASS | **covered** |

## chk_suite_regression — canonical runner at tested head

| Gate | Command | Result |
|------|---------|--------|
| Format | `cargo fmt --check` | PASS (exit 0) |
| Lint | `cargo clippy --all-targets -- -D warnings` | PASS (exit 0) |
| v0.1 pin | `cargo test --test spec_conformance` | PASS (2 passed; 0 failed) |
| Full suite | `cargo test` | PASS — 8 suite results, 41 tests, 0 failures (lib 27, bin 1, ci_workflow 2, cli 2, fixture_suite 2, golden_examples 5, spec_conformance 2, doc 0) |

Baseline for comparison: identical 41/41 at `f665e62` (pre-sprint) — no regression from a
documentation-only change set.

## chk_book_valid — Book gates

| Gate | Command | Result |
|------|---------|--------|
| Book structure/intents | `check-book.sh .` | `valid v2 Book (3 intent chapters)` |
| Committed state | `check-tracked.sh` | `Book is fully committed` |

## CI confirmation

- **Head SHA:** `a7683d5276…`
- **CI run:** hosted CI (`sprint-loops-ci.yml`) executes on push to `dev` — the push occurs at the Loop checkpoint; run URL/conclusion to be recorded here as an addendum when the checkpoint opens. Sprint 0 recorded the same pattern (hosted-CI caveat); local canonical-runner confirmations above are complete at the tested head.
- **Local confirmations retained:** per-suite outputs above; full command transcripts in the Test phase session log.
