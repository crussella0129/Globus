# Test Critique — Sprint 2

## Concerns

### C-001: `resolveSysroot` clean-PATH fallback misattributed to Rust `Command` test
- **Where:** `integration-tests.md` §2 (`test_lean_audit_cli_and_self_test` bullet)
- **Quote:** "`test_lean_audit_cli_and_self_test`: runs compiled `globus-lean-audit` and `--self-test` via Rust `Command` (which exercised and passed our robust `resolveSysroot` fallback without `lean` on `PATH`)."
- **Failure mode:** evidence-drift
- **Why it matters:** `verify-cross-os.sh` prepends Lean toolchain `bin/` to `PATH` before `cargo test`, so Rust `Command` children inherit `lean` on `PATH` and hit `findSysroot`, not the home-elan fallback. The fallback itself is proved on WSL by `verify-cross-os.sh` `env -u LEAN_PATH PATH="$clean_path"` runs in `wsl-verification.log` and by Windows boundary runs. No locked EARS clause is unproved; narrow attribution slip only.
- **Suggested response:** fix attribution (cite WSL direct clean-PATH log lines and Windows boundary runs for fallback proof).

### C-002: Supplementary CI simulations and bash/smoke cross-checks cited without committed transcripts
- **Where:** `integration-tests.md` §2 and §4; `e2e-tests.md` Layer B and §3; `unit-tests.md` T-206/E-4 smoke entry
- **Failure mode:** evidence-drift
- **Why it matters:** Only `windows-verification.log` and `wsl-verification.log` were committed execution transcripts; supplementary simulations/cross-checks were prose-only. They are supplementary (locked EARS clauses all backed by the two committed logs) but should have committed transcripts or be labeled as unlogged supplementary.
- **Suggested response:** commit transcripts for supplementary runs or label them explicitly; anchor locked pre-close evidence on committed logs.

### C-003: Traceability theorem-existence helper omits its claimed preceding-boundary check and comment filtering
- **Where:** `tests/lean_traceability.rs` `identifier_declared_in_sources`
- **Failure mode:** weak-assertion
- **Why it matters:** Raw substring `"theorem " + id` with only after-char check could match inside a line comment (`-- theorem foo`) or docstring in principle, and comment claimed preceding-whitespace check not performed. Reviewer manually confirmed all 24 unique cited identifiers are genuine declarations and `globus-lean-audit` independently audits all `Globus` declarations, so non-blocking future-proofing caveat.
- **Suggested response:** tighten-assertion (token-exact line-start declaration check with comments stripped).

## Confidence
proceed-with-caveats
