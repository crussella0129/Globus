//! `globus` CLI — reference validator entry point (SPEC.md §10).
//!
//! Contract:
//! - `globus validate <file>`: valid file → exit 0 with a stdout summary;
//!   validation diagnostics → exit 1 with every diagnostic on stderr;
//!   parse error → exit 2 with the `ParseError` context on stderr.
//! - Anything else (missing/unknown subcommand, unreadable file, stray
//!   arguments) → usage on stderr, exit 2.
//!
//! Standard library only, by design (INT-0001 serialization decision).

use globus::gln::parse;
use globus::validate::validate;

const USAGE: &str = "\
globus — Globus Notation (GLN) v0.1 reference tools

USAGE:
    globus validate <file>

Validate a GLN file against the v0.1 rule set (see SPEC.md). Exit codes:
    0  file is valid (summary printed to stdout)
    1  validation diagnostics found (each printed to stderr)
    2  parse error, unreadable file, or bad invocation
";

fn run(args: Vec<String>) -> i32 {
    let mut args = args.into_iter();
    let _bin = args.next();
    let Some(subcommand) = args.next() else {
        eprint!("{USAGE}");
        return 2;
    };
    if subcommand != "validate" {
        eprintln!("error: unknown subcommand '{subcommand}'");
        eprint!("{USAGE}");
        return 2;
    }
    let Some(path) = args.next() else {
        eprintln!("error: 'validate' requires a file path");
        eprint!("{USAGE}");
        return 2;
    };
    if args.next().is_some() {
        eprintln!("error: 'validate' takes exactly one file path");
        eprint!("{USAGE}");
        return 2;
    }

    let source = match std::fs::read_to_string(&path) {
        Ok(s) => s,
        Err(e) => {
            eprintln!("error: cannot read '{path}': {e}");
            return 2;
        }
    };

    let file = match parse(&source) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("{path}: parse error: {e}");
            return 2;
        }
    };

    let decls_checked = file.decls.len();
    let diags = validate(&file);
    if diags.is_empty() {
        println!("checked {decls_checked} declarations, 0 diagnostics");
        return 0;
    }
    for d in &diags {
        eprintln!("{d}");
    }
    eprintln!(
        "checked {decls_checked} declarations, {} diagnostic(s)",
        diags.len()
    );
    1
}

fn main() {
    std::process::exit(run(std::env::args().collect()));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn usage_text_documents_exit_codes() {
        assert!(USAGE.contains("globus validate <file>"));
        for code in ["0", "1", "2"] {
            assert!(USAGE.contains(code), "usage must document exit code {code}");
        }
    }
}
