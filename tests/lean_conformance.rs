#![allow(non_snake_case)] // Locked plan-pinned gate names: withBinaryGate, withLeanBinary, withAuditBinary, requireLean.

//! Lean↔Rust conformance harness (Sprint 2 T-207, INT-0004 AC5, INT-0005 AC3).
//!
//! Compares the Rust reference validator (`globus validate`) with the Lean
//! executable (`globus-lean`) on a shared 18-file corpus and checks LF/CRLF
//! content-identity invariance end to end.
//!
//! Gate rule (single function `withBinaryGate`): run iff binary exists; if
//! missing, fail when `requireLean` (`GLOBUS_REQUIRE_LEAN == "1"`), otherwise skip
//! with a printed notice. Never reads generic CI environment variables.

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};
use std::process::Command;

#[derive(Debug, PartialEq, Eq)]
enum GateOutcome {
    Ran,
    Skipped,
}

fn withBinaryGate(
    binary: &Path,
    requireLean: bool,
    f: impl FnOnce(&Path) -> Result<(), String>,
) -> Result<GateOutcome, String> {
    if binary.exists() {
        f(binary).map(|_| GateOutcome::Ran)
    } else if requireLean {
        Err(format!(
            "required Lean binary missing at {} (build it first via `lake build` in lean/)",
            binary.display()
        ))
    } else {
        Ok(GateOutcome::Skipped)
    }
}

fn env_require_lean() -> bool {
    std::env::var("GLOBUS_REQUIRE_LEAN")
        .map(|v| v == "1")
        .unwrap_or(false)
}

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn lean_binary_path() -> PathBuf {
    root()
        .join("lean")
        .join(".lake")
        .join("build")
        .join("bin")
        .join(format!("globus-lean{}", std::env::consts::EXE_SUFFIX))
}

fn audit_binary_path() -> PathBuf {
    root()
        .join("lean")
        .join(".lake")
        .join("build")
        .join("bin")
        .join(format!("globus-lean-audit{}", std::env::consts::EXE_SUFFIX))
}

fn withLeanBinary(f: impl FnOnce(&Path) -> Result<(), String>) -> Result<GateOutcome, String> {
    withBinaryGate(&lean_binary_path(), env_require_lean(), f)
}

fn withAuditBinary(f: impl FnOnce(&Path) -> Result<(), String>) -> Result<GateOutcome, String> {
    withBinaryGate(&audit_binary_path(), env_require_lean(), f)
}

fn assert_gate_ok(r: Result<GateOutcome, String>) {
    match r {
        Ok(GateOutcome::Ran) => {}
        Ok(GateOutcome::Skipped) => {
            eprintln!(
                "SKIP notice: Lean binary absent and GLOBUS_REQUIRE_LEAN != 1; \
                 Lean-binary conformance check skipped locally (run lake build in lean/ to enable)"
            );
        }
        Err(e) => panic!("{e}"),
    }
}

/// Extract unique `GLN-nnn` rule codes (7 chars: `G`,`L`,`N`,`-`,3 digits) from stderr text.
fn extract_rule_ids(stderr: &str) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    for token in stderr.split(|c: char| !(c.is_ascii_alphanumeric() || c == '-')) {
        if token.len() == 7
            && token.starts_with("GLN-")
            && token[4..].chars().all(|c| c.is_ascii_digit())
        {
            out.insert(token.to_string());
        }
    }
    out
}

fn run_rust_validate(path: &Path) -> (i32, BTreeSet<String>, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_globus"))
        .arg("validate")
        .arg(path)
        .output()
        .expect("failed to spawn globus binary");
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    let stdout = String::from_utf8_lossy(&out.stdout).into_owned();
    let code = out.status.code().unwrap_or(-1);
    let rules = extract_rule_ids(&stderr);
    (code, rules, format!("{stdout}{stderr}"))
}

fn run_lean_validate(bin: &Path, path: &Path) -> (i32, BTreeSet<String>, String) {
    let out = Command::new(bin)
        .arg(path)
        .output()
        .expect("failed to spawn globus-lean binary");
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    let stdout = String::from_utf8_lossy(&out.stdout).into_owned();
    let code = out.status.code().unwrap_or(-1);
    let rules = extract_rule_ids(&stderr);
    (code, rules, format!("{stdout}{stderr}"))
}

fn corpus_files(root: &Path) -> Vec<PathBuf> {
    let mut files = Vec::new();
    for dir in ["examples", "tests/fixtures/invalid", "tests/fixtures/lean"] {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(root.join(dir))
            .unwrap_or_else(|e| panic!("read_dir {dir}: {e}"))
            .filter_map(|e| e.ok().map(|x| x.path()))
            .filter(|p| p.extension().map(|ext| ext == "glob").unwrap_or(false))
            .collect();
        entries.sort();
        files.extend(entries);
    }
    assert_eq!(
        files.len(),
        18,
        "expected exactly 18 corpus files (2 examples + 5 existing invalid + 11 new), got {}: {files:?}",
        files.len()
    );
    assert!(files.len() >= 18, "corpus must be non-empty and >= 18");
    files
}

fn compare_corpus(root: &Path, bin: &Path) -> Result<(), String> {
    let files = corpus_files(root);
    let mut mismatches = Vec::new();
    for f in &files {
        let (rc_exit, rrules, rraw) = run_rust_validate(f);
        let (lc_exit, lrules, lraw) = run_lean_validate(bin, f);
        if rc_exit != lc_exit || rrules != lrules {
            mismatches.push(format!(
                "{}: rust(exit={rc_exit}, rules={rrules:?}, raw={rraw:?}) vs lean(exit={lc_exit}, rules={lrules:?}, raw={lraw:?})",
                f.display()
            ));
        }
    }
    if mismatches.is_empty() {
        Ok(())
    } else {
        Err(format!(
            "{} conformance mismatches:\n{}",
            mismatches.len(),
            mismatches.join("\n")
        ))
    }
}

fn temp_file(name: &str) -> PathBuf {
    std::env::temp_dir().join(format!("globus-t207-{}-{name}", std::process::id()))
}

#[test]
fn test_conformance_corpus() {
    let root = root();
    assert_gate_ok(withLeanBinary(|bin| compare_corpus(&root, bin)));
}

#[test]
fn test_conformance_expected_rule_sets() {
    let root = root();
    let valid_rel = [
        "examples/earth.glob",
        "examples/dungeon.glob",
        "tests/fixtures/lean/valid-full.glob",
    ];
    for rel in valid_rel {
        let (code, rules, raw) = run_rust_validate(&root.join(rel));
        assert_eq!(code, 0, "{rel} must be accepted: {raw}");
        assert!(rules.is_empty(), "{rel} must have zero rule IDs: {rules:?}");
    }

    let invalid_expected: [(&str, &str); 15] = [
        ("tests/fixtures/invalid/bad_edge_endpoint.glob", "GLN-006"),
        (
            "tests/fixtures/invalid/cross_ref_unresolved.glob",
            "GLN-010",
        ),
        ("tests/fixtures/invalid/cyclic_nesting.glob", "GLN-005"),
        ("tests/fixtures/invalid/duplicate_identity.glob", "GLN-002"),
        ("tests/fixtures/invalid/undeclared_ref.glob", "GLN-001"),
        ("tests/fixtures/lean/gln001-parent-nonlocus.glob", "GLN-001"),
        (
            "tests/fixtures/lean/gln001-boundary-nonvoid.glob",
            "GLN-001",
        ),
        ("tests/fixtures/lean/gln001-nestrule-kind.glob", "GLN-001"),
        ("tests/fixtures/lean/gln002-no-identity.glob", "GLN-002"),
        ("tests/fixtures/lean/gln003-missing-kind.glob", "GLN-003"),
        ("tests/fixtures/lean/gln004-nesting-pair.glob", "GLN-004"),
        ("tests/fixtures/lean/gln005-self-parent.glob", "GLN-005"),
        (
            "tests/fixtures/lean/gln007-undeclared-edge-kind.glob",
            "GLN-007",
        ),
        (
            "tests/fixtures/lean/gln008-undeclared-aspect.glob",
            "GLN-008",
        ),
        ("tests/fixtures/lean/gln011-duplicate-name.glob", "GLN-011"),
    ];
    assert_eq!(invalid_expected.len(), 15);
    for (rel, want) in invalid_expected {
        let (code, rules, raw) = run_rust_validate(&root.join(rel));
        let mut expected = BTreeSet::new();
        expected.insert(want.to_string());
        assert_eq!(code, 1, "{rel} must exit 1 (validation diagnostics): {raw}");
        assert_eq!(
            rules, expected,
            "{rel} expected singleton {{{want}}} got {rules:?} (raw: {raw})"
        );
    }
}

#[test]
fn test_conformance_requires_lean_binary_when_env_set() {
    let missing = root().join("definitely-missing-lean-binary-xyz");

    let mut called = false;
    let res = withBinaryGate(&missing, true, |_bin| {
        called = true;
        Ok(())
    });
    assert!(
        res.is_err(),
        "missing binary with requireLean=true must Err"
    );
    assert!(!called, "closure must not run on missing binary error");

    let mut called2 = false;
    let res2 = withBinaryGate(&missing, false, |_bin| {
        called2 = true;
        Ok(())
    });
    assert_eq!(res2, Ok(GateOutcome::Skipped));
    assert!(!called2, "closure must not run on skip");

    let dummy = temp_file("gate-dummy.tmp");
    std::fs::write(&dummy, b"placeholder").unwrap();
    let mut called3 = false;
    let res3 = withBinaryGate(&dummy, true, |p| {
        called3 = true;
        assert_eq!(p, dummy.as_path());
        Ok(())
    });
    std::fs::remove_file(&dummy).ok();
    assert_eq!(res3, Ok(GateOutcome::Ran));
    assert!(called3, "closure must run when binary exists");

    // Source-level checks of gate purity (no CI env sniffing; explicit flag rule).
    let src = include_str!("lean_conformance.rs");
    let gate_body = slice_between_fn(src, "fn withBinaryGate");
    assert!(
        !gate_body.contains("GITHUB_ACTIONS") && !gate_body.contains("env::var(\"CI\")"),
        "withBinaryGate must never inspect CI/GITHUB_ACTIONS env vars"
    );
    let env_body = slice_between_fn(src, "fn env_require_lean");
    assert!(
        env_body.contains("\"GLOBUS_REQUIRE_LEAN\"") && env_body.contains("\"1\""),
        "env_require_lean must read GLOBUS_REQUIRE_LEAN == \"1\""
    );
}

fn slice_between_fn<'a>(src: &'a str, header: &str) -> &'a str {
    let s = src.find(header).expect("function header present") + header.len();
    let e = src[s..]
        .find("\nfn ")
        .map(|rel| s + rel)
        .unwrap_or(src.len());
    &src[s..e]
}

#[test]
fn test_conformance_lf_crlf_content_identity_equal() {
    assert_gate_ok(withLeanBinary(|bin| {
        let root = root();
        for (tag, rel) in [
            ("earth", "examples/earth.glob"),
            ("valid-full", "tests/fixtures/lean/valid-full.glob"),
        ] {
            let raw = std::fs::read_to_string(root.join(rel)).expect("read corpus source");
            let lf = raw.replace("\r\n", "\n");
            let crlf = lf.replace('\n', "\r\n");
            let lf_path = temp_file(&format!("{tag}-lf.glob"));
            let crlf_path = temp_file(&format!("{tag}-crlf.glob"));
            std::fs::write(&lf_path, lf.as_bytes()).map_err(|e| format!("write lf: {e}"))?;
            std::fs::write(&crlf_path, crlf.as_bytes()).map_err(|e| format!("write crlf: {e}"))?;

            let run_id = |p: &Path| {
                let out = Command::new(bin)
                    .arg("--identity")
                    .arg(p)
                    .output()
                    .map_err(|e| format!("spawn --identity: {e}"))?;
                Ok::<_, String>(out)
            };
            let out_lf = run_id(&lf_path)?;
            let out_crlf = run_id(&crlf_path)?;
            std::fs::remove_file(&lf_path).ok();
            std::fs::remove_file(&crlf_path).ok();

            if !out_lf.status.success() || !out_crlf.status.success() {
                return Err(format!(
                    "{rel}: LF/CRLF identity runs must exit 0 (got {:?} and {:?})",
                    out_lf.status.code(),
                    out_crlf.status.code()
                ));
            }
            let id_lf = String::from_utf8_lossy(&out_lf.stdout).trim().to_string();
            let id_crlf = String::from_utf8_lossy(&out_crlf.stdout).trim().to_string();
            if !id_lf.starts_with("sha256:") || id_lf != id_crlf {
                return Err(format!(
                    "{rel}: LF identity {id_lf:?} != CRLF identity {id_crlf:?}"
                ));
            }
        }
        Ok(())
    }));
}

#[test]
fn test_lean_cli_exit_and_output_contract() {
    assert_gate_ok(withLeanBinary(|bin| {
        let root = root();

        let earth = Command::new(bin)
            .arg(root.join("examples/earth.glob"))
            .output()
            .map_err(|e| format!("spawn: {e}"))?;
        if earth.status.code() != Some(0) || String::from_utf8_lossy(&earth.stdout).trim() != "ok" {
            return Err(format!("earth.glob must exit 0 with 'ok', got {earth:?}"));
        }

        let bad_kind = Command::new(bin)
            .arg(root.join("tests/fixtures/lean/gln003-missing-kind.glob"))
            .output()
            .map_err(|e| format!("spawn: {e}"))?;
        if bad_kind.status.code() != Some(1)
            || !String::from_utf8_lossy(&bad_kind.stderr).contains("GLN-003")
        {
            return Err(format!(
                "gln003 fixture must exit 1 with GLN-003 on stderr, got code={:?} stderr={}",
                bad_kind.status.code(),
                String::from_utf8_lossy(&bad_kind.stderr)
            ));
        }

        let syntax_path = temp_file("syntax-error.glob");
        std::fs::write(&syntax_path, b"globus BadName\n").map_err(|e| format!("write: {e}"))?;
        let lean_parse = Command::new(bin)
            .arg(&syntax_path)
            .output()
            .map_err(|e| format!("spawn: {e}"))?;
        let (rust_code, _, _) = run_rust_validate(&syntax_path);
        std::fs::remove_file(&syntax_path).ok();
        if lean_parse.status.code() != Some(2) || rust_code != 2 {
            return Err(format!(
                "syntax error must exit 2 on both CLIs: lean={:?} rust={rust_code}",
                lean_parse.status.code()
            ));
        }
        Ok(())
    }));
}

#[test]
fn test_lean_audit_cli_and_self_test() {
    assert_gate_ok(withAuditBinary(|bin| {
        let audit = Command::new(bin)
            .output()
            .map_err(|e| format!("spawn audit: {e}"))?;
        if audit.status.code() != Some(0)
            || !String::from_utf8_lossy(&audit.stdout).contains("all axiom-clean")
        {
            return Err(format!(
                "globus-lean-audit failed: code={:?} stdout={} stderr={}",
                audit.status.code(),
                String::from_utf8_lossy(&audit.stdout),
                String::from_utf8_lossy(&audit.stderr)
            ));
        }
        let self_test = Command::new(bin)
            .arg("--self-test")
            .output()
            .map_err(|e| format!("spawn self-test: {e}"))?;
        if self_test.status.code() != Some(0)
            || !String::from_utf8_lossy(&self_test.stdout).contains("audit self-test passed")
        {
            return Err(format!(
                "globus-lean-audit --self-test failed: code={:?} stdout={} stderr={}",
                self_test.status.code(),
                String::from_utf8_lossy(&self_test.stdout),
                String::from_utf8_lossy(&self_test.stderr)
            ));
        }
        Ok(())
    }));
}
