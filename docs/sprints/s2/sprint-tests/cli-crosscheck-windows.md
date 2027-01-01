# Independent bash CLI cross-check (Windows native, tested HEAD 995a98d9b608ee291e41a1a483dd586468d6eb06994eb877db1febbdf73c21da)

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

Summary: count=18 matches=18 mismatches=0
