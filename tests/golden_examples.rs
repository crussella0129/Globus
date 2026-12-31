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
