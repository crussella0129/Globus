//! Containment-graph validation (SPEC.md §3.5, §5): nesting-rule legality
//! (GLN-004) and acyclicity (GLN-005, including self-parentage).
//!
//! Containment is single-valued (`parent=` names one locus), so the induced
//! graph is a functional forest-plus-cycles; cycle detection walks parent
//! chains with gray/black marking and reports each cycle exactly once, at
//! the back edge that closes it. Diagnostics stay in declaration order.

use std::collections::HashMap;

use crate::gln::ast::{Decl, GlobusFile, Span};

use super::rules::{diag, Diagnostic, GLN_004, GLN_005};
use super::symbols::{Entity, SymbolTable};

/// One resolved containment link (child contained directly inside parent).
#[derive(Debug, Clone)]
pub struct ContainmentLink {
    pub child: String,
    pub parent: String,
    pub child_kind: Option<String>,
    pub span: Span,
}

/// Links whose parent resolves to a declared locus and is not the child
/// itself. Unresolved parents were already reported (GLN-001, phase 1);
/// self-parentage is handled by [`check_containment`] as GLN-005.
pub fn collect_links(file: &GlobusFile, table: &SymbolTable) -> Vec<ContainmentLink> {
    file.decls
        .iter()
        .filter_map(|decl| match decl {
            Decl::Locus {
                name,
                kind,
                parent: Some(p),
                span,
                ..
            } => {
                let resolves_to_locus = matches!(table.entities.get(p), Some(Entity::Locus));
                if !resolves_to_locus || p == name {
                    return None;
                }
                Some(ContainmentLink {
                    child: name.clone(),
                    parent: p.clone(),
                    child_kind: kind.clone(),
                    span: *span,
                })
            }
            _ => None,
        })
        .collect()
}

/// GLN-004: every containment pair must match a declared nesting rule on
/// (parent kind, child kind). Pairs whose kinds are missing/undeclared were
/// already reported as GLN-003 — skipping them here avoids double-reporting
/// one defect under two rules (SPEC.md §6).
pub fn check_legality(links: &[ContainmentLink], table: &SymbolTable) -> Vec<Diagnostic> {
    let mut diags = Vec::new();
    for link in links {
        let Some(child_kind) = link.child_kind.as_deref() else {
            continue;
        };
        if !table.kinds.contains(child_kind) {
            continue; // GLN-003 territory
        }
        let Some(parent_info) = table.loci.get(&link.parent) else {
            continue;
        };
        let Some(parent_kind) = parent_info.kind.as_deref() else {
            continue;
        };
        if !table.kinds.contains(parent_kind) {
            continue; // GLN-003 territory (parent side)
        }
        let matched = table
            .nest_rules
            .iter()
            .any(|(_, pk, ck)| pk == parent_kind && ck == child_kind);
        if !matched {
            diags.push(diag(
                GLN_004,
                format!(
                    "containment '{}' (kind={child_kind}) inside '{}' (kind={parent_kind}) \
                     violates nesting rules: no declared rule matches the (parent kind, child kind) pair",
                    link.child, link.parent
                ),
                link.span,
            ));
        }
    }
    diags
}

/// GLN-005: self-parentage and containment cycles. Each cycle is reported
/// once, naming its members in walk order.
pub fn check_containment(file: &GlobusFile, links: &[ContainmentLink]) -> Vec<Diagnostic> {
    let mut diags = Vec::new();

    // Self-parentage: a locus may not be its own parent (SPEC.md §3.3, §5).
    for decl in &file.decls {
        if let Decl::Locus {
            name,
            parent: Some(p),
            span,
            ..
        } = decl
        {
            if p == name {
                diags.push(diag(
                    GLN_005,
                    format!("locus '{name}' declares itself as parent (self-containment cycle)"),
                    *span,
                ));
            }
        }
    }

    // Cycle walk over the functional parent map. State: 0 = unvisited,
    // 1 = gray (on the current walk), 2 = black (fully explored).
    let mut parent_of: HashMap<String, String> = HashMap::new();
    let mut span_of: HashMap<String, Span> = HashMap::new();
    for link in links {
        parent_of.insert(link.child.clone(), link.parent.clone());
        span_of.entry(link.child.clone()).or_insert(link.span);
    }
    let mut state: HashMap<String, u8> = HashMap::new();

    for link in links {
        let mut path: Vec<String> = Vec::new();
        let mut cur = Some(link.child.clone());
        while let Some(node) = cur {
            match state.get(&node) {
                Some(2) => break, // already explored; no new cycle
                Some(1) => {
                    // Back edge: `node` is on the current walk → cycle closed.
                    let cycle_end = path
                        .iter()
                        .position(|p| *p == node)
                        .map(|i| &path[i..])
                        .unwrap_or(path.as_slice());
                    let mut members: Vec<String> = cycle_end.to_vec();
                    members.push(node.clone());
                    let chain = members
                        .iter()
                        .map(|m| format!("'{m}'"))
                        .collect::<Vec<_>>()
                        .join(" \u{2192} ");
                    let span = span_of.get(&node).copied().unwrap_or(link.span);
                    diags.push(diag(
                        GLN_005,
                        format!("containment cycle detected: {chain}"),
                        span,
                    ));
                    for p in &path {
                        state.insert(p.clone(), 2);
                    }
                    break;
                }
                _ => {
                    state.insert(node.clone(), 1);
                    path.push(node.clone());
                    cur = parent_of.get(&node).cloned();
                }
            }
        }
        for p in &path {
            state.insert(p.clone(), 2);
        }
    }
    diags
}

#[cfg(test)]
mod tests {
    use super::*;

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
    fn locus(name: &str, k: &str, parent: Option<&str>) -> Decl {
        Decl::Locus {
            name: name.into(),
            kind: Some(k.into()),
            aspect: None,
            parent: parent.map(str::to_owned),
            boundary: None,
            integral: None,
            dynamics: vec![],
            span: span(3),
        }
    }
    fn nest_rule(name: &str, pk: &str, ck: &str) -> Decl {
        Decl::NestRule {
            name: name.into(),
            parent_kind: pk.into(),
            child_kind: ck.into(),
            span: span(4),
        }
    }
    fn file(decls: Vec<Decl>) -> GlobusFile {
        GlobusFile { decls }
    }

    /// Build a table for graph-only tests (bypasses full validation).
    fn table_of(f: &GlobusFile) -> SymbolTable {
        SymbolTable::collect(f).0
    }

    #[test]
    fn test_legal_nesting_pair_passes() {
        let f = file(vec![
            ident("g"),
            kind("globe"),
            kind("region"),
            nest_rule("r1", "globe", "region"),
            locus("earth", "globe", None),
            locus("europe", "region", Some("earth")),
        ]);
        let t = table_of(&f);
        let links = collect_links(&f, &t);
        assert_eq!(links.len(), 1);
        assert!(check_legality(&links, &t).is_empty());
        assert!(check_containment(&f, &links).is_empty());
    }

    #[test]
    fn test_nesting_violation_rejected_gln004() {
        // Rule allows region-inside-globe only; city-inside-europe has no rule.
        let f = file(vec![
            ident("g"),
            kind("globe"),
            kind("region"),
            kind("city"),
            nest_rule("r1", "globe", "region"),
            locus("earth", "globe", None),
            locus("europe", "region", Some("earth")),
            locus("paris", "city", Some("europe")),
        ]);
        let t = table_of(&f);
        let links = collect_links(&f, &t);
        let diags = check_legality(&links, &t);
        assert_eq!(diags.len(), 1);
        assert_eq!(diags[0].rule_id, "GLN-004");
        assert!(diags[0].message.contains("paris") && diags[0].message.contains("europe"));
    }

    #[test]
    fn test_cycle_rejected_gln005() {
        // Two-node cycle: kinds covered by rules so legality stays silent;
        // the cycle itself must still be rejected (SPEC.md §5).
        let f = file(vec![
            ident("g"),
            kind("room"),
            nest_rule("r1", "room", "room"),
            locus("a", "room", Some("b")),
            locus("b", "room", Some("a")),
        ]);
        let t = table_of(&f);
        let links = collect_links(&f, &t);
        let diags = check_containment(&f, &links);
        assert_eq!(
            diags.len(),
            1,
            "each cycle reported exactly once, got {diags:?}"
        );
        assert_eq!(diags[0].rule_id, "GLN-005");
        assert!(
            diags[0].message.contains("\u{2192}"),
            "cycle members named: {}",
            diags[0].message
        );

        // Three-node cycle also yields exactly one diagnostic.
        let f3 = file(vec![
            ident("g"),
            kind("room"),
            nest_rule("r1", "room", "room"),
            locus("a", "room", Some("c")),
            locus("b", "room", Some("a")),
            locus("c", "room", Some("b")),
        ]);
        let t3 = table_of(&f3);
        let links3 = collect_links(&f3, &t3);
        let diags3 = check_containment(&f3, &links3);
        assert_eq!(diags3.len(), 1);
    }

    #[test]
    fn test_self_parent_rejected_gln005() {
        let f = file(vec![
            ident("g"),
            kind("room"),
            locus("loop", "room", Some("loop")),
        ]);
        let t = table_of(&f);
        let links = collect_links(&f, &t);
        assert!(links.is_empty(), "self-link excluded from graph");
        let diags = check_containment(&f, &links);
        assert_eq!(diags.len(), 1);
        assert_eq!(diags[0].rule_id, "GLN-005");
        assert!(diags[0].message.contains("itself"));
    }

    #[test]
    fn test_undeclared_kind_pair_skipped_not_double_reported() {
        // Child kind undeclared → GLN-003 territory; legality stays silent.
        let f = file(vec![
            ident("g"),
            kind("globe"),
            kind("region"),
            nest_rule("r1", "globe", "region"),
            locus("earth", "globe", None),
            locus("europe", "phantom-kind", Some("earth")),
        ]);
        let t = table_of(&f);
        let links = collect_links(&f, &t);
        assert!(check_legality(&links, &t).is_empty());
    }
}
