//! End-to-end CLI contract tests (test-plan: End-to-End Tests).
//!
//! Spawns the compiled binary through `env!("CARGO_BIN_EXE_globus")` — which
//! compiles only if the binary target exists — so zero dev-dependencies are
//! required and AC5's single-command property (`cargo test`) is proven by
//! construction (critique C-003 resolution).

use std::process::Command;

fn globus_bin() -> &'static str {
    env!("CARGO_BIN_EXE_globus")
}

fn repo_path(relative: &str) -> String {
    concat!(env!("CARGO_MANIFEST_DIR"), "/").to_string() + relative
}

/// Fixture stem → the rule the CLI must surface for it (mirrors
/// tests/fixture_suite.rs; kept separate so the E2E suite stays
/// self-contained at the process boundary).
const FIXTURE_RULES: [(&str, &str); 5] = [
    ("undeclared_ref", "GLN-001"),
    ("duplicate_identity", "GLN-002"),
    ("cyclic_nesting", "GLN-005"),
    ("bad_edge_endpoint", "GLN-006"),
    ("cross_ref_unresolved", "GLN-010"),
];

#[test]
fn test_cli_validate_examples_and_fixtures() {
    // --- valid inputs: exit 0, stdout summary, silent stderr ----------------
    for example in ["examples/earth.glob", "examples/dungeon.glob"] {
        let out = Command::new(globus_bin())
            .arg("validate")
            .arg(repo_path(example))
            .output()
            .expect("binary must spawn");
        assert!(
            out.status.success(),
            "{example} must validate cleanly: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        let stdout = String::from_utf8_lossy(&out.stdout);
        assert!(
            stdout.contains("declarations, 0 diagnostics"),
            "{example}: missing stdout summary, got: {stdout}"
        );
        assert!(
            out.stderr.is_empty(),
            "{example}: unexpected stderr: {}",
            String::from_utf8_lossy(&out.stderr)
        );
    }

    // --- seeded invalid fixtures: nonzero exit, rule-ID'd stderr ------------
    for (stem, rule) in FIXTURE_RULES {
        let path = format!("tests/fixtures/invalid/{stem}.glob");
        let out = Command::new(globus_bin())
            .arg("validate")
            .arg(repo_path(&path))
            .output()
            .expect("binary must spawn");
        assert!(!out.status.success(), "{path} must be rejected (exit ≠ 0)");
        assert_ne!(out.status.code(), Some(0));
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(
            stderr.contains(&format!("[{rule}]")),
            "{path}: stderr must carry [{rule}], got: {stderr}"
        );
        assert!(
            stderr.contains("(line "),
            "{path}: diagnostics must carry spans, got: {stderr}"
        );
        let stdout = String::from_utf8_lossy(&out.stdout);
        assert!(
            !stdout.contains("0 diagnostics"),
            "{path}: success summary must not appear on stdout"
        );
    }

    // --- parse failure class: exit 2 with line:col context ------------------
    let mut garbage = std::env::temp_dir();
    garbage.push("gln-cli-contract-garbage.glob");
    std::fs::write(&garbage, "!!! not a globus declaration !!!\n").expect("temp write");
    let out = Command::new(globus_bin())
        .arg("validate")
        .arg(&garbage)
        .output()
        .expect("binary must spawn");
    let _ = std::fs::remove_file(&garbage);
    assert_eq!(out.status.code(), Some(2), "parse failures exit 2");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("[line 1:"),
        "parse error must carry line:col context, got: {stderr}"
    );

    // --- bad invocations: usage on stderr, exit 2 ---------------------------
    for args in [
        vec![],
        vec!["validate"],
        vec!["validate", "a", "b"],
        vec!["frobnicate", "x"],
    ] {
        let out = Command::new(globus_bin())
            .args(&args)
            .output()
            .expect("binary must spawn");
        assert_eq!(out.status.code(), Some(2), "args {args:?} must exit 2");
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(stderr.contains("USAGE"), "args {args:?} must print usage");
    }
}

#[test]
fn test_cli_reports_every_diagnostic_not_just_the_first() {
    // A file violating two independent rules must surface both on stderr
    // (SPEC.md §4: "prints every diagnostic").
    let mut dual = std::env::temp_dir();
    dual.push("gln-cli-contract-dual.glob");
    std::fs::write(
        &dual,
        "globus dup\nkind room\nedge tunnel from=here to=there\n",
    )
    .expect("temp write");
    let out = Command::new(globus_bin())
        .arg("validate")
        .arg(&dual)
        .output()
        .expect("binary must spawn");
    let _ = std::fs::remove_file(&dual);
    assert_eq!(out.status.code(), Some(1), "validation failures exit 1");
    let stderr = String::from_utf8_lossy(&out.stderr);
    // 'here'/'there' unresolved (GLN-006 ×2) and 'tunnel' undeclared (GLN-007).
    assert!(
        stderr.contains("[GLN-006]"),
        "missing endpoint diagnostics: {stderr}"
    );
    assert!(
        stderr.contains("[GLN-007]"),
        "missing kind diagnostic: {stderr}"
    );
}
