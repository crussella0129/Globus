# Sprint 1 — Integration Test Results

- **Head SHA tested:** `f6a06dba5dbdd75a1bb2c872c934f84ac460dcf27bbd1e9d5183140281862525` (post test-critique fixes C-001/C-002/C-004; pre-fix sweep at `a7683d52…` recorded in the Test phase log)
- **Executed:** 2026-12-31T21:40:49Z (suite + Book gates at the same head).
- **Result:** all green; zero failures.

## chk_ac_traceability — INT-0002 acceptance criteria vs artifacts

| AC | Artifact at tested head | Verdict |
|----|-------------------------|---------|
| AC1 — Part II chapters (duality, strata, combination laws, evolution, composition, determinism, versioning) | SPEC.md §13–§19 (+ §20 examples, §21 checklist, §22 appendix) — `chk_part2_structure` PASS | **covered** |
| AC2 — every normative decision carries Design notes (rationale, alternatives, sources) | 10/10 chapters, each exactly one block, R/A/S labels — `chk_design_notes` PASS (per-chapter, not total-only); sources cite `duality-survey.md`/`extension-prior-art.md` or record explicit arguments | **covered** |
| AC3 — Earth + dungeon re-expressed as glob + atomic locus; ≥1 multi-parameter example | §20.1 (Earth: glob + 2 `.loc` sketches), §20.2 (dungeon: glob + 3 `.loc` sketches, 3 params, `@`-guards) — `chk_examples`, `chk_examples_multi_parameter`, **`chk_example_resolution`** PASS (33 references resolve; C-001 defect fixed at this head) | **covered** |
| AC4 — extension prior art + naming decision recorded | §22 appendix + `extension-prior-art.md` artifact — `chk_prior_art` PASS | **covered** |
| AC5 — registry extended GLN-012+; v0.1 compatibility explicit | §19.3 (8 rows, unique, enumerated), §19.2 compatibility, Part I registry untouched — `chk_registry`, `chk_versioning`, `chk_v01_pin` PASS | **covered** |
| AC6 — conformance checklist for INT-0003 | §21 C1–C9, each traced to section + rule reference + accept/reject outcome (C8 rule column corrected to GLN-001 at this head) — `chk_conformance_checklist` PASS | **covered** |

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

## Test-critique defect fixes included at this head

- **C-001 (spec defect):** §20.2 `edge door from=great-hall to=shrine` targeted the *kind* `shrine`; fixed to `to=moradin-shrine`, and `chk_example_resolution` added to the unit suite to guard identifier resolution across the sketches.
- **C-002 (spec gap):** `additive-measure`'s measure key now defined (§15.2 "Measure keys": `measure=<name>` placement and tool-reading exception; §18.1 exception clause; §21 C4 wording).
- **C-004 (trace gaps):** §21 C8 now carries its rule (GLN-001 per §6); `§14.4.4` citations normalized to `§14.4 item 4` (three sites).

## CI confirmation

- **Head SHA:** `f6a06dba5d…` (spec/verification head; the hosted CI run executed at sprint head
  `73bdd074dc1fc368f66d30876bdd6c6e90837d3f6af0aa09936f2e1580dcd1fd`, whose intervening commits are
  Book records only — SPEC.md is identical)
- **CI run:** [run 53043414861](https://github.com/crussella0129/Globus/actions/runs/53043414861) —
  `completed` / **`success`** (checkout, `cargo fmt --check`,
  `cargo clippy --all-targets -- -D warnings`, `cargo test --all` all green)
- **Local confirmations retained:** per-suite outputs above; full command transcripts in the
  Test phase session log.
