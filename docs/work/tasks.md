# Agent Tasks (Persistent Backlog)

- [ ] T-001 (sprint 0) [intent: INT-0001]: Author SPEC.md v0.1 defining GLN grammar, semantics, and rule-ID registry — touches: SPEC.md
- [ ] T-002 (sprint 0) [intent: INT-0001]: Scaffold Cargo workspace and implement GLN parser producing ordered AST with spans — touches: Cargo.toml, src/lib.rs, src/gln/mod.rs, src/gln/ast.rs, src/gln/parse.rs
- [ ] T-003 (sprint 0) [intent: INT-0001]: Implement symbol table enforcing closed-world existence, identity uniqueness, and stratification — touches: src/validate/mod.rs, src/validate/symbols.rs, src/validate/rules.rs
- [ ] T-004 (sprint 0) [intent: INT-0001]: Implement nesting-rule and edge-topology validation — touches: src/validate/nesting.rs, src/validate/edges.rs
- [ ] T-005 (sprint 0) [intent: INT-0001]: Add golden example examples/earth.glob (spherical integral nesting taxonomy) — touches: examples/earth.glob
- [ ] T-006 (sprint 0) [intent: INT-0001]: Add golden example examples/dungeon.glob (room graph, typed edges, dynamics slots) — touches: examples/dungeon.glob
- [ ] T-007 (sprint 0) [intent: INT-0001]: Author seeded invalid-case fixture suite against the diagnostic contract — touches: tests/fixtures/invalid/undeclared_ref.glob, tests/fixtures/invalid/duplicate_identity.glob, tests/fixtures/invalid/cyclic_nesting.glob, tests/fixtures/invalid/bad_edge_endpoint.glob, tests/fixtures/invalid/cross_ref_unresolved.glob
- [ ] T-008 (sprint 0) [intent: INT-0001]: Wire CLI binary `globus validate <file>` with exit-code and stream contract — touches: src/main.rs, Cargo.toml, tests/cli.rs
- [ ] T-009 (sprint 0) [intent: INT-0001]: Establish host CI running fmt + clippy + test — touches: .github/workflows/sprint-loops-ci.yml
