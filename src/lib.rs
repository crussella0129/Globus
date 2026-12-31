//! Globus Notation (GLN) reference implementation.
//!
//! Modules:
//! - [`gln`]: lexical analysis, AST, and parser for GLN v0.1 (SPEC.md §2–§3).
//! - `validate` (added in T-003): closed-world symbol table and rule checks.

pub mod gln;
