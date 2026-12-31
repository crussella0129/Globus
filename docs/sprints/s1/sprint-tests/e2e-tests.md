# Sprint 1 — End-to-End Test Results

- **Status:** not-yet-possible
- **Head SHA at Test phase:** `f6a06dba5dbdd75a1bb2c872c934f84ac460dcf27bbd1e9d5183140281862525` (post test-critique fixes)

## Rationale

This sprint's deliverable is a definition: GLN v0.2 exists in SPEC.md Part II, but
no executable v0.2 parser, binder, or identity tool exists yet — the in-repo Rust
validator implements the v0.1 profile only, and this sprint (owner-ratified
research + spec scope) intentionally makes no `src/` or `tests/` changes. An
end-to-end run of the format therefore cannot execute today; what *can* and does
run end-to-end is the v0.1 realization (41/41 at the tested head — see
`integration-tests.md`), which proves the revision is additive and
non-regressive.

## Unlocking intent

[INT-0003 — GLN v0.2 reference implementation](../../../intents/INT-0003-gln-v0-2-implementation.md)
(proposed): SPEC §21 (conformance checklist C1–C9) is that intent's test oracle.
When INT-0003 is adopted by a future sprint's Plan phase, this file's E2E suite
becomes: validate the §20 worked examples end-to-end, assert canonical-form
identity stability under permutation, and exercise every §21 row as an
accept/reject case.

## Follow-up inventory

| Deferred E2E capability | Unlocked by |
|-------------------------|-------------|
| v0.2 validation of §20 examples (glob + loc binding) | INT-0003 (C1–C6) |
| Canonical form + SHA-256 identity stability/tamper checks | INT-0003 (C7) |
| Crossref structural checks (anchor/self/cycles) | INT-0003 (C6) |
| Hosted-CI green on the v0.2-aware suite | INT-0003 acceptance criterion 4 |
