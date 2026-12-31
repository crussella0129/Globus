//! Edge-topology validation (SPEC.md §3.6): endpoint resolution (GLN-006)
//! and topology-kind declaration (GLN-007). Edges are directed as written;
//! v0.1 validates but never traverses them.

use crate::gln::ast::{Decl, GlobusFile};

use super::rules::{diag, Diagnostic, GLN_006, GLN_007};
use super::symbols::{Entity, SymbolTable};

/// Check every edge declaration in source order. Each violation instance
/// yields exactly one diagnostic (SPEC.md §6 specificity: endpoints →
/// GLN-006, kinds → GLN-007).
pub fn check_edges(file: &GlobusFile, table: &SymbolTable) -> Vec<Diagnostic> {
    let mut diags = Vec::new();
    for decl in &file.decls {
        if let Decl::Edge {
            kind,
            from,
            to,
            span,
        } = decl
        {
            if !table.edge_kinds.contains(kind) {
                diags.push(diag(
                    GLN_007,
                    format!("edge declares undeclared topology kind '{kind}'"),
                    *span,
                ));
            }
            for (role, endpoint) in [("from", from), ("to", to)] {
                match table.entities.get(endpoint) {
                    Some(Entity::Locus) => {}
                    Some(other) => diags.push(diag(
                        GLN_006,
                        format!(
                            "edge endpoint {role}='{endpoint}' resolves to {other:?}, not a declared locus"
                        ),
                        *span,
                    )),
                    None => diags.push(diag(
                        GLN_006,
                        format!("edge endpoint {role}='{endpoint}' is not a declared locus"),
                        *span,
                    )),
                }
            }
        }
    }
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
    fn void_decl(name: &str) -> Decl {
        Decl::Void {
            name: name.into(),
            span: span(2),
        }
    }
    fn edgekind(name: &str) -> Decl {
        Decl::EdgeKind {
            name: name.into(),
            span: span(2),
        }
    }
    fn locus(name: &str, k: &str) -> Decl {
        Decl::Locus {
            name: name.into(),
            kind: Some(k.into()),
            aspect: None,
            parent: None,
            boundary: None,
            integral: None,
            dynamics: vec![],
            span: span(3),
        }
    }
    fn edge(k: &str, from: &str, to: &str) -> Decl {
        Decl::Edge {
            kind: k.into(),
            from: from.into(),
            to: to.into(),
            span: span(5),
        }
    }
    fn file(decls: Vec<Decl>) -> GlobusFile {
        GlobusFile { decls }
    }
    fn table_of(f: &GlobusFile) -> SymbolTable {
        SymbolTable::collect(f).0
    }

    #[test]
    fn test_valid_edge_set_passes() {
        let f = file(vec![
            ident("g"),
            kind("room"),
            edgekind("door"),
            locus("hall", "room"),
            locus("crypt", "room"),
            edge("door", "hall", "crypt"),
        ]);
        let t = table_of(&f);
        assert!(check_edges(&f, &t).is_empty());
    }

    #[test]
    fn test_bad_endpoint_rejected_gln006() {
        // Unknown endpoint name.
        let f = file(vec![
            ident("g"),
            kind("room"),
            edgekind("door"),
            locus("hall", "room"),
            edge("door", "hall", "ghost"),
        ]);
        let t = table_of(&f);
        let diags = check_edges(&f, &t);
        assert_eq!(diags.len(), 1);
        assert_eq!(diags[0].rule_id, "GLN-006");
        assert!(diags[0].message.contains("ghost"));

        // Endpoint resolving to a non-locus entity (a void) is also GLN-006.
        let f2 = file(vec![
            ident("g"),
            kind("room"),
            void_decl("threshold"),
            edgekind("door"),
            locus("hall", "room"),
            edge("door", "hall", "threshold"),
        ]);
        let t2 = table_of(&f2);
        let diags2 = check_edges(&f2, &t2);
        assert_eq!(diags2.len(), 1);
        assert_eq!(diags2[0].rule_id, "GLN-006");
        assert!(diags2[0].message.contains("not a declared locus"));
    }

    #[test]
    fn test_unknown_edge_kind_rejected_gln007() {
        let f = file(vec![
            ident("g"),
            kind("room"),
            edgekind("door"),
            locus("hall", "room"),
            locus("crypt", "room"),
            edge("tunnel", "hall", "crypt"),
        ]);
        let t = table_of(&f);
        let diags = check_edges(&f, &t);
        assert_eq!(diags.len(), 1);
        assert_eq!(diags[0].rule_id, "GLN-007");
        assert!(diags[0].message.contains("tunnel"));
    }

    #[test]
    fn test_both_from_and_to_violations_reported() {
        let f = file(vec![
            ident("g"),
            kind("room"),
            edge("gate", "none1", "none2"),
        ]);
        let t = table_of(&f);
        let diags = check_edges(&f, &t);
        // GLN-007 (kind) + two GLN-006 endpoints = three distinct violations.
        assert_eq!(diags.len(), 3);
        assert_eq!(diags.iter().filter(|d| d.rule_id == "GLN-006").count(), 2);
        assert_eq!(diags.iter().filter(|d| d.rule_id == "GLN-007").count(), 1);
    }
}
