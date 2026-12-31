//! AST node types for GLN v0.1 (SPEC.md §3).
//!
//! The parser preserves declaration source order and attaches a [`Span`] to
//! every declaration; validation is order-independent after symbol collection
//! (SPEC.md §3.7).

/// Source span of one declaration: 1-based line number and 0-based byte
/// column range within that line (end exclusive).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Span {
    pub line: usize,
    pub col_start: usize,
    pub col_end: usize,
}

/// One deterministic dynamics action with raw `key=value` arguments
/// (SPEC.md §7). Values are never evaluated in v0.1.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DynamicsAction {
    /// One of `appears`, `disappears`, `change`.
    pub action: String,
    /// Raw argument tokens as written, e.g. `["at=proper-time"]`.
    pub args: Vec<String>,
    pub span: Span,
}

/// A single top-level declaration, in source order.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Decl {
    /// `globus <name>` — identity declaration (SPEC.md §3.1).
    Identity { name: String, span: Span },
    /// `kind <name>` — type-of-type classification stratum (SPEC.md §3.2).
    Kind { name: String, span: Span },
    /// `aspect <name>` — descriptive aspect registry (SPEC.md §3.2).
    Aspect { name: String, span: Span },
    /// `void <name>` — empty boundary type (SPEC.md §3.4).
    Void { name: String, span: Span },
    /// `locus <name> <fields...>` — the first always-declared type
    /// (SPEC.md §3.3). Optional fields are parsed leniently into `Option`s;
    /// required-field presence is a validation concern (GLN-003), not syntax.
    Locus {
        name: String,
        kind: Option<String>,
        aspect: Option<String>,
        parent: Option<String>,
        boundary: Option<String>,
        integral: Option<String>,
        dynamics: Vec<DynamicsAction>,
        span: Span,
    },
    /// `nest rule <name> parent=<kind> child=<kind>` (SPEC.md §3.5).
    NestRule {
        name: String,
        parent_kind: String,
        child_kind: String,
        span: Span,
    },
    /// `edgekind <name>` — topology connection kind (SPEC.md §3.6).
    EdgeKind { name: String, span: Span },
    /// `edge <kind> from=<locus> to=<locus>` (SPEC.md §3.6).
    Edge {
        kind: String,
        from: String,
        to: String,
        span: Span,
    },
    /// `crossref <target> via=<locus>` — reserved slot, rejected semantically
    /// with GLN-010 (SPEC.md §9).
    CrossRef {
        target: String,
        via: String,
        span: Span,
    },
}

impl Decl {
    /// Declared entity name owned by this declaration (identity names
    /// included; flat per-file namespace per SPEC.md §8).
    pub fn declared_name(&self) -> &str {
        match self {
            Decl::Identity { name, .. }
            | Decl::Kind { name, .. }
            | Decl::Aspect { name, .. }
            | Decl::Void { name, .. }
            | Decl::Locus { name, .. }
            | Decl::NestRule { name, .. }
            | Decl::EdgeKind { name, .. }
            | Decl::CrossRef { target: name, .. } => name,
            Decl::Edge { .. } => "", // edges are anonymous references, not named entities
        }
    }
}

/// A parsed GLN file: declarations in source order plus the collected
/// identity declarations (count checked against GLN-002 at validation time).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct GlobusFile {
    pub decls: Vec<Decl>,
}

impl GlobusFile {
    /// Number of `globus` identity declarations in source order.
    pub fn identity_count(&self) -> usize {
        self.decls
            .iter()
            .filter(|d| matches!(d, Decl::Identity { .. }))
            .count()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_declared_name_covers_every_entity_form() {
        let span = Span {
            line: 1,
            col_start: 0,
            col_end: 5,
        };
        let cases = vec![
            Decl::Identity {
                name: "demo".into(),
                span: span.clone(),
            },
            Decl::Kind {
                name: "room".into(),
                span: span.clone(),
            },
            Decl::Aspect {
                name: "play".into(),
                span: span.clone(),
            },
            Decl::Void {
                name: "threshold".into(),
                span: span.clone(),
            },
            Decl::Locus {
                name: "hall".into(),
                kind: Some("room".into()),
                aspect: None,
                parent: None,
                boundary: None,
                integral: None,
                dynamics: vec![],
                span: span.clone(),
            },
            Decl::NestRule {
                name: "r1".into(),
                parent_kind: "a".into(),
                child_kind: "b".into(),
                span: span.clone(),
            },
            Decl::EdgeKind {
                name: "door".into(),
                span: span.clone(),
            },
            Decl::CrossRef {
                target: "other".into(),
                via: "hall".into(),
                span: span.clone(),
            },
        ];
        for d in cases {
            assert!(!d.declared_name().is_empty());
        }
    }
}
