# Sprint 2 Unit Test Results

## Tested head and canonical runner environment

- **Tested implementation head SHA:** `995a98d9b608ee291e41a1a483dd586468d6eb06994eb877db1febbdf73c21da`
  (commit `995a98d Test critique round 1: tighten identifier_declared_in_sources ...`; all Build tasks
  T-201…T-211, their evidence backfills, and the test-critic C-003 source-check hardening are committed
  in this head. Subsequent Test phase commits add only committed verification logs/transcripts, result docs,
  critiques, `test-report.md`, intent Test evidence links, and post-checkpoint CI confirmations.)
- **Rust toolchain:** host default `cargo`/`rustc` (stdlib-only project, no new Cargo dependencies).
- **Lean toolchain:** `leanprover/lean4:v4.37.1` (`Lean 4.37.1`, commit `6be762c4573d467cf3159beda61a8e74cc269a36`),
  invoked via **real toolchain `bin/`** prepended to `PATH` (no elan proxy resolution needed during builds).
  - Windows: `C:\Users\charl\.elan\toolchains\leanprover--lean4---v4.37.1\bin`
  - WSL: `/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1/bin` (WSL2 Ubuntu 26.04, native ext4 builds).
- **Canonical runners executed:** `scripts/verify-cross-os.sh` in default dual mode, plus single-OS
  modes captured in clean per-OS logs:
  - `docs/sprints/s2/sprint-tests/windows-verification.log` (exit 0, `WINDOWS_OK`)
  - `docs/sprints/s2/sprint-tests/wsl-verification.log` (exit 0, `WSL_OK`)

## Per-suite Rust results (identical on Windows native and WSL ext4)

Both `windows-verification.log` and `wsl-verification.log` report:
- `cargo fmt --check` → exit 0.
- `cargo clippy --all-targets -- -D warnings` → exit 0, zero warnings.
- `cargo test --all` (with `GLOBUS_REQUIRE_LEAN=1` exported so Lean conformance tests never skip):

| Test target | Passed | Failed |
|-------------|--------|--------|
| `src/lib.rs` (unit tests) | 27 | 0 |
| `src/main.rs` (unit tests) | 1 | 0 |
| `tests/ci_workflow.rs` | 5 | 0 |
| `tests/cli.rs` | 2 | 0 |
| `tests/cross_platform_paths.rs` | 3 | 0 |
| `tests/fixture_suite.rs` | 2 | 0 |
| `tests/golden_examples.rs` | 5 | 0 |
| `tests/lean_conformance.rs` | 6 | 0 |
| `tests/lean_package_layout.rs` | 3 | 0 |
| `tests/lean_traceability.rs` | 4 | 0 |
| `tests/spec_conformance.rs` | 2 | 0 |
| `tests/spec_v02_canonical.rs` | 5 | 0 |
| `Doc-tests globus` | 0 | 0 |
| **`cargo test --all` total (per OS)** | **65** | **0** |

Each script also runs an explicit extra `GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance`
immediately after `cargo test --all` (adding 6 more passing executions of `lean_conformance` per OS,
so raw `test result:` lines in each log sum to 71 pass lines across 13 non-doctest `Running` blocks + doc-tests;
`65 + 6 = 71`, `lean_conformance` runs twice intentionally for the explicit strict E-1 check).
Both logs contain **`SKIP notice` count = 0**, proving no Lean conformance test skipped on either OS.

## Lean executable build / runtime test / kernel / axiom suite results

Identical green results in `windows-verification.log` and `wsl-verification.log` (and in WSL direct
invocations of `globus-lean-audit` with `LEAN_PATH` unset and toolchain bin removed from `PATH`):

| Command (run in `lean/` unless noted) | Result | Evidence |
|---------------------------------------|--------|----------|
| `lake build` | exit 0 (`Build completed successfully`) | Library `Globus` (7 modules) + executables `globus-lean`, `globus-lean-tests`, `globus-lean-audit` all built on Windows and WSL |
| `lake exe globus-lean-tests` | exit 0 | 4 named suites pass: `suite runCombineLawTests: passed`, `suite runCanonicalTests: passed`, `suite runSha256Tests: passed`, `suite runChecksTests: passed`, final `all tests passed` |
| `lake exe globus-lean-audit` | exit 0 | `audited 913 Globus declarations: all axiom-clean (26 required theorems present)` (allowlist `{propext, Classical.choice, Quot.sound}`; rejects `sorryAx` and native-decide axioms) |
| `lake exe globus-lean-audit --self-test` | exit 0 | `audit self-test passed` (rejects real `collectAxioms` axiom set of `sorryAx` and non-allowlisted native-decide axiom, accepts standard three) |
| Direct `./.lake/build/bin/globus-lean-audit` (WSL, `LEAN_PATH` unset, clean PATH) | exit 0 | `audited 913 Globus declarations: all axiom-clean` (2 occurrences of `all axiom-clean` and 2 of `audit self-test passed` in WSL log) |
| Direct `./.lake/build/bin/globus-lean-audit.exe` (Windows, `lean`/`elan` stripped from PATH) | exit 0 | Verified during T-206/T-207 boundary runs (`resolveSysroot` fallback) |
| `lake env leanchecker Globus Globus.Types Globus.Combine Globus.Sort Globus.Sha256 Globus.Canonical Globus.Checks Globus.Parse` | exit 0 | Independent kernel re-check passes on all 8 library modules on Windows and WSL |

## Complete EARS → named test coverage table (all 37 EARS clauses)

Every EARS tag from locked `build-plan.md` maps to named executed tests below; all passed on the tested head.

| EARS clause | Executed named test(s) | Channel | Result |
|-------------|-----------------------|---------|--------|
| `T-201/E-1` | `test_lean_toolchain_pinned_lf`; `check_lake_build_smoke` (Windows & WSL `lake build`); Lean `lake build` step in `verify-cross-os.sh` | Rust + Lean build | pass |
| `T-201/E-2` | `test_gitattributes_enforces_lf_for_scripts_and_lean` | Rust | pass |
| `T-201/E-3` | `test_gitignore_ignores_lake_dir` | Rust | pass |
| `T-202/E-1` | `test_spec_canonical_total_tiebreak_and_labels`; `test_spec_v01_strings_still_intact`; `tests/spec_conformance.rs` (`test_spec_defines_required_primitives`, `test_spec_records_format_rationale`) | Rust | pass |
| `T-202/E-2` | `test_spec_canonical_frame_placement_rule` | Rust | pass |
| `T-202/E-3` | `test_spec_identity_no_renaming_claim` (checks both forbidden strings absent and all 4 markers present in both SPEC §18.2 and README bullet) | Rust | pass |
| `T-202/E-4` | `test_spec_host_path_cross_platform_rules` (slash separator, backslash/`..` prohibition, `GLN-014` case-collision, `CON`/`PRN`/`NUL` reserved device names) | Rust | pass |
| `T-203/E-1` | `check_combine_theorems_build_and_axioms` (`lake build` + `leanchecker Globus Globus.Types Globus.Combine` + `#print axioms` sweep on 10 theorems — all axioms ⊆ allowlist; re-enforced by `globus-lean-audit` 913-decl audit incl. required theorems) | Lean build/kernel/axiom | pass |
| `T-203/E-2` | `GlobusTest.testCombineLegalityAcceptReject` (via `runCombineLawTests` in `lake exe globus-lean-tests`: `du-disjoint-ok`, `du-overlap-gln015`, `am-matching-key-sum`, `am-mismatched-key-gln015`, `am-missing-key-gln015`, `tj-no-measure-required-ok`, `seq-ordered-a-b`, `seq-ordered-b-a`) + kernel `tj_sample_membership` | Lean runtime + kernel theorem | pass |
| `T-203/E-3` | `GlobusTest.testDefaultLawResolution` (`runCombineLawTests`: default disjoint-union, four keywords, two invalid strings → `none`) | Lean runtime | pass |
| `T-204/E-1` | `check_canonical_theorems_build_and_axioms` (`lake build` + `leanchecker` + axiom sweep on `canonical_perm_invariant`, `canonical_presentation_irrelevant`, `contentIdentity_perm_invariant`, `eolNormalize_toCRLF`, `naive_sortName_not_invariant`, `renaming_not_invariant` — all only `propext`/`Classical.choice`/`Quot.sound`); `GlobusTest.testEolNormalizeCrlfRoundtrip`; `GlobusTest.testNaiveAndRenamingCounterexamples` | Lean theorem + runtime | pass |
| `T-204/E-2` | `GlobusTest.testCanonicalPermutationExamples` (`runCanonicalTests`: reversed full list, two-host permutation, two-edge permutation, `combine=` default materialization, `.loc` fixed `frame` first line, dynamics arg/action canonical sorting stability) + kernel `canonical_perm_invariant` / `canonicalFileBytes_perm_invariant` | Lean runtime + kernel theorem | pass |
| `T-204/E-3` | `GlobusTest.testSha256FipsVectors` (`five-vectors-pass` + 5 explicit vectors incl. `""`, `"abc"`, 56-byte FIPS string, 56-`'a'`, 64-`'a'`) and `GlobusTest.testContentIdentityFormat` (`prefix-sha256`, `length-71`, `lowercase-hex-chars`, `permutation-invariant-id`) in `runSha256Tests` | Lean runtime | pass |
| `T-205/E-1` | `check_checks_theorems_build_and_axioms` (`closedWorldOk_sound`, `stratificationOk_sound`, `paramRefsOk_sound`, `allGuards_conj`, `allGuards_order_invariant` axiom-clean in sweep + `globus-lean-audit`); `GlobusTest.testClosedWorldAndStratificationRuntime` (10 checks); `GlobusTest.testParamAndGuardRuntime` (6 checks) | Lean theorem + runtime | pass |
| `T-205/E-2` | `check_checks_theorems_build_and_axioms` (`checkAllAcyclic_sound`, `validateV01_no_gln005_acyclic` axiom-clean); kernel `self_loop_rejected_decidable` and `two_cycle_rejected_decidable` compiled by `lake build` and checked by `globus-lean-audit` (`by decide` proofs, allowed axioms only); `GlobusTest.testCycleWitnessesRejected` (7 checks) | Lean theorem + runtime | pass |
| `T-205/E-3` | Kernel `tarski_frame_not_unique` (axiom set `[propext]` only) + `GlobusTest.testTarskiFrameNonUnique` (`frames-differ`, `both-satisfy-loci`) | Lean theorem + runtime | pass |
| `T-206/E-1` | `check_all_lean_targets_build` (Windows `lake build` 42 jobs and WSL `lake build` 42 jobs; `test_lean_toolchain_pinned_lf`; `test_lean_audit_cli_and_self_test` verifies built audit binary runs) | Lean build + Rust CLI check | pass |
| `T-206/E-2` | `check_globus_lean_tests_runner` (`lake exe globus-lean-tests` exit 0 on both OSes, prints 4 `suite <name>: passed` lines + `all tests passed`); `GlobusTest.testHarnessFailsOnFalse` (inside `runChecksTests`: `failuresOf` non-empty on false entry, empty on all-true) | Lean runtime | pass |
| `T-206/E-3` | `test_lean_axiom_audit_passes_on_project` (`lake exe globus-lean-audit` exit 0, `913 Globus declarations: all axiom-clean`, >50 check enforced in binary); `test_axiom_audit_rejects_sorry_negative_probe` (`--self-test` exit 0); `GlobusTest.testAxiomAllowlistPredicate` (4 `Bool` assertions in `runChecksTests`); `test_lean_audit_cli_and_self_test` (Rust wrapper running both via `withAuditBinary` with `GLOBUS_REQUIRE_LEAN=1`) | Lean executable + Rust wrapper | pass |
| `T-206/E-4` | `check_t206_cli_smoke` (committed transcript `cli-smoke-windows.log`: all 4 smoke checks passed on Windows: `earth.glob` exit 0 `ok`; missing-kind temp file exit 1 stderr `GLN-003`; `globus BadName` exit 2 on both Lean and Rust; LF vs CRLF `earth.glob` `--identity` exit 0 with equal `sha256:8d30842dcf52499f9b40079fd791fbed1508756a44966e1b3def9dc54b8d70aa`); kernel `parseAndCanonicalId_crlf_eq_lf` (compiled + in audit required list); `test_lean_cli_exit_and_output_contract` and `test_conformance_lf_crlf_content_identity_equal` (live, unskipped under `GLOBUS_REQUIRE_LEAN=1`) | Shell smoke + kernel theorem + Rust live tests | pass |
| `T-206/E-5` | `check_leanchecker_passes` (`lake env leanchecker` with exact 8-module list exit 0 on Windows and WSL); CI simulation of identical `leanchecker` step in clean Linux workspace also exit 0 | Kernel checker | pass |
| `T-207/E-1` | `test_conformance_corpus` (live on Windows & WSL under `GLOBUS_REQUIRE_LEAN=1`, 0 skips: asserts 18 files, exit-code and rule-ID set parity per file); `test_lean_cli_exit_and_output_contract` (live: earth exit 0 `ok`, gln003 exit 1 `GLN-003`, syntax-error exit 2 both); plus independent bash 18-file cross-check (18/18 PASS — committed transcript `cli-crosscheck-windows.md`, also in `e2e-tests.md`) | Rust conformance + bash E2E | pass |
| `T-207/E-2` | `test_conformance_expected_rule_sets` (runs even without Lean binary; asserts exact rule-ID sets for 3 valid `{}` files and 15 invalid singleton files covering all 10 active v0.1 rules incl. GLN-006, GLN-007, GLN-010) | Rust | pass |
| `T-207/E-3` | `test_conformance_requires_lean_binary_when_env_set` (injected missing path: `Err` + closure not called for `requireLean=true`; `Ok(GateOutcome::Skipped)` + closure not called for `requireLean=false`; `Ran` + closure called on existing path; source checks `withBinaryGate` body free of `GITHUB_ACTIONS`/`env::var("CI")`, `env_require_lean` reads `GLOBUS_REQUIRE_LEAN` == `"1"`); `test_lean_audit_cli_and_self_test` exercises `withAuditBinary` gate | Rust | pass |
| `T-207/E-4` | `test_conformance_lf_crlf_content_identity_equal` (live on Windows & WSL with `GLOBUS_REQUIRE_LEAN=1` — 0 skips — writes LF/CRLF temp copies of `earth.glob` and `valid-full.glob`, asserts all 4 `--identity` runs exit 0 and produce identical `sha256:` strings per pair) | Rust live EOL test | pass |
| `T-208/E-1` | `test_traceability_covers_all_claims_and_rule_ids_once` (28 unique keys `CLAIM-1`…`9`, `GLN-001`…`19` exactly once, valid `Status`, `Status: <value>` label in notes, `SUMMARY.md` link, never reads README) | Rust | pass |
| `T-208/E-2` | `test_traceability_cited_theorems_exist_in_lean_sources` (non-empty `Theorems` on all `MODEL+OPEN` rows, `[]` on `OPEN (labeled)`, all cited identifiers found as `theorem`/`def` in `lean/Globus/*.lean`, `OPEN` rows name `INT-0003`/`reserved`/`aspiration`) | Rust | pass |
| `T-209/E-1` | `test_readme_rung4_column_and_ladder_text` (exact 4 headers, header/separator/9 rows all 4 cells, `Theorems: [` prefix, no backticks in rung-4 cells, `docs/lean-traceability.md` and `INT-0004` links present) | Rust | pass |
| `T-209/E-2` | `test_readme_rung4_column_and_ladder_text` (ladder contains `v4.37.1`, `ubuntu-latest`, `macos-latest`, `Windows`, `WSL2`, `INT-0003`, `not CI-tested`, `BSD`, `other Unix`, `pending`; row 9 still `Aspiration, not a claim`) | Rust | pass |
| `T-209/E-3` | `test_readme_rung4_matches_traceability` (for rows 1–9 exact `assert_eq!` of README `Theorems` list vs `CLAIM-n` doc list and each cited identifier in `lean/Globus` sources) | Rust | pass |
| `T-210/E-1` | `verify_script_runs_windows_checks` / `windows-verification.log` (`--windows-only` exit 0, prints `WINDOWS_OK`, runs Windows fmt/clippy/cargo-test-all/Lean build/tests/audit/self-test/leanchecker/conformance); `test_unix_gate_policy_recorded_in_book_readme` companion hygiene | Script E2E + Rust | pass |
| `T-210/E-2` | `verify_script_runs_wsl_ext4_checks` / `wsl-verification.log` (inner WSL rsync into `$HOME/globus-wsl-verify`, `df -T` confirms `/dev/sdd ext4`, non-`/mnt` path check enforced, exit 0 `WSL_OK`, case-sensitivity probe passed, all WSL suites green); `check_verify_script_structure` (`bash -n` exit 0 in Git Bash) | Script E2E + shell syntax | pass |
| `T-210/E-3` | `test_fixture_paths_no_case_collision_or_reserved_names` (lowercase pairwise uniqueness + device stem blocklist on `examples/` and `tests/fixtures/`); `test_verify_script_lf_only` (zero `0x0D` bytes, exact shebang); verified on ext4 in WSL via `cargo test --all` in `wsl-verification.log` | Rust (Windows + WSL ext4) | pass |
| `T-210/E-4` | `test_unix_gate_policy_recorded_in_book_readme` (`docs/README.md` has `## Standing Unix compatibility gate`, `ubuntu-latest`, `macos-latest`, `WSL`, `Windows`, `INT-0005`) | Rust | pass |
| `T-211/E-1` | Existing unchanged `test_ci_workflow_runs_cargo_test`, `test_ci_workflow_origin_header`; new `test_ci_workflow_matrix_os_coverage` (`ubuntu-latest` + `macos-latest` matrix in each of `rust` and `lean` job blocks — `ci_workflow.rs` 5/5 pass) | Rust | pass |
| `T-211/E-2` | `test_ci_workflow_lean_steps` (verifies manual git clone checkout, `uses: actions/checkout` absent, arch branches & 3 explicit `.zip` names, `uname -m`, `zipfile`/`external_attr`, all 3 full SHA-256 digests, `lean --version` & `lake --version`, `lake build`/tests/audit/leanchecker on `- run:` lines and literal `GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance --test lean_traceability` step); plus clean Linux simulation of the exact extracted install block and all 7 `- run:` steps (`CI_SIM_ALL_STEPS_OK`, exit 0 — committed transcript `ci-sim-linux.log`) | Rust workflow guard + clean Linux step simulation | pass |
| `T-211/E-3` | `test_ci_workflow_manual_checkout_every_job` (`bodies.len() >= 2` non-vacuity; every job contains `git clone -q`, `git checkout -q --force "$GITHUB_SHA"`, `test "$(git rev-parse HEAD)" = "$GITHUB_SHA"`; no `uses: actions/checkout` anywhere); hosted GitHub matrix legs verified at checkpoint push per locked `e2e_hosted_ci_matrices` | Rust workflow guard (hosted CI at checkpoint) | pass (local guard); hosted CI pending checkpoint push |

## Negative-path coverage inventory (error EARS clauses exercised by executed negative tests)

- Combination overlap / missing / mismatched measure key → `GLN-015`: `testCombineLegalityAcceptReject` (`du-overlap-gln015`, `am-mismatched-key-gln015`, `am-missing-key-gln015`); unknown law keyword → `none`: `testDefaultLawResolution`.
- Naive `(sort, name)` sort non-invariance and renaming non-invariance counterexamples: kernel `naive_sortName_not_invariant`, `renaming_not_invariant` (`by decide`) + runtime `testNaiveAndRenamingCounterexamples`.
- Cyclic containment rejected: kernel `self_loop_rejected_decidable`, `two_cycle_rejected_decidable` (`by decide`) + `testCycleWitnessesRejected` (self, 2-cycle, 3-cycle, `checkAllAcyclic` false on non-self cycle).
- Closed-world / kind / aspect / parameter unresolved refs and failing guard conjunction: `testClosedWorldAndStratificationRuntime` (`closed-world-ok-false`, `stratification-ok-false-*`, `validate-undeclared-kind-gln003-no-gln001`, `validate-missing-kind-gln003`, `validate-aspect-gln008`, `validate-parent-gln001`, `validate-nest-kind-gln001`) and `testParamAndGuardRuntime` (`undeclared-param-rejected`, `guards-conjunction-fails-if-one-fails`).
- Axiom allowlist negative probes (real `sorryAx` axioms and non-allowlisted native-decide axiom rejected; `sorry` mixed with allowed axiom rejected): `globus-lean-audit --self-test`, `testAxiomAllowlistPredicate`, `test_lean_audit_cli_and_self_test`.
- Missing Lean binary hard-fail when `GLOBUS_REQUIRE_LEAN=1` and non-silent skip rule: `test_conformance_requires_lean_binary_when_env_set` (injected missing `Path`, closure-never-called verified).
- Parser/CLI error exits: malformed `globus BadName` → exit 2 on both CLIs (`check_t206_cli_smoke`, `test_lean_cli_exit_and_output_contract`); all 15 invalid `.glob` fixtures produce exact expected non-empty rule-ID sets and exit 1 on both Rust and Lean validators (18-file conformance + 15 singleton checks).

## Evidence links to attach in Test phase Loop preparation

- Intended Test evidence link on both verified intents (`INT-0004` and `INT-0005`):
  `[Sprint 2 test report](../sprints/s2/sprint-tests/test-report.md)`.
- `INT-0004` remains `active` during pre-close Loop (per locked `e2e_hosted_ci_matrices`), moving to
  `realized` only in the post-checkpoint commit once all hosted `rust` and `lean` matrix legs are green
  on a pushed head with CI run IDs recorded. `INT-0005` remains `active` (standing gate).
