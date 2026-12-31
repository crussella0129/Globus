//! Integration tests for the seeded invalid-case fixture suite (test-plan:
//! Fixture-suite integration). Each fixture is syntactically valid GLN whose
//! single semantic violation pins one registered rule; the suite proves the
//! diagnostic contract end-to-end through parse → validate.

use globus::gln::parse;
use globus::validate::rules::REGISTERED_RULES;
use globus::validate::validate;

/// Fixture stem → the sole rule each seed must trip (T-007 design note:
/// deliberately tiny, one violated rule per fixture).
const EXPECTED: [(&str, &str); 5] = [
    ("undeclared_ref", "GLN-001"),
    ("duplicate_identity", "GLN-002"),
    ("cyclic_nesting", "GLN-005"),
    ("bad_edge_endpoint", "GLN-006"),
    ("cross_ref_unresolved", "GLN-010"),
];

fn fixtures_dir() -> String {
    concat!(env!("CARGO_MANIFEST_DIR"), "/tests/fixtures/invalid/").to_string()
}

#[test]
fn test_fixture_suite_all_rejected_with_rule_ids() {
    // Clause 2: the suite covers at least five distinct violation classes.
    let mut entries: Vec<String> = std::fs::read_dir(fixtures_dir())
        .expect("fixture directory must exist")
        .filter_map(|e| e.ok())
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == "glob"))
        .map(|p| {
            p.file_stem()
                .expect("fixture stem")
                .to_string_lossy()
                .into_owned()
        })
        .collect();
    entries.sort();
    assert!(
        entries.len() >= 5,
        "expected ≥ 5 seeded fixtures on disk, found {entries:?}"
    );

    for (stem, expected_rule) in EXPECTED {
        assert!(
            entries.contains(&stem.to_string()),
            "missing fixture {stem}.glob"
        );
        let path = format!("{}{stem}.glob", fixtures_dir());
        let src = std::fs::read_to_string(&path)
            .unwrap_or_else(|e| panic!("fixture {stem}.glob must be readable: {e}"));
        let lines: Vec<&str> = src.lines().collect();

        // Fixtures are syntactically valid: violations are semantic only.
        let file = parse(&src).unwrap_or_else(|e| {
            panic!("fixture {stem}.glob must parse (semantic-only violation): {e}")
        });

        let diags = validate(&file);
        assert!(
            !diags.is_empty(),
            "fixture {stem}.glob must be rejected, but validation passed clean"
        );

        // Every emitted rule ID must come from the SPEC registry (§10).
        for d in &diags {
            assert!(
                REGISTERED_RULES.contains(&d.rule_id),
                "fixture {stem}: unregistered rule id {} emitted",
                d.rule_id
            );
        }

        // Sharpening over the plan minimum: exactly the expected rule fires,
        // once — no double-reporting, no collateral diagnostics (SPEC §6).
        assert_eq!(
            diags.len(),
            1,
            "fixture {stem}.glob must yield exactly one diagnostic, got {diags:?}"
        );
        let d = &diags[0];
        assert_eq!(
            d.rule_id, expected_rule,
            "fixture {stem}: wrong rule fired: {d}"
        );

        // Span integrity: points inside the fixture source.
        assert!(
            d.span.line >= 1 && d.span.line <= lines.len(),
            "span line out of bounds: {d:?}"
        );
        let line_len = lines[d.span.line - 1].chars().count();
        assert!(
            d.span.col_start < line_len && d.span.col_end > d.span.col_start,
            "span columns out of bounds on '{}': {d:?}",
            lines[d.span.line - 1]
        );
    }
}

#[test]
fn test_every_on_disk_fixture_is_mapped_by_the_suite() {
    // Guards against orphan fixtures silently skipped by the mapping table.
    let mapped: Vec<&str> = EXPECTED.iter().map(|(stem, _)| *stem).collect();
    let on_disk: Vec<String> = std::fs::read_dir(fixtures_dir())
        .expect("fixture directory must exist")
        .filter_map(|e| e.ok())
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == "glob"))
        .map(|p| p.file_stem().expect("stem").to_string_lossy().into_owned())
        .collect();
    for name in on_disk {
        assert!(
            mapped.contains(&name.as_str()),
            "fixture {name}.glob exists on disk but has no expected-rule mapping"
        );
    }
}
