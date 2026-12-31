# Agent Tasks (Persistent Backlog)

- [ ] T-202 (sprint 2) [intent: INT-0004, INT-0005]: Correct SPEC canonical sort/identity/path rules and README renaming claim to match provable semantics — touches: SPEC.md, README.md, tests/spec_v02_canonical.rs
- [ ] T-203 (sprint 2) [intent: INT-0004]: Formalize combination laws and prove commutativity, legality, default, and `sequence` counterexample — touches: lean/Globus/Combine.lean, lean/GlobusTest.lean, lean/Globus.lean, lean/lakefile.toml
- [ ] T-204 (sprint 2) [intent: INT-0004, INT-0005]: Formalize canonical form, pure SHA-256 identity, and invariance/counterexample proofs — touches: lean/Globus/Sort.lean, lean/Globus/Sha256.lean, lean/Globus/Canonical.lean, lean/Globus.lean, lean/GlobusTest.lean
- [ ] T-205 (sprint 2) [intent: INT-0004]: Formalize validation, acyclicity, parameter/guard, and Tarski non-uniqueness checks with soundness proofs — touches: lean/Globus/Checks.lean, lean/Globus.lean, lean/GlobusTest.lean
- [ ] T-206 (sprint 2) [intent: INT-0004]: Build Lean `.glob` parser, `globus-lean` CLI, and axiom audit executables (with parser-linked EOL theorem) — touches: lean/Globus/Parse.lean, lean/Globus/Checks.lean, lean/GlobusCli.lean, lean/GlobusAudit.lean, lean/lakefile.toml, lean/Globus.lean, lean/GlobusTest.lean
- [ ] T-207 (sprint 2) [intent: INT-0004, INT-0005]: Add Lean↔Rust conformance harness on shared `.glob` fixtures and LF/CRLF identity check — touches: tests/lean_conformance.rs, tests/fixtures/lean/ (11 new fixtures)
- [ ] T-208 (sprint 2) [intent: INT-0004]: Add claims/rule traceability map and completeness test — touches: docs/lean-traceability.md, docs/SUMMARY.md, tests/lean_traceability.rs
- [ ] T-209 (sprint 2) [intent: INT-0004]: Update README verification ladder with per-item rung-4 status and exact tested platforms — touches: README.md, tests/lean_traceability.rs
- [ ] T-210 (sprint 2) [intent: INT-0004, INT-0005]: Add dual-OS Windows+WSL verification script, cross-platform path checks, and standing Unix gate policy — touches: scripts/verify-cross-os.sh, tests/cross_platform_paths.rs, docs/README.md
- [ ] T-211 (sprint 2) [intent: INT-0004, INT-0005]: Extend host CI with Linux/macOS matrices for Rust and Lean (arch-aware verified toolchain, `leanchecker`, axiom audit, conformance) — touches: .github/workflows/sprint-loops-ci.yml, tests/ci_workflow.rs
- [ ] T-101 (backlog) [intent: INT-0001]: Tighten CLI negative-path coverage — exercise the unreadable-file exit-2 branch with a regression test — touches: tests/cli.rs
- [ ] T-113 (backlog) [intent: INT-0003]: Adopt GLN v0.2 and implement the SPEC §21 conformance checklist (parser + binding, canonical form + SHA-256 identity, CLI surface) — touches: src/, tests/, examples/
