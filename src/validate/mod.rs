//! Closed-world validation layer (SPEC.md §4–§10).
//!
//! Phase 1 (this module): symbol collection plus per-declaration reference
//! checks — GLN-001/002/003/008/010/011 (T-003). Phase 2 (`nesting` and
//! `edges` submodules): containment-graph and edge-topology rules —
//! GLN-004/005/006/007 (T-004). Diagnostics are emitted in a deterministic
//! order: declaration source order first, graph-level checks after
//! (SPEC.md §3.7).

pub mod edges;
pub mod nesting;
pub mod rules;
pub mod symbols;

use crate::gln::ast::{Decl, GlobusFile};
use rules::{diag, Diagnostic, GLN_001, GLN_003, GLN_008, GLN_010};
use symbols::{Entity, SymbolTable};

/// Validate a parsed Globus file against the v0.1 rule set.
/// Returns every violation found (empty vec ⇔ valid file), ordered
/// deterministically.
pub fn validate(file: &GlobusFile) -> Vec<Diagnostic> {
    let (table, mut diags) = SymbolTable::collect(file);

    // ---- Phase 1: per-declaration reference checks, source order. ----
    for decl in &file.decls {
        match decl {
            Decl::Locus {
                name,
                kind,
                aspect,
                parent,
                boundary,
                span,
                ..
            } => {
                // Stratification (SPEC.md §3.2): every locus carries exactly
                // one classification under a declared kind.
                match kind {
                    None => diags.push(diag(
                        GLN_003,
                        format!("locus '{name}' lacks a kind classification"),
                        *span,
                    )),
                    Some(k) if !table.kinds.contains(k) => diags.push(diag(
                        GLN_003,
                        format!("locus '{name}' classified under undeclared kind '{k}'"),
                        *span,
                    )),
                    _ => {}
                }
                if let Some(a) = aspect {
                    if !table.aspects.contains(a) {
                        diags.push(diag(
                            GLN_008,
                            format!("locus '{name}' references undeclared aspect '{a}'"),
                            *span,
                        ));
                    }
                }
                // Parent must resolve to a declared locus (SPEC.md §3.3);
                // containment-legality and cycle checks belong to phase 2.
                if let Some(p) = parent {
                    match table.entities.get(p) {
                        None => diags.push(diag(
                            GLN_001,
                            format!("locus '{name}' references undeclared parent '{p}'"),
                            *span,
                        )),
                        Some(Entity::Locus) => {}
                        Some(other) => diags.push(diag(
                            GLN_001,
                            format!(
                                "locus '{name}' parent '{p}' resolves to {other:?}, not a locus"
                            ),
                            *span,
                        )),
                    }
                }
                if let Some(b) = boundary {
                    if !table.voids.contains(b) {
                        diags.push(diag(
                            GLN_001,
                            format!(
                                "locus '{name}' boundary '{b}' does not resolve to a declared void"
                            ),
                            *span,
                        ));
                    }
                }
            }
            Decl::NestRule {
                name,
                parent_kind,
                child_kind,
                span,
            } => {
                // Nest rules classify kinds; their kind references must be
                // declared (GLN-001 catch-all per SPEC.md §6).
                if !table.kinds.contains(parent_kind) {
                    diags.push(diag(
                        GLN_001,
                        format!(
                            "nest rule '{name}' references undeclared parent kind '{parent_kind}'"
                        ),
                        *span,
                    ));
                }
                if !table.kinds.contains(child_kind) {
                    diags.push(diag(
                        GLN_001,
                        format!(
                            "nest rule '{name}' references undeclared child kind '{child_kind}'"
                        ),
                        *span,
                    ));
                }
            }
            Decl::CrossRef { target, via, span } => {
                // Reserved slot: resolution is out of scope for v0.1
                // (SPEC.md §9) — reject rather than silently accept.
                diags.push(diag(
                    GLN_010,
                    format!(
                        "cross-Globus reference to '{target}' via '{via}' used, but resolution is out of scope for v0.1"
                    ),
                    *span,
                ));
            }
            // Identity/kind/aspect/void/edgekind declarations introduce names;
            // edges are validated in phase 2 (T-004).
            _ => {}
        }
    }

    // ---- Phase 2: containment graph + edge topology (deterministic
    // ordering: legality, then cycles/self-parentage, then edges). ----
    let links = nesting::collect_links(file, &table);
    diags.extend(nesting::check_legality(&links, &table));
    diags.extend(nesting::check_containment(file, &links));
    diags.extend(edges::check_edges(file, &table));

    diags
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::gln::ast::Span;

    fn span(line: usize) -> Span {
        Span {
            line,
            col_start: 0,
            col_end: 1,
        }
    }
    fn ident(name: &str) -> Decl {
        Decl::Identity {
            name: name.into(),
            span: span(1),
        }
    }
    fn kind(name: &str) -> Decl {
        Decl::Kind {
            name: name.into(),
            span: span(2),
        }
    }
    fn aspect(name: &str) -> Decl {
        Decl::Aspect {
            name: name.into(),
            span: span(2),
        }
    }
    fn void_decl(name: &str) -> Decl {
        Decl::Void {
            name: name.into(),
            span: span(2),
        }
    }
    fn locus(name: &str, k: Option<&str>, parent: Option<&str>, boundary: Option<&str>) -> Decl {
        Decl::Locus {
            name: name.into(),
            kind: k.map(str::to_owned),
            aspect: None,
            parent: parent.map(str::to_owned),
            boundary: boundary.map(str::to_owned),
            integral: None,
            dynamics: vec![],
            span: span(3),
        }
    }
    fn crossref(target: &str, via: &str) -> Decl {
        Decl::CrossRef {
            target: target.into(),
            via: via.into(),
            span: span(4),
        }
    }
    fn file(decls: Vec<Decl>) -> GlobusFile {
        GlobusFile { decls }
    }
    fn rules_of(diags: &[Diagnostic]) -> Vec<&str> {
        diags.iter().map(|d| d.rule_id).collect()
    }

    #[test]
    fn test_valid_minimal_file_has_no_diagnostics() {
        let f = file(vec![
            ident("demo"),
            kind("room"),
            aspect("play"),
            void_decl("threshold"),
            // Containment requires a matching nesting rule (SPEC.md §5);
            // this minimal world authorises room-within-room.
            Decl::NestRule {
                name: "room-in-room".into(),
                parent_kind: "room".into(),
                child_kind: "room".into(),
                span: span(2),
            },
            locus("hall", Some("room"), None, None),
            locus("crypt", Some("room"), Some("hall"), Some("threshold")),
        ]);
        let diags = validate(&f);
        assert!(
            diags.is_empty(),
            "valid file must pass clean, got {diags:?}"
        );
    }

    #[test]
    fn test_undeclared_reference_rejected_gln001() {
        // Parent referencing an entity that does not exist.
        let f = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", Some("room"), Some("ghost"), None),
        ]);
        let diags = validate(&f);
        assert_eq!(rules_of(&diags), vec!["GLN-001"]);
        assert!(
            diags[0].message.contains("ghost"),
            "got: {}",
            diags[0].message
        );

        // Boundary referencing an undeclared void (same catch-all rule).
        let f2 = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", Some("room"), None, Some("missing-void")),
        ]);
        let diags2 = validate(&f2);
        assert_eq!(rules_of(&diags2), vec!["GLN-001"]);

        // Parent resolving to a non-locus entity is also GLN-001.
        let f3 = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", Some("room"), Some("room"), None),
        ]);
        let diags3 = validate(&f3);
        assert_eq!(rules_of(&diags3), vec!["GLN-001"]);
        assert!(diags3[0].message.contains("not a locus"));
    }

    #[test]
    fn test_duplicate_identity_rejected_gln002() {
        let f = file(vec![ident("alpha"), kind("room"), ident("beta")]);
        let diags = validate(&f);
        assert!(diags
            .iter()
            .any(|d| d.rule_id == "GLN-002" && d.message.contains("identity")));

        // Zero identities is the same rule (SPEC.md §3.1: exactly one).
        let f2 = file(vec![kind("room"), locus("hall", Some("room"), None, None)]);
        let diags2 = validate(&f2);
        assert!(diags2
            .iter()
            .any(|d| d.rule_id == "GLN-002" && d.message.contains("no Globus identity")));

        // Same-name duplicate identities: exactly one GLN-002 for the surplus
        // declaration and no GLN-011 noise (single-rule reporting, SPEC §6).
        let f3 = file(vec![ident("same"), kind("room"), ident("same")]);
        let diags3 = validate(&f3);
        let gln002_count = diags3.iter().filter(|d| d.rule_id == "GLN-002").count();
        assert_eq!(
            gln002_count, 1,
            "expected exactly one GLN-002, got {diags3:?}"
        );
        assert!(!diags3.iter().any(|d| d.rule_id == "GLN-011"));
    }

    #[test]
    fn test_unknown_type_of_type_rejected_gln003() {
        // Classification under an undeclared kind.
        let f = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", Some("wizard"), None, None),
        ]);
        let diags = validate(&f);
        assert_eq!(rules_of(&diags), vec!["GLN-003"]);
        assert!(diags[0].message.contains("wizard"));

        // Missing classification entirely.
        let f2 = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", None, None, None),
        ]);
        let diags2 = validate(&f2);
        assert_eq!(rules_of(&diags2), vec!["GLN-003"]);
        assert!(diags2[0].message.contains("lacks"));
    }

    #[test]
    fn test_cross_globus_slot_rejected_gln010() {
        // Everything else valid: the reserved slot still rejects (SPEC.md §9).
        let f = file(vec![
            ident("demo"),
            kind("room"),
            locus("hall", Some("room"), None, None),
            crossref("other-globus", "hall"),
        ]);
        let diags = validate(&f);
        assert_eq!(rules_of(&diags), vec!["GLN-010"]);
        assert!(diags[0].message.contains("other-globus"));
        assert!(diags[0].message.contains("out of scope"));
    }

    #[test]
    fn test_aspect_violation_rejected_gln008() {
        let f = file(vec![
            ident("demo"),
            kind("room"),
            Decl::Locus {
                name: "hall".into(),
                kind: Some("room".into()),
                aspect: Some("nonexistent".into()),
                parent: None,
                boundary: None,
                integral: None,
                dynamics: vec![],
                span: span(3),
            },
        ]);
        let diags = validate(&f);
        assert_eq!(rules_of(&diags), vec!["GLN-008"]);
    }

    #[test]
    fn test_duplicate_entity_rejected_gln011() {
        // Flat namespace: a locus may not reuse a declared kind's name.
        let f = file(vec![
            ident("demo"),
            kind("room"),
            locus("room", Some("room"), None, None),
        ]);
        let diags = validate(&f);
        assert!(diags
            .iter()
            .any(|d| d.rule_id == "GLN-011" && d.message.contains("duplicate")));
    }

    #[test]
    fn test_nest_rule_undeclared_kind_rejected_gln001() {
        let f = file(vec![
            ident("demo"),
            kind("room"),
            Decl::NestRule {
                name: "r1".into(),
                parent_kind: "room".into(),
                child_kind: "phantom".into(),
                span: span(5),
            },
        ]);
        let diags = validate(&f);
        assert_eq!(rules_of(&diags), vec!["GLN-001"]);
        assert!(diags[0].message.contains("phantom"));
    }

    #[test]
    fn test_full_pipeline_valid_world_has_no_diagnostics() {
        // Phase 1 + phase 2 composed on a small but complete world:
        // taxonomy chain (globe ⊃ region), void boundary, and a typed edge.
        let f = file(vec![
            ident("pipeline-demo"),
            kind("globe"),
            kind("region"),
            kind("room"),
            aspect("play"),
            void_decl("threshold"),
            Decl::NestRule {
                name: "globe-holds-region".into(),
                parent_kind: "globe".into(),
                child_kind: "region".into(),
                span: span(6),
            },
            Decl::Locus {
                name: "earth".into(),
                kind: Some("globe".into()),
                aspect: Some("play".into()),
                parent: None,
                boundary: None,
                integral: Some("sphere(r=6371)".into()),
                dynamics: vec![],
                span: span(7),
            },
            Decl::Locus {
                name: "europe".into(),
                kind: Some("region".into()),
                aspect: None,
                parent: Some("earth".into()),
                boundary: None,
                integral: None,
                dynamics: vec![],
                span: span(8),
            },
            locus("hall", Some("room"), None, Some("threshold")),
            Decl::EdgeKind {
                name: "door".into(),
                span: span(9),
            },
            Decl::Edge {
                kind: "door".into(),
                from: "hall".into(),
                to: "hall".into(),
                span: span(10),
            },
        ]);
        let diags = validate(&f);
        assert!(
            diags.is_empty(),
            "valid world must pass clean, got {diags:?}"
        );
    }
}
