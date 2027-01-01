# Sprint 2 Integration Test Results

## Tested head and provenance

- **Tested implementation head SHA:** `995a98d9b608ee291e41a1a483dd586468d6eb06994eb877db1febbdf73c21da`
  (includes all T-201…T-211 code/test/script/workflow commits and the C-003 test-hardening commit; only logs/docs/Book records follow).
- **Platforms exercised locally:**
  - **Windows native x86_64** (native Windows host with `MINGW64` Git Bash, `C:\Users\charl\Globus`; Lean toolchain `v4.37.1` Windows build).
  - **WSL2 Ubuntu 26.04 x86_64 on native ext4** (`/home/charles/globus-wsl-verify`, `df -T` reports `/dev/sdd ext4`; kernel `6.6.114.1-microsoft-standard-WSL2`; Lean toolchain `v4.37.1` Linux build; case-sensitive filesystem confirmed by probe).
- **Local canonical runner:** `bash scripts/verify-cross-os.sh` (and per-OS modes) —
  `windows-verification.log` (`--windows-only` exit 0) and `wsl-verification.log` (inner `--inside-wsl` exit 0).
  - Per-OS logs were captured by redirecting **inside** each OS's own bash shell (WSL inner log written to a Linux file inside WSL and copied with `wsl.exe cp`). Reason recorded for reproducibility: redirecting `wsl.exe` stdout and stderr together into one Windows file interleaved/overwrote offsets in `wsl.exe`'s internal multi-pipe multiplexing (cosmetic log corruption only — underlying test exit codes were still 0). The logs saved here are byte-complete and verified.

## Integration suites and outcomes

### 1. Full Lean package composition (`check_full_lean_package_integration`)
- **Tasks/EARS:** `T-206/E-1`, `T-206/E-2`, `T-206/E-3`, `T-206/E-5` — **Result: pass on Windows and WSL**.
- Composes all 7 library modules through root `lean/Globus.lean` (`Types`, `Combine`, `Sort`, `Sha256`, `Canonical`, `Checks`, `Parse`) and all 3 `lean_exe` targets built by default `lake build` (`defaultTargets = ["Globus", "globus-lean", "globus-lean-tests", "globus-lean-audit"]`).
- Chain run in each OS: `lake build` → `lake exe globus-lean-tests` (4 suites pass, `all tests passed`) → `lake exe globus-lean-audit` (913 `Globus` namespace declarations audited, axiom allowlist clean, 26 required theorems present — including cross-module theorems `parseAndCanonicalId_crlf_eq_lf` from `Parse.lean` and `canonical_perm_invariant` from `Canonical.lean`) → `lake exe globus-lean-audit --self-test` → `lake env leanchecker` on all 8 explicit library modules. Every stage exit 0.

### 2. Cross-language conformance pipeline (`test_conformance_corpus` + live conformance under strict flag)
- **Tasks/EARS:** `T-207/E-1`, `T-207/E-2`, `T-207/E-3`, `T-207/E-4`, `T-206/E-4` — **Result: pass on Windows and WSL (zero skips)**.
- `tests/lean_conformance.rs` (6 tests) runs both the Cargo-built `globus` binary (`CARGO_BIN_EXE_globus`) and Lake-built `globus-lean` binary as real OS processes over all 18 corpus `.glob` files, plus temp LF/CRLF pairs and CLI exit/output checks, plus `globus-lean-audit` and `--self-test` subprocesses:
  - `test_conformance_corpus`: 18 files, exit code (0/1) and unique rule-ID `BTreeSet` parity on every file.
  - `test_conformance_expected_rule_sets`: exact expected sets on all 18 files from Rust (`{}` on 3 valid files; exact singleton on 15 invalid files — every active v0.1 rule ID GLN-001…GLN-008, GLN-010, GLN-011 exercised and matched across Rust and Lean via the corpus test).
  - `test_conformance_lf_crlf_content_identity_equal`: LF vs CRLF temp copies produce identical `sha256:` identity strings on `--identity`.
  - `test_lean_cli_exit_and_output_contract`: exit 0 `ok` on valid, exit 1 `GLN-003` on missing kind, exit 2 on syntax error (matching Rust exit 2).
  - `test_lean_audit_cli_and_self_test`: runs compiled `globus-lean-audit` and `--self-test` via Rust `Command` under the inherited script `PATH` (which includes toolchain `bin/`). Attribution note (per test-critique C-001): the **no-`lean`-on-`PATH` / `LEAN_PATH`-unset `resolveSysroot` fallback** is exercised and proven by (a) WSL `scripts/verify-cross-os.sh` direct `env -u LEAN_PATH PATH="$clean_path" ./.lake/build/bin/globus-lean-audit` and `--self-test` lines — the two `all axiom-clean` / `audit self-test passed` pairs under `== WSL direct audit without LEAN_PATH / elan on PATH ==` in `wsl-verification.log` (plus the `lake exe` pair in the earlier section) — and (b) the Windows T-206/T-207 boundary runs where `lean`/`elan` were stripped from `PATH` (exit 0 recorded in Build transcripts).
  - `test_conformance_requires_lean_binary_when_env_set`: gate behavior on missing/existing binaries.
- Strict runs with `GLOBUS_REQUIRE_LEAN=1`: **6 passed / 0 failed** on Windows (`windows-verification.log`) and **6 passed / 0 failed** on WSL (`wsl-verification.log`); **`SKIP notice` count = 0** in both logs.
- Non-skipping `rust` CI job simulation without Lean built: on a clean tree without `lean/.lake` and `GLOBUS_REQUIRE_LEAN` unset (`cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test --all` in WSL clean dir), suite passed (`RUST_ONLY_CI_SIM_OK` — **committed transcript `rust-only-ci-sim.log`**) — Lean-binary tests skipped cleanly via the gate while pure-Rust checks ran. Confirms `rust` matrix job design is green-by-real-Rust-tests without failing on absent Lean binaries, while `lean` job always runs them strictly.

### 3. Whole-suite Rust + Book/source consistency suite (`cargo test --all`)
- **Tasks/EARS:** `T-201`, `T-202`, `T-207/E-2`, `T-208`, `T-209`, `T-210/E-3`, `T-210/E-4`, `T-211` clauses — **Result: pass on Windows and WSL**.
- 65 passed / 0 failed per `cargo test --all` run on each OS (12 test targets + 0 doctests; breakdown table in `unit-tests.md`), including unchanged Sprint 0/1 v0.1 tests (`fixture_suite`, `golden_examples`, `cli`, `spec_conformance`, 27 lib unit tests) — v0.1 regression clean.

### 4. CI workflow structure and clean Linux execution simulation
- **Tasks/EARS:** `T-211/E-1`, `T-211/E-2`, `T-211/E-3` — **Result: pass locally and in clean Linux simulation; hosted GitHub matrix run pending checkpoint push (verified post-checkpoint per locked plan)**.
- `tests/ci_workflow.rs`: **5 passed / 0 failed** — the two pre-existing substrate tests unchanged and green, plus `test_ci_workflow_matrix_os_coverage`, `test_ci_workflow_lean_steps`, `test_ci_workflow_manual_checkout_every_job`.
- Exact step-level simulation of the `lean` CI job on a **clean Linux workspace copy** (no `.git`, no `target`, no `lean/.lake`, real GitHub step behavior isolated per step in workspace-root subshells):
  1. Extracted `Install pinned Lean` `run: |` script from `.github/workflows/sprint-loops-ci.yml` by exact YAML block indentation (proving the Python `zipfile` heredoc indentation is valid after YAML dedenting).
  2. Downloaded official `lean-4.37.1-linux.zip`, verified SHA-256 `989267d989e6fa830df3106dc5fccddc97abf63e3ad9e19e697f47df62e5094c` (`hashlib` equality inside the workflow Python script itself — mismatches raise `SystemExit` non-zero), extracted with `zipfile` and `external_attr` mode restore, ran bare `lean --version` (`Lean (version 4.37.1, x86_64-unknown-linux-gnu…)`) and `lake --version`, appended to `$GITHUB_PATH` and re-applied it like the runner does.
  3. Executed all 7 workflow `- run:` steps in order from fresh workspace root: `lake build` (42 jobs) → `globus-lean-tests` (all pass) → `globus-lean-audit` (913 clean) → `globus-lean-audit --self-test` (pass) → `leanchecker` explicit 8 modules (exit 0) → `cargo build` → `GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance --test lean_traceability` (6 + 4 tests pass). Final marker `CI_SIM_ALL_STEPS_OK`, exit 0 — committed full transcript `ci-sim-linux.log` (exit summary in `test-run-exit-summary.txt`).
- Also simulated the `rust` CI job without Lean installed/built (`RUST_ONLY_CI_SIM_OK` — **committed transcript `rust-only-ci-sim.log`**): `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test --all` all pass.

## Intent acceptance-criterion traceability summary (integration-level)

| Intent | AC | Integration evidence at tested head `995a98d9…` | Pre-close status |
|--------|----|---------------------------------------------------|------------------|
| INT-0004 | AC1 | `lake build` + `leanchecker` + `globus-lean-audit` green on Windows & WSL; clean Linux CI `lean` job step simulation green; `test_ci_workflow_matrix_os_coverage`, `test_ci_workflow_lean_steps` green | Local + clean-Linux simulation pass; hosted `ubuntu-latest`/`macos-latest` CI legs verified `success` at checkpoint head `c072767` (runs 53063240500/53063247336) |
| INT-0004 | AC2 | All 7 core modules formalized and compiled; SHA-256 FIPS + boundary vectors green; `globus-lean` parses real `.glob` files | pass |
| INT-0004 | AC3 | All shortlist theorems + counterexamples + CRLF/LF parser-linked theorem elaborated and axiom-clean; `parseAndCanonicalId_crlf_eq_lf` verified in `--identity` cross-OS runs | pass |
| INT-0004 | AC4 | `test_traceability_*` (2 tests) + `test_readme_rung4_*` (2 tests) all green; 28 keys mapped, cited theorems exist in sources | pass |
| INT-0004 | AC5 | README rung-4 per-item tests green; 6-test conformance harness runs live (0 skips) on Windows and WSL with `GLOBUS_REQUIRE_LEAN=1` | Local Windows/WSL pass; CI `lean` job conformance execution enforced by `test_ci_workflow_lean_steps` and verified live `success` on hosted CI `lean` legs on runs 53063240500/53063247336 |
| INT-0005 | AC1 | Rust CI job simulated green without Lean; Lean CI job simulated green on clean Linux; `tests/ci_workflow.rs` 5/5 green | Local/simulated pass; hosted `ubuntu-latest` and `macos-latest` `rust` and `lean` legs all `success` on runs 53063240500/53063247336 (intent stays `active` per AC5) |
| INT-0005 | AC2 | `verify-cross-os.sh` full dual run exit 0; `windows-verification.log` and `wsl-verification.log` committed as evidence | pass |
| INT-0005 | AC3 | SPEC §17.1/§18.1/§18.2 cross-platform tests green; EOL theorem + runtime `--identity` parity; corpus parity on Windows and WSL | pass |
| INT-0005 | AC4 | Path case-collision/reserved-name tests green in WSL ext4; WSL case-sensitivity probe passes on ext4 | pass |
| INT-0005 | AC5 | Standing Unix gate section in `docs/README.md` verified by test; future-plan policy recorded; INT-0005 retained `active` | pass (standing ongoing enforcement) |

## CI Confirmation (post-checkpoint — green)

- **Head SHA (hosted CI):** `c07276709fae81c15c591d4d88b703e442b1e15a020852f9ca2d2516ae0a6bd3` (code/tests/scripts/workflow byte-identical to locally tested `995a98d9…`; intervening commits were `docs/` Book records only)
- **CI runs (all `completed` / `success`, watched with `gh run watch --exit-status`):**
  - [Run 53063240500](https://github.com/crussella0129/Globus/actions/runs/53063240500) (`push` on `c072767`) — `rust` and `lean` on `ubuntu-latest` and `macos-latest` all `success`
  - [Run 53063247336](https://github.com/crussella0129/Globus/actions/runs/53063247336) (`pull_request` on `c072767`) — all 4 matrix legs `success`
  - [Run 53063220728](https://github.com/crussella0129/Globus/actions/runs/53063220728) (`push` on `1f92a69`) and [run 53063225791](https://github.com/crussella0129/Globus/actions/runs/53063225791) (`pull_request` on `1f92a69`) — all 8 matrix legs `success`
- **Conclusion:** success — `CI status: green` recorded in `test-report.md`; INT-0004 transitioned `active → realized` in this same post-checkpoint Loop commit.
- **Local confirmations retained:** `windows-verification.log` and `wsl-verification.log` at `995a98d9…` (code identical to CI-verified head).

