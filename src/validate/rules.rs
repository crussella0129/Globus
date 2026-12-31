//! Rule-ID registry and diagnostic type (SPEC.md §4 and §10).
//!
//! Every validation failure names exactly one registered rule. Specificity
//! order per SPEC.md §6: kind → GLN-003, aspect → GLN-008, edge endpoint →
//! GLN-006, edge kind → GLN-007, everything else → GLN-001.

use crate::gln::ast::Span;

pub const GLN_001: &str = "GLN-001";
pub const GLN_002: &str = "GLN-002";
pub const GLN_003: &str = "GLN-003";
pub const GLN_004: &str = "GLN-004";
pub const GLN_005: &str = "GLN-005";
pub const GLN_006: &str = "GLN-006";
pub const GLN_007: &str = "GLN-007";
pub const GLN_008: &str = "GLN-008";
/// Reserved — intentionally unused in v0.1 (SPEC.md §10).
pub const GLN_009: &str = "GLN-009";
pub const GLN_010: &str = "GLN-010";
pub const GLN_011: &str = "GLN-011";

/// The v0.1 registry, in ID order (SPEC.md §10).
pub const REGISTERED_RULES: [&str; 11] = [
    GLN_001, GLN_002, GLN_003, GLN_004, GLN_005, GLN_006, GLN_007, GLN_008, GLN_009, GLN_010,
    GLN_011,
];

/// One rejection naming its violated rule (SPEC.md §4).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Diagnostic {
    pub rule_id: &'static str,
    pub message: String,
    pub span: Span,
}

pub fn diag(rule_id: &'static str, message: impl Into<String>, span: Span) -> Diagnostic {
    Diagnostic {
        rule_id,
        message: message.into(),
        span,
    }
}

impl std::fmt::Display for Diagnostic {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "[{}] {} (line {}: {}-{})",
            self.rule_id, self.message, self.span.line, self.span.col_start, self.span.col_end
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn registry_is_unique_and_complete() {
        let mut sorted = REGISTERED_RULES.to_vec();
        sorted.sort_unstable();
        let mut dedup = sorted.clone();
        dedup.dedup();
        assert_eq!(
            dedup.len(),
            REGISTERED_RULES.len(),
            "registry entries must be unique"
        );
        assert_eq!(REGISTERED_RULES.len(), 11);
        for id in REGISTERED_RULES {
            assert!(id.starts_with("GLN-"), "malformed rule id {id}");
        }
    }

    #[test]
    fn diagnostic_display_matches_spec_format() {
        let d = diag(
            GLN_001,
            "undeclared reference 'ghost'",
            Span {
                line: 3,
                col_start: 7,
                col_end: 12,
            },
        );
        assert_eq!(
            d.to_string(),
            "[GLN-001] undeclared reference 'ghost' (line 3: 7-12)"
        );
    }
}
