# Sprint 2 End-to-End Test Results

- **Status:** possible (implemented and run end-to-end locally on Windows and WSL ext4; hosted GitHub matrix E2E runs at the sprint checkpoint push and is verified post-checkpoint per locked plan).
- **Tested implementation head SHA:** `995a98d9b608ee291e41a1a483dd586468d6eb06994eb877db1febbdf73c21da`.

## 1. `e2e_lean_cli_on_corpus` (`T-206/E-4`, `T-207/E-1`)

Two independent end-to-end layers were executed, both real separate-process CLI runs on `.glob` files:

### Layer A — Rust integration harness driving both compiled CLIs (`GLOBUS_REQUIRE_LEAN=1`)
- `cargo test --test lean_conformance` with `GLOBUS_REQUIRE_LEAN=1` in the repository environment built by `lake build`:
  - **Windows native:** 6 passed / 0 failed (`windows-verification.log`; `SKIP notice` count = 0).
  - **WSL native ext4:** 6 passed / 0 failed (`wsl-verification.log`; `SKIP notice` count = 0).
- Includes `test_conformance_corpus` (asserts 18 corpus files and compares per-file exit codes and rule-ID sets between `globus validate` and `globus-lean`), `test_lean_cli_exit_and_output_contract` (exit 0 `ok`, exit 1 `GLN-003`, exit 2 parse error), `test_conformance_lf_crlf_content_identity_equal` (equal `sha256:` outputs on LF vs CRLF files), and `test_lean_audit_cli_and_self_test` (compiled audit executable and `--self-test` exit 0).

### Layer B — Independent bash cross-check (no Rust test harness in the loop)
Bash loop invoked `lean/.lake/build/bin/globus-lean.exe` and `target/debug/globus.exe validate` directly as subprocesses on all 18 corpus files on Windows, extracting `GLN-nnn` codes from stderr with `grep -oE`/`sort -u`. Result: **18 files checked, 18 matches (`count=18 matches=18`), 0 mismatches** — **committed transcript `cli-crosscheck-windows.md`** (contains identical table and `Summary: count=18 matches=18 mismatches=0`).

| # | Corpus file | Rust exit | Lean exit | Rule-ID set (shared) | Match |
|---|-------------|-----------|-----------|----------------------|-------|
| 1 | `examples/earth.glob` | 0 | 0 | (none) | PASS |
| 2 | `examples/dungeon.glob` | 0 | 0 | (none) | PASS |
| 3 | `tests/fixtures/invalid/bad_edge_endpoint.glob` | 1 | 1 | GLN-006 | PASS |
| 4 | `tests/fixtures/invalid/cross_ref_unresolved.glob` | 1 | 1 | GLN-010 | PASS |
| 5 | `tests/fixtures/invalid/cyclic_nesting.glob` | 1 | 1 | GLN-005 | PASS |
| 6 | `tests/fixtures/invalid/duplicate_identity.glob` | 1 | 1 | GLN-002 | PASS |
| 7 | `tests/fixtures/invalid/undeclared_ref.glob` | 1 | 1 | GLN-001 | PASS |
| 8 | `tests/fixtures/lean/gln001-boundary-nonvoid.glob` | 1 | 1 | GLN-001 | PASS |
| 9 | `tests/fixtures/lean/gln001-nestrule-kind.glob` | 1 | 1 | GLN-001 | PASS |
| 10 | `tests/fixtures/lean/gln001-parent-nonlocus.glob` | 1 | 1 | GLN-001 | PASS |
| 11 | `tests/fixtures/lean/gln002-no-identity.glob` | 1 | 1 | GLN-002 | PASS |
| 12 | `tests/fixtures/lean/gln003-missing-kind.glob` | 1 | 1 | GLN-003 | PASS |
| 13 | `tests/fixtures/lean/gln004-nesting-pair.glob` | 1 | 1 | GLN-004 | PASS |
| 14 | `tests/fixtures/lean/gln005-self-parent.glob` | 1 | 1 | GLN-005 | PASS |
| 15 | `tests/fixtures/lean/gln007-undeclared-edge-kind.glob` | 1 | 1 | GLN-007 | PASS |
| 16 | `tests/fixtures/lean/gln008-undeclared-aspect.glob` | 1 | 1 | GLN-008 | PASS |
| 17 | `tests/fixtures/lean/gln011-duplicate-name.glob` | 1 | 1 | GLN-011 | PASS |
| 18 | `tests/fixtures/lean/valid-full.glob` | 0 | 0 | (none) | PASS |

All 10 active v0.1 rule IDs (`GLN-001`, `002`, `003`, `004`, `005`, `006`, `007`, `008`, `010`, `011`) appear in the corpus and agree exactly between the independent Lean parser/checker binary and the Rust validator.

### Direct CLI smoke checks at T-206 (`check_t206_cli_smoke`, committed transcript `cli-smoke-windows.log` at tested head)
- `globus-lean examples/earth.glob` → exit 0, stdout `ok`.
- Missing-kind file → exit 1, stderr `GLN-003`.
- `globus BadName` → exit 2 on both `globus-lean` and `globus validate`.
- LF vs CRLF copies of `earth.glob` via `globus-lean --identity` → both exit 0 and print the identical digest `sha256:8d30842dcf52499f9b40079fd791fbed1508756a44966e1b3def9dc54b8d70aa`.

## 2. `e2e_cross_os_windows_and_wsl_script` (`T-210/E-1`, `E-2`, `E-3`, `E-4`, `T-207/E-3`)

- **Full default run:** `bash scripts/verify-cross-os.sh` from Git Bash on Windows ran to completion with **exit code 0** (outer script log confirmed exit 0 and no failing commands; both phases executed sequentially — Windows checks then WSL inner checks).
- **Byte-clean canonical per-OS logs (committed alongside this report):**
  - `docs/sprints/s2/sprint-tests/windows-verification.log` — produced by `bash scripts/verify-cross-os.sh --windows-only` → **exit 0**, contains `WINDOWS_OK` (1), `all tests passed` (1), `all axiom-clean` (1), `audit self-test passed` (1), 65 Rust `cargo test --all` passes + 6 strict `lean_conformance` passes (0 failed), and **0 `SKIP notice`**.
  - `docs/sprints/s2/sprint-tests/wsl-verification.log` — produced by invoking inner mode `wsl.exe -e bash <script> --inside-wsl <repo-wsl>` with **log redirected inside WSL bash to a Linux file** then copied via `wsl.exe cp` (avoids `wsl.exe` stdout/stderr multiplexing into one Windows file handle) → **exit 0**, contains `WSL_OK` (1), `df` filesystem evidence `/dev/sdd ext4 …`, `all tests passed` (1), `all axiom-clean` (2 — `lake exe` and direct binary with `LEAN_PATH` unset), `audit self-test passed` (2), `case-sensitivity probe passed` (1), 65 + 6 Rust passes (0 failed), and **0 `SKIP notice`**.
- Native Windows and WSL `target/` and `lean/.lake/` build directories were never shared (WSL builds ran in `$HOME/globus-wsl-verify` on ext4, never under `/mnt/`).

## 3. `e2e_hosted_ci_matrices` (`T-211/E-1`, `T-211/E-2`, `T-211/E-3`)

**Result: pass on checkpoint-pushed head (`completed/success` on all four runs and all matrix legs).** Followed the locked pre-close → checkpoint → post-checkpoint lifecycle:

1. Pre-close Loop retained INT-0004 `active` and closed the sprint `success` on complete local Windows + WSL green evidence and clean test critique (CI marked `pending checkpoint push`, Sprint 1 precedent).
2. Ran `remote-adapter.sh open-pr`: opened PR [#3](https://github.com/crussella0129/Globus/pull/3) (`dev → main`) and recorded `sprint-2: record checkpoint`. Pushed `origin/dev` so PR contained the checkpoint record commit.
3. Watched all four runs on `1f92a69` and `c072767` via `gh run watch --exit-status` to completion (every watch exited 0):

| Run ID | Event / head | Conclusion | `rust (ubuntu)` | `rust (macos)` | `lean (ubuntu)` | `lean (macos)` |
|---|---|---|---|---|---|---|
| 53063220728 | push / `1f92a69` | success | success | success | success | success |
| 53063225791 | pull_request / `1f92a69` | success | success | success | success | success |
| 53063240500 | push / `c072767` | success | success | success | success | success |
| 53063247336 | pull_request / `c072767` | success | success | success | success | success |

4. This post-checkpoint Loop commit applies INT-0004 `active → realized` together with `test-report.md` (`CI status: green`, run IDs/URLs/conclusions) and `integration-tests.md` CI confirmation, keeping INT-0005 `active`, and is pushed to `origin/dev`. Per locked step (e), all CI runs triggered by that push are then watched to green on the exact final PR head SHA before reporting at the `human-approve` merge boundary (final run IDs reported in final handoff message to avoid an extra push-trigger loop; never merge PR, never push `main`).

## E2E summary counts

- Local executable E2E suites: **2 passed / 0 failed** (`e2e_lean_cli_on_corpus`, `e2e_cross_os_windows_and_wsl_script`).
- Hosted CI matrix E2E on checkpoint head `c072767`: **pass (`success`)** across all `rust` and `lean` matrix legs on `ubuntu-latest` and `macos-latest` (runs 53063240500 and 53063247336, plus runs 53063220728 and 53063225791 on `1f92a69` also all green); final PR head after post-checkpoint push watched to green before merge-boundary report.
