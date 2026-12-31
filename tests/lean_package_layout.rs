//! Layout guards for the `lean/` Lake package and LF `.gitattributes` rules
//! (Sprint 2 T-201 E-1..E-3). Pure stdlib file reads; no Lean binary required.

use std::path::PathBuf;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

#[test]
fn test_lean_toolchain_pinned_lf() {
    let bytes =
        std::fs::read(root().join("lean/lean-toolchain")).expect("lean/lean-toolchain must exist");
    assert_eq!(
        bytes, b"leanprover/lean4:v4.37.1\n",
        "lean-toolchain must pin exact toolchain with single LF and no CR"
    );
}

#[test]
fn test_gitattributes_enforces_lf_for_scripts_and_lean() {
    let text =
        std::fs::read_to_string(root().join(".gitattributes")).expect(".gitattributes must exist");
    let lines: Vec<&str> = text
        .lines()
        .map(str::trim)
        .filter(|l| !l.is_empty())
        .collect();
    for pat in ["*.sh", "*.lean", "lean-toolchain"] {
        assert!(
            lines
                .iter()
                .any(|l| l.split_whitespace().next() == Some(pat) && l.contains("text eol=lf")),
            ".gitattributes must pin 'text eol=lf' for {pat}; got lines: {lines:?}"
        );
    }
}

#[test]
fn test_gitignore_ignores_lake_dir() {
    let text = std::fs::read_to_string(root().join(".gitignore")).expect(".gitignore must exist");
    assert!(
        text.lines().any(|l| l.trim() == "lean/.lake/"),
        ".gitignore must ignore lean/.lake/"
    );
    assert!(
        text.contains("# >>> sprint-loops >>>"),
        "Sprint Loops open marker preserved"
    );
    assert!(
        text.contains("# <<< sprint-loops <<<"),
        "Sprint Loops close marker preserved"
    );
}
