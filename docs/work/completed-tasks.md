# Completed Tasks Log (Append-Only)

## T-001 (sprint 0)
- **Description:** Author SPEC.md v0.1 defining GLN grammar, semantics, and rule-ID registry
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T03:42:45Z
- **Files modified:** SPEC.md
- **Commit:** `df2a91f3f6d295d653eeb578b0ba5d2fc3cfafc7072bbaed4d3397fc876c51cd`

## T-002 (sprint 0)
- **Description:** Scaffold Cargo workspace and implement GLN parser producing ordered AST with spans
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:23:51Z
- **Files modified:** Cargo.toml, Cargo.lock, src/lib.rs, src/gln/mod.rs, src/gln/ast.rs, src/gln/parse.rs
- **Commit:** `bb11923dc33dc6dea032f88ad61680accc97be68e7166e20bdfb2126ef8cbb4a`

## T-003 (sprint 0)
- **Description:** Implement symbol table enforcing closed-world existence, identity uniqueness, and stratification
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:26:24Z
- **Files modified:** src/validate/mod.rs, src/validate/symbols.rs, src/validate/rules.rs, src/lib.rs, src/gln/ast.rs
- **Commit:** `a63772d471d7f3e7ac655835e9e1a79ee2d8c2a52f7548fa0b65a2fd92f0ca82`

## T-004 (sprint 0)
- **Description:** Implement nesting-rule and edge-topology validation
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:27:24Z
- **Files modified:** src/validate/nesting.rs, src/validate/edges.rs, src/validate/mod.rs
- **Commit:** `2e1cc975d5a9e0d5b98c25c35e3c0085b7d97c4b68904216e29baba01cd5a65a`

## T-005 (sprint 0)
- **Description:** Add golden example examples/earth.glob (spherical integral nesting taxonomy)
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:28:07Z
- **Files modified:** examples/earth.glob, tests/golden_examples.rs
- **Commit:** `3bbe67d49f2270e0c17067ec3a41ba4c275400f4cee205152ef77f53e89af4ae`

## T-006 (sprint 0)
- **Description:** Add golden example examples/dungeon.glob (room graph, typed edges, dynamics slots)
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:28:50Z
- **Files modified:** examples/dungeon.glob, tests/golden_examples.rs
- **Commit:** `e6a55777a382d6270cb174194bffa9a35dfb1c6b509b185f4be5528f7abe6f05`

## T-007 (sprint 0)
- **Description:** Author seeded invalid-case fixture suite against the diagnostic contract
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:29:32Z
- **Files modified:** tests/fixtures/invalid/undeclared_ref.glob, tests/fixtures/invalid/duplicate_identity.glob, tests/fixtures/invalid/cyclic_nesting.glob, tests/fixtures/invalid/bad_edge_endpoint.glob, tests/fixtures/invalid/cross_ref_unresolved.glob, tests/fixture_suite.rs
- **Commit:** `2346ff3d1cc3b5d860cdbeb2c38d198a3d165daebab2ff15b21dfef48dabb7fd`

## T-008 (sprint 0)
- **Description:** Wire CLI binary `globus validate <file>` with exit-code and stream contract
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:30:23Z
- **Files modified:** src/main.rs, tests/cli.rs
- **Commit:** `5a363039b2f1c544f3f87294ff5ed6ffc09e2166475e7e3d0af5b23b9804d570`

## T-009 (sprint 0)
- **Description:** Establish host CI running fmt + clippy + test
- **Intent:** [INT-0001](../intents/INT-0001-minimal-globus-core.md)
- **Completed:** 2026-12-31T04:30:46Z
- **Files modified:** .github/workflows/sprint-loops-ci.yml
- **Commit:** `6c39a15ba54e76b0a2c536e9412c7b343f3661e8f83ecf0ce0755a1aa49c0ba1`

## T-102 (sprint 1)
- **Description:** SPEC v0.2 — status header rework + Part II preamble + §13 file kinds and the Globus/Locus duality
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:25:58Z
- **Files modified:** SPEC.md
- **Commit:** `105f854ebdf08bd1aacedff1252ae030664a675371fdd84de6d91032a09c459b`

## T-103 (sprint 1)
- **Description:** §14 type strata (sorts → kinds → aspects; classification and disjointness rules; strict refinement)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:26:27Z
- **Files modified:** SPEC.md
- **Commit:** `3bf414b7f056f03fdb059fad6e2bf57d08bdd9cd291486cfc871c2236734410a`

## T-104 (sprint 1)
- **Description:** §15 atomic loci and combination laws (closed law set; composition determinism; GLN-015 conflicts)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:27:00Z
- **Files modified:** SPEC.md
- **Commit:** `738d925d1e4da63edd4f2fab095243fef1857d7e6b47d0021d2d8bbc1f3360bd`

## T-105 (sprint 1)
- **Description:** §16 evolution parameters (declared dimensions; @-marked references + GLN-016; conjunctive guards; evaluation deferred)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:27:43Z
- **Files modified:** SPEC.md
- **Commit:** `9c4a1dc1801beea02262308912870392d58c9ae1d97620605f376c7e2502b9f2`

## T-106 (sprint 1)
- **Description:** §17 composition and cross-Globus references (hosting/binding GLN-013/014; crossref structure GLN-017; resolution deferred)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:28:03Z
- **Files modified:** SPEC.md
- **Commit:** `ce05bdb382e94fc7e7b47aa2a201caf1a203070115fd51fd84ec27b121f369b6`

## T-107 (sprint 1)
- **Description:** §18 determinism and generation semantics (canonical form; SHA-256 identity GLN-018; stable diagnostics; generator denotation)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:28:22Z
- **Files modified:** SPEC.md
- **Commit:** `096d5e6ad726cd69afd806370a56f59cb8af021d4dacb6c421e276137159590e`

## T-108 (sprint 1)
- **Description:** §19 versioning, compatibility, and the v0.2 rule registry (version field GLN-012; GLN-012–GLN-019 registered; v0.1 compatibility statement)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:28:40Z
- **Files modified:** SPEC.md
- **Commit:** `93aea3fe41577b7b22ed4d45135750a58353d1fb554b1de1a661dbcd2a1a1d63`

## T-109 (sprint 1)
- **Description:** §20 worked examples (Earth projection/binding; dungeon composition with multi-parameter evolution; notes)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:29:08Z
- **Files modified:** SPEC.md
- **Commit:** `11a004095b35ffd8ef127317d4f44a9d7bae10bf83a07a58892ccba49eda482a`

## T-110 (sprint 1)
- **Description:** §21 conformance checklist (C1–C9, each traced to section + rule ID; INT-0003 test oracle)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:29:26Z
- **Files modified:** SPEC.md
- **Commit:** `46c1770311ca74653c1fd62e8d0dd048a724c1c9daf34299c1ddcdd5c81959e5`

## T-111 (sprint 1)
- **Description:** §22 appendix — extension prior art (Coq/Urbit; GPS/localization; keep-names decision + rejected alternatives)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:29:43Z
- **Files modified:** SPEC.md
- **Commit:** `293fee7d9b663f0c52914a2cd2cfdf8967b9de2839bd993d29268c5b87931afe`

## T-112 (sprint 1)
- **Description:** Cross-reference and traceability consistency pass over Part II (design-notes coverage 10/10; all section/GLN refs resolve; Part I frozen — verification passed, no changes required)
- **Intent:** [INT-0002](../intents/INT-0002-globus-type-system-v0-2.md)
- **Completed:** 2026-12-31T21:30:33Z
- **Files modified:** SPEC.md (verified unchanged by this pass)
- **Commit:** `c180649a657e41a0ad5c01c39b2b0e19a32409b5f75c52d7c78e5ba25f97a18c`

## T-201 (sprint 2)
- **Description:** Scaffold lean/ Lake package, pinned v4.37.1 toolchain, LF .gitattributes, .gitignore, Types module, layout tests (plus generated lake-manifest.json)
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2026-12-31T23:44:21Z
- **Files modified:** lean/lean-toolchain, lean/lakefile.toml, lean/lake-manifest.json, lean/Globus.lean, lean/Globus/Types.lean, .gitignore, .gitattributes, tests/lean_package_layout.rs
- **Commit:** `276c59edadc6c3eb20696479665162c15a7666a8815ad0a1ed9c20c515296637`

## T-202 (sprint 2)
- **Description:** Correct SPEC 17.1/18.1/18.2 canonical sort total tie-break, .loc frame placement, field/dynamics order, drop renaming invariance; align README bullet; add spec_v02_canonical tests
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2026-12-31T23:45:09Z
- **Files modified:** SPEC.md, README.md, tests/spec_v02_canonical.rs
- **Commit:** `16fc5bcb14e97f67b5d6c178dea95f40481f4751c8873450843047bcc510ed95`

## T-203 (sprint 2)
- **Description:** Formalize combination laws with commutativity, legality (GLN-015), closed law set/default, and sequence non-commutativity proofs; add GlobusTest harness and combination suite
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md)
- **Completed:** 2026-12-31T23:46:26Z
- **Files modified:** lean/Globus/Combine.lean, lean/GlobusTest.lean, lean/Globus.lean, lean/lakefile.toml
- **Commit:** `9bd331d788e3145288583a9d48a31d4df0297e696cc30037154d8b8ff01857c5`

## T-204 (sprint 2)
- **Description:** Formalize canonical form total key, pure SHA-256 content identity, permutation/presentation/EOL invariance proofs, naive-sort and renaming counterexamples, Sort and SHA-256 suites
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2026-12-31T23:48:03Z
- **Files modified:** lean/Globus/Sort.lean, lean/Globus/Sha256.lean, lean/Globus/Canonical.lean, lean/Globus.lean, lean/GlobusTest.lean
- **Commit:** `873e1f5be8887029f8ad9034f272ed0d240f7b9622e9a6d78b56847d007cc4f4`

## T-205 (sprint 2)
- **Description:** Formalize v0.1 checks with soundness proofs: closed-world/strat/param/guards, bounded-walk GLN-005 acyclicity (checkAllAcyclic_sound + validateV01_no_gln005_acyclic + kernel cycle counterexamples), Tarski frame non-uniqueness, runChecksTests suite
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md)
- **Completed:** 2026-12-31T23:51:57Z
- **Files modified:** lean/Globus/Checks.lean, lean/Globus.lean, lean/GlobusTest.lean
- **Commit:** `3cd8fa48bc6f224ad5d61af70185cac3d9f13ebda32ad8020d9e6c0f7688c910`

## T-206 (sprint 2)
- **Description:** Add v0.1 GLN byte parser with eolNormalize + parseAndCanonicalId_crlf_eq_lf theorem, globus-lean CLI (--identity supported), globus-lean-audit executable with initSearchPath and self-test, all 3 exes in defaultTargets, harness self-tests
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md)
- **Completed:** 2026-12-31T23:54:53Z
- **Files modified:** lean/Globus/Parse.lean, lean/Globus/Checks.lean, lean/GlobusCli.lean, lean/GlobusAudit.lean, lean/lakefile.toml, lean/Globus.lean, lean/GlobusTest.lean
- **Commit:** `36dbda9b21e33c1f7a6a931b71707073e1cd75816d7dd26a9ace2df09ea4dab0`

## T-207 (sprint 2)
- **Description:** Add Lean-Rust conformance harness tests/lean_conformance.rs (single withBinaryGate gate, 18-file corpus rule-set parity, exact expected rule sets incl GLN-007, LF/CRLF identity equality, gate unit tests) + 11 new fixtures + robust resolveSysroot fallback
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2026-12-31T23:57:45Z
- **Files modified:** tests/lean_conformance.rs, tests/fixtures/lean/valid-full.glob, tests/fixtures/lean/gln001-parent-nonlocus.glob, tests/fixtures/lean/gln001-boundary-nonvoid.glob, tests/fixtures/lean/gln001-nestrule-kind.glob, tests/fixtures/lean/gln002-no-identity.glob, tests/fixtures/lean/gln003-missing-kind.glob, tests/fixtures/lean/gln004-nesting-pair.glob, tests/fixtures/lean/gln005-self-parent.glob, tests/fixtures/lean/gln007-undeclared-edge-kind.glob, tests/fixtures/lean/gln008-undeclared-aspect.glob, tests/fixtures/lean/gln011-duplicate-name.glob, lean/GlobusAudit.lean
- **Commit:** `f7f952173f1e5dd9b49dc61f80fe24b2c755935118032da01faa5a1d58645385`

## T-208 (sprint 2)
- **Description:** Add docs/lean-traceability.md mapping all 9 README claim rows and GLN-001..019 to Lean theorems or labeled open items, SUMMARY nav link, and tests/lean_traceability.rs completeness/source checks
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md)
- **Completed:** 2026-12-31T23:59:08Z
- **Files modified:** docs/lean-traceability.md, docs/SUMMARY.md, tests/lean_traceability.rs
- **Commit:** `87259c7c669665ebff704e72e6f640917afddfcd8aa552018fae31dbf0452c9f`

## T-209 (sprint 2)
- **Description:** Update README claims register with per-item Rung 4 (Lean) Theorems lists + traceability/INT-0004 links and verification ladder exact tested platforms (not CI-tested for BSD/other Unix); add T-209 tests (plus cargo fmt on traceability test file)
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md)
- **Completed:** 2027-01-01T00:00:45Z
- **Files modified:** README.md, tests/lean_traceability.rs
- **Commit:** `7def222247f02f59bd1306d3945d334892a218fc13e81e2d0229e5e943ca2832`

## T-210 (sprint 2)
- **Description:** Add scripts/verify-cross-os.sh (native Windows + WSL native-ext4 rsync inner builds, audits, leanchecker, enforced conformance, case-sensitivity probe, LF-only, clean verify-cross-os run verified exit 0 on both OSes), cross_platform_paths tests, docs/README standing Unix gate
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2027-01-01T00:03:12Z
- **Files modified:** scripts/verify-cross-os.sh, tests/cross_platform_paths.rs, docs/README.md
- **Commit:** `0c7b39067640adf5f79cfb0cd992753fa9f33d78346f52f04f829b766a9d57a1`

## T-211 (sprint 2)
- **Description:** Extend host CI with ubuntu-latest + macos-latest matrices for rust and lean jobs (manual SHA-256 checkout in every job, pinned arch-aware verified .zip toolchain via Python zipfile, leanchecker explicit modules, axiom audit + self-test, enforced GLOBUS_REQUIRE_LEAN=1 conformance); add CI guard tests
- **Intent:** [INT-0004](../intents/INT-0004-lean-proof-essential.md), [INT-0005](../intents/INT-0005-unix-compatibility.md)
- **Completed:** 2027-01-01T00:10:44Z
- **Files modified:** .github/workflows/sprint-loops-ci.yml, tests/ci_workflow.rs
- **Commit:** `ad2d5c4d35e31e6070fff6336a10784fe849f4f8a3bb24d83abbb252982a282d`
