//! Documentation-conformance tests for SPEC.md v0.1 (locked test-plan:
//! T-001 unit tests). They pin the spec's normative surface — every required
//! primitive section, the complete rule-ID registry, reserved slots, and the
//! AC2 serialization rationale — so prose drift fails the suite like code
//! drift does.

fn spec_text() -> String {
    let path = concat!(env!("CARGO_MANIFEST_DIR"), "/SPEC.md");
    std::fs::read_to_string(path).unwrap_or_else(|e| panic!("SPEC.md must be readable: {e}"))
}

#[test]
fn test_spec_defines_required_primitives() {
    let spec = spec_text();

    // EARS clause 1: a syntax+semantics section for every required primitive.
    for required in [
        "### 3.1 Globus identity",
        "### 3.2 Kinds and aspects",
        "### 3.3 Locus",
        "### 3.4 Void / empty types",
        "### 3.5 Nesting rules",
        "### 3.6 Typed edges",
        "## 6. Closed-world existence rule",
    ] {
        assert!(
            spec.contains(required),
            "SPEC.md is missing section '{required}'"
        );
    }

    // Stratification vocabulary from the README's core claim.
    assert!(
        spec.contains("type-of-type"),
        "SPEC.md must use the type-of-type vocabulary"
    );

    // EARS clause 3: every validation rule carries a stable registered ID
    // (full v0.1 registry per SPEC.md §10, GLN-009 reserved).
    for id in [
        "GLN-001", "GLN-002", "GLN-003", "GLN-004", "GLN-005", "GLN-006", "GLN-007", "GLN-008",
        "GLN-009", "GLN-010", "GLN-011",
    ] {
        assert!(spec.contains(id), "rule registry is missing {id}");
    }

    // Reserved slots exist syntactically (SPEC.md §7, §9).
    assert!(
        spec.contains("crossref"),
        "reserved cross-Globus slot undocumented"
    );
    assert!(
        spec.contains("proper-time"),
        "reserved proper-time parameter undocumented"
    );
}

#[test]
fn test_spec_records_format_rationale() {
    let spec = spec_text();

    // EARS clause 2: the serialization choice and its rationale are recorded
    // in the durable home (INT-0001 Rationale designates SPEC.md for AC2).
    assert!(
        spec.contains("hand-written"),
        "SPEC.md must record the hand-written grammar decision"
    );
    assert!(
        spec.contains("TOML/YAML/JSON"),
        "SPEC.md must record the rejected external formats"
    );
    assert!(
        spec.contains("durable home"),
        "SPEC.md must identify itself as the durable format home"
    );
    assert!(
        spec.contains("INT-0001"),
        "SPEC.md must anchor to the stable intent"
    );
}
