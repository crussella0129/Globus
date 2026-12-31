//! Symbol collection for the closed-world model (SPEC.md §6, §8).
//!
//! Collects every declared name into one flat per-file namespace, records
//! entity classes, and emits the collection-phase rules: duplicate identity
//! (GLN-002), duplicate entity declarations (GLN-011), and missing identity
//! (GLN-002). Reference checking itself lives in [`crate::validate`].

use std::collections::{HashMap, HashSet};

use crate::gln::ast::{Decl, GlobusFile, Span};

use super::rules::{diag, Diagnostic, GLN_002, GLN_011};

/// Entity classes sharing the flat per-file namespace (SPEC.md §8).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Entity {
    Identity,
    Kind,
    Aspect,
    Void,
    Locus,
    NestRule,
    EdgeKind,
}

/// What the validator needs to know about a declared locus.
#[derive(Debug, Clone)]
pub struct LocusInfo {
    pub kind: Option<String>,
    pub parent: Option<String>,
    pub decl_index: usize,
}

/// First-declaration-wins symbol table plus containment/taxonomy metadata.
#[derive(Debug, Default)]
pub struct SymbolTable {
    pub entities: HashMap<String, Entity>,
    pub kinds: HashSet<String>,
    pub aspects: HashSet<String>,
    pub voids: HashSet<String>,
    pub edge_kinds: HashSet<String>,
    pub loci: HashMap<String, LocusInfo>,
    /// (rule name, parent kind, child kind) in declaration order.
    pub nest_rules: Vec<(String, String, String)>,
}

fn span_of(decl: &Decl) -> Span {
    match decl {
        Decl::Identity { span, .. }
        | Decl::Kind { span, .. }
        | Decl::Aspect { span, .. }
        | Decl::Void { span, .. }
        | Decl::Locus { span, .. }
        | Decl::NestRule { span, .. }
        | Decl::EdgeKind { span, .. }
        | Decl::Edge { span, .. }
        | Decl::CrossRef { span, .. } => *span,
    }
}

fn entity_of(decl: &Decl) -> Option<Entity> {
    match decl {
        Decl::Identity { .. } => Some(Entity::Identity),
        Decl::Kind { .. } => Some(Entity::Kind),
        Decl::Aspect { .. } => Some(Entity::Aspect),
        Decl::Void { .. } => Some(Entity::Void),
        Decl::Locus { .. } => Some(Entity::Locus),
        Decl::NestRule { .. } => Some(Entity::NestRule),
        Decl::EdgeKind { .. } => Some(Entity::EdgeKind),
        // Edges and cross-references are usages, not declarations; they
        // never enter the namespace (SPEC.md §8–§9).
        Decl::Edge { .. } | Decl::CrossRef { .. } => None,
    }
}

impl SymbolTable {
    /// Collect all declarations in source order. Diagnostics are emitted in
    /// source order (deterministic per SPEC.md §3.7).
    pub fn collect(file: &GlobusFile) -> (SymbolTable, Vec<Diagnostic>) {
        let mut table = SymbolTable::default();
        let mut diags = Vec::new();
        let mut seen: HashMap<String, Entity> = HashMap::new();

        for (idx, decl) in file.decls.iter().enumerate() {
            // Edges and crossrefs carry no declared name; reference checks own them.
            let Some(entity) = entity_of(decl) else {
                continue;
            };
            let name = decl.declared_name().to_string();
            if let Some(previous) = seen.get(&name) {
                let previous = *previous;
                if entity == Entity::Identity && previous == Entity::Identity {
                    // Same-name duplicate identities are reported by the
                    // identity-count pass below (SPEC.md §3.1): exactly one
                    // diagnostic per surplus declaration, never two rules.
                    continue;
                }
                diags.push(diag(
                    GLN_011,
                    format!("duplicate declaration of '{name}'"),
                    span_of(decl),
                ));
                continue; // first declaration wins; duplicates add no new symbols
            }
            seen.insert(name.clone(), entity);
            table.entities.insert(name.clone(), entity);
            match decl {
                Decl::Identity { .. } => {}
                Decl::Kind { name: n, .. } => {
                    table.kinds.insert(n.clone());
                }
                Decl::Aspect { name: n, .. } => {
                    table.aspects.insert(n.clone());
                }
                Decl::Void { name: n, .. } => {
                    table.voids.insert(n.clone());
                }
                Decl::EdgeKind { name: n, .. } => {
                    table.edge_kinds.insert(n.clone());
                }
                Decl::Locus { kind, parent, .. } => {
                    table.loci.insert(
                        name.clone(),
                        LocusInfo {
                            kind: kind.clone(),
                            parent: parent.clone(),
                            decl_index: idx,
                        },
                    );
                }
                Decl::NestRule {
                    name: n,
                    parent_kind,
                    child_kind,
                    ..
                } => {
                    table
                        .nest_rules
                        .push((n.clone(), parent_kind.clone(), child_kind.clone()));
                }
                Decl::CrossRef { .. } | Decl::Edge { .. } => {}
            }
        }

        // Identity rule (SPEC.md §3.1): exactly one `globus` declaration per
        // file. Zero → one file-level diagnostic; n ≥ 2 → one diagnostic per
        // surplus declaration in source order, regardless of names.
        let identities: Vec<&Decl> = file
            .decls
            .iter()
            .filter(|d| matches!(d, Decl::Identity { .. }))
            .collect();
        match identities.len() {
            0 => diags.push(diag(
                GLN_002,
                "file declares no Globus identity",
                Span {
                    line: 1,
                    col_start: 0,
                    col_end: 0,
                },
            )),
            1 => {}
            _ => {
                for extra in &identities[1..] {
                    if let Decl::Identity { name, span } = extra {
                        diags.push(diag(
                            GLN_002,
                            format!("duplicate Globus identity declaration '{name}'"),
                            *span,
                        ));
                    }
                }
            }
        }
        (table, diags)
    }
}
