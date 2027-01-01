//! SPEC v0.2 canonical-form, identity, and cross-platform path rules
//! (Sprint 2 T-202 E-1..E-4). Pure stdlib file reads.

fn read_file(rel: &str) -> String {
    let p = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join(rel);
    std::fs::read_to_string(&p).unwrap_or_else(|e| panic!("must read {}: {e}", p.display()))
}

fn slice_between<'a>(text: &'a str, start: &str, end: &str) -> &'a str {
    let s = text
        .find(start)
        .unwrap_or_else(|| panic!("missing start marker {start:?}"))
        + start.len();
    let e = text[s..]
        .find(end)
        .map(|rel| s + rel)
        .unwrap_or_else(|| panic!("missing end marker {end:?} after {start:?}"));
    &text[s..e]
}

fn spec_section_181(spec: &str) -> &str {
    slice_between(spec, "### 18.1 Canonical form", "### 18.2 Content identity")
}

fn spec_section_182(spec: &str) -> &str {
    slice_between(spec, "### 18.2 Content identity", "### 18.3")
}

fn spec_section_171(spec: &str) -> &str {
    slice_between(spec, "### 17.1 Hosting and binding", "### 17.2")
}

fn readme_godelian_bullet(readme: &str) -> &str {
    slice_between(readme, "- **Gödelian", "\n- ")
}

#[test]
fn test_spec_canonical_total_tiebreak_and_labels() {
    let spec = read_file("SPEC.md");
    let sec = spec_section_181(&spec);
    assert!(sec.contains("sortLabel"), "defines sortLabel");
    assert!(sec.contains("path="), "host sort label by path=");
    assert!(
        sec.contains("edge kind `<kind>` for `edge`") || sec.contains("edge kind"),
        "edge sort label by edge kind"
    );
    assert!(sec.contains("crossref"), "crossref label mentioned");
    assert!(sec.contains("§14.1"), "sort rank order references §14.1");
    assert!(
        sec.contains("full canonical declaration line UTF-8 bytes"),
        "full canonical line UTF-8 tie-break present"
    );
    assert!(
        sec.contains("no two") && sec.contains("tie"),
        "states no two distinct canonical lines tie on full key"
    );
}

#[test]
fn test_spec_canonical_frame_placement_rule() {
    let spec = read_file("SPEC.md");
    let sec = spec_section_181(&spec);
    for needle in [
        "frame <globus>",
        "fixed first line",
        "kind=",
        "aspect=",
        "parent=",
        "boundary=",
        "integral=",
        "combine=disjoint-union",
        "UTF-8 byte order",
        "dynamics",
        "without BOM",
        "\\n",
    ] {
        assert!(
            sec.contains(needle),
            "§18.1 missing required canonical rule {needle:?}"
        );
    }
    assert!(
        sec.contains("omitting absent options"),
        "locus absent options omitted explicitly"
    );
}

#[test]
fn test_spec_identity_no_renaming_claim() {
    let spec = read_file("SPEC.md");
    let readme = read_file("README.md");
    let sec182_lc = spec_section_182(&spec).to_lowercase();
    let readme_bullet_lc = readme_godelian_bullet(&readme).to_lowercase();

    for (label, text) in [
        ("SPEC §18.2", &sec182_lc),
        ("README Gödelian bullet", &readme_bullet_lc),
    ] {
        assert!(
            !text.contains("stable under renaming"),
            "{label} must not contain 'stable under renaming'"
        );
        assert!(
            !text.contains("invariant under renaming"),
            "{label} must not contain 'invariant under renaming'"
        );
        for marker in ["declaration order", "comment", "format", "crlf"] {
            assert!(
                text.contains(marker),
                "{label} missing invariance marker {marker:?}"
            );
        }
    }
    assert!(
        sec182_lc.contains("declared name") && sec182_lc.contains("content identity"),
        "SPEC §18.2 states declared-name/byte changes affect content identity"
    );
}

#[test]
fn test_spec_host_path_cross_platform_rules() {
    let spec = read_file("SPEC.md");
    let sec = spec_section_171(&spec);
    assert!(sec.contains("`/"), "slash separator rule present");
    assert!(sec.contains("\\`"), "backslash prohibition mentioned");
    assert!(sec.contains(".."), ".. traversal prohibition present");
    assert!(sec.contains("GLN-014"), "case-collision mapped to GLN-014");
    assert!(
        sec.contains("ASCII case"),
        "case-collision stated via ASCII case"
    );
    for name in ["CON", "PRN", "NUL"] {
        assert!(sec.contains(name), "reserved device name {name} stated");
    }
}

#[test]
fn test_spec_v01_strings_still_intact() {
    let spec = read_file("SPEC.md");
    for required in [
        "### 3.1 Globus identity",
        "### 3.2 Kinds and aspects",
        "### 3.3 Locus",
        "### 3.4 Void / empty types",
        "### 3.5 Nesting rules",
        "### 3.6 Typed edges",
        "## 6. Closed-world existence rule",
        "type-of-type",
        "hand-written",
        "TOML/YAML/JSON",
        "durable home",
        "INT-0001",
    ] {
        assert!(
            spec.contains(required),
            "v0.1 pinned SPEC string lost: {required}"
        );
    }
}
