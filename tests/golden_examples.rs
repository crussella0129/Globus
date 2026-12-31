//! Integration tests for the golden examples (test-plan: Integration Tests —
//! Parser → validator pipeline). These compose T-002 (parse), T-003/T-004
//! (validate) over real files shipped in `examples/`.

use globus::gln::ast::{Decl, GlobusFile};
use globus::gln::parse;
use globus::validate::validate;

fn load_example(name: &str) -> String {
    let path = concat!(env!("CARGO_MANIFEST_DIR"), "/examples/");
    std::fs::read_to_string(format!("{path}{name}"))
        .unwrap_or_else(|e| panic!("golden example {name} must be readable: {e}"))
}

fn parse_example(name: &str) -> GlobusFile {
    parse(&load_example(name)).unwrap_or_else(|e| panic!("golden example {name} must parse: {e}"))
}

/// Longest containment-chain length (number of parent links) over the file's
/// loci, computed structurally from the AST.
fn max_containment_depth(file: &GlobusFile) -> usize {
    let mut parent_of = std::collections::HashMap::new();
    for decl in &file.decls {
        if let Decl::Locus {
            name,
            parent: Some(p),
            ..
        } = decl
        {
            parent_of.insert(name.as_str(), p.as_str());
        }
    }
    let mut best = 0usize;
    for child in parent_of.keys().copied().collect::<Vec<_>>() {
        // Walk child → … → root counting links; guard against revisits.
        let mut cur = child;
        let mut depth = 0usize;
        let mut seen = vec![child];
        while let Some(p) = parent_of.get(cur) {
            if seen.contains(p) {
                break; // validator rejects cycles; defensive stop here
            }
            seen.push(*p);
            depth += 1;
            cur = *p;
        }
        best = best.max(depth);
    }
    best
}

#[test]
fn test_golden_earth_validates_clean() {
    let file = parse_example("earth.glob");
    let diags = validate(&file);
    assert!(
        diags.is_empty(),
        "earth.glob must validate with zero diagnostics, got {diags:?}"
    );
}

#[test]
fn test_golden_earth_structure_matches_readme_scenario() {
    let file = parse_example("earth.glob");

    // Containment chain depth ≥ 2 (globe ⊃ landmass ⊃ nation ⊃ city = 3 links).
    assert!(
        max_containment_depth(&file) >= 2,
        "earth.glob must demonstrate a nesting chain of depth ≥ 2"
    );

    // Sphere-integral descriptor declared as data (never solved in v0.1).
    let has_sphere_integral = file.decls.iter().any(|d| match d {
        Decl::Locus {
            integral: Some(i), ..
        } => i.starts_with("sphere("),
        _ => false,
    });
    assert!(
        has_sphere_integral,
        "earth.glob must declare a sphere integral descriptor"
    );

    // Borders changing over proper time: declarable dynamics present, stored
    // verbatim (T-006/C-001 shared guarantee; earth uses `change`).
    let has_change_dynamics = file.decls.iter().any(|d| match d {
        Decl::Locus { dynamics, .. } => dynamics
            .iter()
            .any(|a| a.action == "change" && a.args.iter().any(|arg| arg == "border=proper-time")),
        _ => false,
    });
    assert!(
        has_change_dynamics,
        "earth.glob must declare border change over proper-time (SPEC.md §7)"
    );
}

#[test]
fn test_golden_dungeon_validates_clean() {
    let file = parse_example("dungeon.glob");
    let diags = validate(&file);
    assert!(
        diags.is_empty(),
        "dungeon.glob must validate with zero diagnostics, got {diags:?}"
    );
}

#[test]
fn test_golden_dungeon_topology_uses_declared_kinds() {
    let file = parse_example("dungeon.glob");

    let locus_names: Vec<&str> = file
        .decls
        .iter()
        .filter_map(|d| match d {
            Decl::Locus { name, .. } => Some(name.as_str()),
            _ => None,
        })
        .collect();
    let declared_edge_kinds: Vec<&str> = file
        .decls
        .iter()
        .filter_map(|d| match d {
            Decl::EdgeKind { name, .. } => Some(name.as_str()),
            _ => None,
        })
        .collect();

    let mut edges: Vec<(&str, &str, &str)> = Vec::new();
    for decl in &file.decls {
        if let Decl::Edge { kind, from, to, .. } = decl {
            edges.push((kind, from, to));
        }
    }
    assert!(
        !edges.is_empty(),
        "dungeon.glob must connect rooms with edges"
    );

    // At least two distinct topology kinds, per the locked plan's AC3(b).
    let mut distinct: Vec<&str> = edges.iter().map(|(k, _, _)| *k).collect();
    distinct.sort_unstable();
    distinct.dedup();
    assert!(
        distinct.len() >= 2,
        "expected ≥ 2 distinct topology kinds, got {distinct:?}"
    );
    for required in ["door", "valley-pass", "descent"] {
        assert!(
            declared_edge_kinds.contains(&required),
            "topology kind '{required}' must be declared"
        );
    }

    // Every endpoint resolves to a declared locus (wikilink closure).
    for (kind, from, to) in &edges {
        assert!(
            locus_names.contains(from),
            "edge kind={kind} endpoint '{from}' is not a declared locus"
        );
        assert!(
            locus_names.contains(to),
            "edge kind={kind} endpoint '{to}' is not a declared locus"
        );
    }
}

#[test]
fn test_dungeon_dynamics_slots_parse_unevaluated() {
    let file = parse_example("dungeon.glob");

    // All three deterministic declaration kinds (INT-0001 Intent; critique
    // C-001): appears, disappears, and change must each be exercised.
    fn find_args<'a>(file: &'a GlobusFile, locus_name: &str, action: &str) -> Option<Vec<&'a str>> {
        file.decls.iter().find_map(|d| match d {
            Decl::Locus { name, dynamics, .. } if name == locus_name => dynamics
                .iter()
                .find(|a| a.action == action)
                .map(|a| a.args.iter().map(String::as_str).collect()),
            _ => None,
        })
    }

    assert_eq!(
        find_args(&file, "hidden-shaft", "appears"),
        Some(vec!["at=proper-time"]),
        "appears slot must parse with verbatim args"
    );
    assert_eq!(
        find_args(&file, "flooded-gallery", "change"),
        Some(vec!["water-level=proper-time"]),
        "change slot must parse with verbatim args"
    );
    assert_eq!(
        find_args(&file, "moradin-shrine", "disappears"),
        Some(vec!["when=guardian-falls"]),
        "disappears slot must parse with verbatim args"
    );

    // Declaration-only semantics: validation emits nothing about dynamics
    // (the zero-diagnostics guarantee is asserted in
    // test_golden_dungeon_validates_clean).
    let diags = validate(&file);
    assert!(
        diags.is_empty(),
        "dynamics must pass through unevaluated, got {diags:?}"
    );
}
