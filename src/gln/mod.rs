//! GLN grammar: AST nodes and the line-oriented parser (SPEC.md §2–§3).

pub mod ast;
pub mod parse;

pub use ast::{Decl, DynamicsAction, GlobusFile, Span};
pub use parse::{parse, ParseError};
