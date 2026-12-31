# INT-0003 — GLN v0.2 reference implementation

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0003
- **State:** proposed
- **Work evidence:** none
- **Completion evidence:** none
- **Code evidence:** none
- **Test evidence:** none
- **Documentation evidence:** none

## Intent

Implement the GLN v0.2 specification defined by INT-0002 in the in-repo Rust
validator, stdlib-only, preserving v0.1 conformance:

- parse `.loc` files and glob-level hosting/binding declarations;
- validate cross-file binding (locus ↔ globus, cross-Globus anchors) with
  deterministic diagnostics and new registered rule IDs;
- check per-kind combination laws and evolution-parameter references;
- canonical form and content identity (pure-std SHA-256 over the canonical
  serialization) with a CLI surface for hashing;
- extend golden examples and fixtures to v0.2 while keeping every v0.1 file valid;
- keep CI green across the transition.

**Not adopted by Sprint 1.** This chapter is created as the named successor and remains
`proposed`; adoption happens through a future sprint's Plan phase, which will refine the
acceptance criteria against the then-current spec.

## Acceptance criteria

1. A v0.2 declaring/validating path exists: valid v0.2 example worlds (glob + loci)
   validate clean; seeded invalid v0.2 cases are rejected with registered rule IDs.
2. Canonical form is stable: permuted declaration order and formatting produce
   identical content identities; tampering changes them.
3. v0.1 files and fixtures remain valid/validated exactly as under Sprint 0 (no
   regression).
4. `cargo fmt --check`, `cargo clippy`, and `cargo test` pass in host CI.

## Rationale

INT-0002 re-founds the type system as a specification; a format's claims become
falsifiable only when a reference implementation checks them. Hosting the
implementation in the existing stdlib-only validator preserves the supply-chain
triviality decision recorded in INT-0001.

## Alternatives

- Implementing v0.2 during the specification sprint — rejected: the definition must
  stabilize first (owner scoping decision, Sprint 1).
- A second, parallel toolchain — rejected: one reference implementation, no dependency
  growth.

## Consequences

- Until adoption, the repository's tooling implements only the v0.1 profile; v0.2
  examples live in the spec, not in `examples/`.
- The v0.2 conformance checklist (INT-0002 AC6) is the implementation's test oracle.

## Transition history

- 2026-12-31: created as `proposed` (Sprint 1 research phase; named successor, not
  advanced this sprint).
