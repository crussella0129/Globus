//! Traceability map and README rung-4 consistency tests (Sprint 2 T-208, T-209;
//! INT-0004 AC4 and AC5). Pure stdlib reads; never mutates files.

use std::collections::BTreeMap;
use std::path::PathBuf;

#[derive(Debug, Clone)]
struct TraceRow {
    status: String,
    theorems: Vec<String>,
    notes: String,
}

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn read_rel(rel: &str) -> String {
    let p = root().join(rel);
    std::fs::read_to_string(&p).unwrap_or_else(|e| panic!("must read {}: {e}", p.display()))
}

/// Extract text between first `'['` and first `']'` of `cell` and parse bare identifiers.
/// Used identically for traceability `[a, b]` cells and README `Theorems: [a, b] …` prefixes.
fn parse_theorem_brackets(cell: &str) -> Vec<String> {
    let l = cell
        .find('[')
        .unwrap_or_else(|| panic!("missing '[' in cell: {cell:?}"))
        + 1;
    let r_rel = cell[l..]
        .find(']')
        .unwrap_or_else(|| panic!("missing ']' in cell: {cell:?}"));
    let r = l + r_rel;
    cell[l..r]
        .split(',')
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .map(str::to_string)
        .collect()
}

fn split_row_cells(line: &str) -> Vec<&str> {
    line.trim()
        .trim_matches('|')
        .split('|')
        .map(str::trim)
        .collect()
}

fn parse_traceability_rows(doc: &str) -> BTreeMap<String, TraceRow> {
    let mut map = BTreeMap::new();
    for line in doc.lines() {
        let trimmed = line.trim();
        if !trimmed.starts_with('|') {
            continue;
        }
        let cells = split_row_cells(trimmed);
        if cells.len() != 4 {
            continue; // skip header/separator shape or malformed non-data lines
        }
        let key = cells[0];
        let is_data = key.starts_with("CLAIM-") || (key.starts_with("GLN-") && key.len() == 7);
        if !is_data {
            continue;
        }
        assert!(!map.contains_key(key), "duplicate traceability key {key}");
        let theorems = parse_theorem_brackets(cells[2]);
        map.insert(
            key.to_string(),
            TraceRow {
                status: cells[1].to_string(),
                theorems,
                notes: cells[3].to_string(),
            },
        );
    }
    map
}

fn all_lean_sources() -> String {
    let dir = root().join("lean/Globus");
    let mut files: Vec<PathBuf> = std::fs::read_dir(&dir)
        .expect("lean/Globus directory must exist")
        .filter_map(|e| e.ok().map(|x| x.path()))
        .filter(|p| p.extension().map(|ext| ext == "lean").unwrap_or(false))
        .collect();
    files.sort();
    assert!(
        !files.is_empty(),
        "must find Lean module sources in lean/Globus"
    );
    let mut out = String::new();
    for f in files {
        out.push_str(&std::fs::read_to_string(f).unwrap());
        out.push('\n');
    }
    out
}

fn identifier_declared_in_sources(sources: &str, id: &str) -> bool {
    for kw in ["theorem ", "def "] {
        let needle = format!("{kw}{id}");
        let mut start = 0;
        while let Some(pos) = sources[start..].find(&needle) {
            let abs = start + pos + needle.len();
            let next = sources[abs..].chars().next();
            let ok_after = matches!(next, Some(' ') | Some(':') | Some('\n') | Some('\r'));
            if ok_after {
                // Ensure char before needle is whitespace or start (avoid matching `theorem foo_bar` prefix issue covered by after-char check)
                return true;
            }
            start = abs;
        }
    }
    false
}

fn expected_keys() -> Vec<String> {
    let mut keys: Vec<String> = (1..=9).map(|i| format!("CLAIM-{i}")).collect();
    for n in 1..=19 {
        keys.push(format!("GLN-{n:03}"));
    }
    keys
}

#[test]
fn test_traceability_covers_all_claims_and_rule_ids_once() {
    // Note: never reads README.md (keeps T-208 independent of T-209 README edit).
    let doc = read_rel("docs/lean-traceability.md");
    assert!(
        doc.contains("| Key | Status | Theorems | Mapping / notes |"),
        "traceability table header must match 4-column contract"
    );
    let rows = parse_traceability_rows(&doc);
    assert_eq!(
        rows.len(),
        28,
        "expected exactly 28 mapped keys (9 claims + 19 rules), got {}",
        rows.len()
    );
    for key in expected_keys() {
        let row = rows
            .get(&key)
            .unwrap_or_else(|| panic!("missing required key {key}"));
        assert!(
            matches!(
                row.status.as_str(),
                "MODEL+OPEN" | "OPEN (labeled)" | "PROVED"
            ),
            "{key} invalid Status column value {:?}",
            row.status
        );
        assert!(
            row.notes.contains(&format!("Status: {}", row.status)),
            "{key} mapping/notes cell missing `Status: {}` label",
            row.status
        );
        assert!(row.notes.len() > 20, "{key} notes must be non-trivial");
    }

    let summary = read_rel("docs/SUMMARY.md");
    assert!(
        summary.contains("lean-traceability.md"),
        "docs/SUMMARY.md must link lean-traceability.md"
    );
}

#[test]
fn test_traceability_cited_theorems_exist_in_lean_sources() {
    let doc = read_rel("docs/lean-traceability.md");
    let rows = parse_traceability_rows(&doc);
    let sources = all_lean_sources();
    for (key, row) in &rows {
        if row.status == "MODEL+OPEN" || row.status == "PROVED" {
            assert!(
                !row.theorems.is_empty(),
                "{key} with Status {} must cite non-empty Theorems list",
                row.status
            );
        }
        if row.status == "OPEN (labeled)" {
            assert!(
                row.theorems.is_empty(),
                "{key} OPEN (labeled) rows carry [] Theorems cell per format"
            );
            let n = row.notes.to_lowercase();
            assert!(
                row.notes.contains("INT-0003") || n.contains("reserved") || n.contains("aspiration"),
                "{key} OPEN (labeled) notes must name unlocking INT-0003 or reservation or aspiration"
            );
        }
        for thm in &row.theorems {
            assert!(
                identifier_declared_in_sources(&sources, thm),
                "{key} cites `{thm}` which is not declared as `theorem`/`def` in lean/Globus/*.lean"
            );
        }
    }
}

