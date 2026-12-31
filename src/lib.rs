//! Globus Notation (GLN) reference implementation.
//!
//! Modules:
//! - [`gln`]: lexical analysis, AST, and parser for GLN v0.1 (SPEC.md §2–§3).
//! - [`validate`]: closed-world symbol table and rule checks (SPEC.md §4–§10).

pub mod gln;
pub mod validate;
