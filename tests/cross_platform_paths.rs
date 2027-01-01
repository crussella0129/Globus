//! Cross-platform fixture path and LF script hygiene checks (Sprint 2 T-210;
//! INT-0005 AC4 and AC5). Pure stdlib file walks.

use std::collections::HashSet;
use std::path::{Path, PathBuf};

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn collect_rel_files(base: &Path, cur: &Path, out: &mut Vec<String>) {
    for entry in
        std::fs::read_dir(cur).unwrap_or_else(|e| panic!("read_dir {}: {e}", cur.display()))
    {
        let p = entry.expect("dir entry").path();
        if p.is_dir() {
            collect_rel_files(base, &p, out);
        } else {
            let rel = p
                .strip_prefix(base)
                .expect("under base")
                .to_string_lossy()
                .replace('\\', "/");
            out.push(rel);
        }
    }
}

fn reserved_device_stems() -> HashSet<String> {
    let mut s: HashSet<String> = ["con", "prn", "aux", "nul"]
        .into_iter()
        .map(str::to_string)
        .collect();
    for i in 1..=9 {
        s.insert(format!("com{i}"));
        s.insert(format!("lpt{i}"));
    }
    s
}

#[test]
fn test_fixture_paths_no_case_collision_or_reserved_names() {
    let base = root();
    let reserved = reserved_device_stems();
    let mut rels = Vec::new();
    for sub in ["examples", "tests/fixtures"] {
        collect_rel_files(&base, &base.join(sub), &mut rels);
    }
    assert!(!rels.is_empty(), "must find fixture/example files");
    let mut lowered = HashSet::new();
    for rel in &rels {
        let lower = rel.to_ascii_lowercase();
        assert!(
            lowered.insert(lower.clone()),
            "case-collision path pair detected: {rel} (lowercase {lower})"
        );
        for seg in rel.split('/') {
            let stem = seg.split('.').next().unwrap_or("").to_ascii_lowercase();
            assert!(
                !reserved.contains(&stem),
                "Windows-reserved device stem '{stem}' in path {rel}"
            );
        }
    }
}

#[test]
fn test_verify_script_lf_only() {
    let bytes = std::fs::read(root().join("scripts/verify-cross-os.sh"))
        .expect("scripts/verify-cross-os.sh must exist");
    assert!(
        bytes.starts_with(b"#!/usr/bin/env bash"),
        "script must start with #!/usr/bin/env bash shebang"
    );
    assert!(
        !bytes.contains(&b'\r'),
        "script must be LF-only (zero 0x0D carriage return bytes)"
    );
}

#[test]
fn test_unix_gate_policy_recorded_in_book_readme() {
    let text = std::fs::read_to_string(root().join("docs/README.md"))
        .expect("docs/README.md must be readable");
    assert!(
        text.contains("## Standing Unix compatibility gate"),
        "gate heading present"
    );
    for needle in [
        "ubuntu-latest",
        "macos-latest",
        "WSL",
        "Windows",
        "INT-0005",
    ] {
        assert!(
            text.contains(needle),
            "standing gate policy missing {needle}"
        );
    }
}
