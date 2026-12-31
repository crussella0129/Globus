//! Line-oriented GLN parser implementing SPEC.md §2–§3 syntax.
//!
//! Pure standard library: no external crates (INT-0001 serialization
//! decision). The parser performs syntax only — every semantic rule
//! (GLN-nnn) belongs to the validator layer (T-003+). Declaration source
//! order and per-declaration spans are preserved (SPEC.md §3.7).

use std::fmt;

use super::ast::{Decl, DynamicsAction, GlobusFile, Span};

/// A syntax failure with precise location and expectation context
/// (SPEC.md §4: line, column, expected-token context).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ParseError {
    /// 1-based line number within the source.
    pub line: usize,
    /// 0-based byte column within the line where the problem was detected.
    pub col: usize,
    /// Human-readable expectation context, e.g. `"a lowercase name"`.
    pub expected: String,
}

impl fmt::Display for ParseError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "[line {}:{}]: {}", self.line, self.col, self.expected)
    }
}

impl std::error::Error for ParseError {}

/// Parse a complete GLN v0.1 source document.
pub fn parse(source: &str) -> Result<GlobusFile, ParseError> {
    let mut decls = Vec::new();
    for (idx, raw_line) in source.lines().enumerate() {
        let line_no = idx + 1;
        // SPEC.md §2: '#' starts a comment running to end of line.
        let line = match raw_line.find('#') {
            Some(pos) => &raw_line[..pos],
            None => raw_line,
        };
        let col_start = line.len() - line.trim_start().len();
        let trimmed = line.trim_end();
        if trimmed.trim_start().is_empty() {
            continue;
        }
        let mut sc = Scanner::new(line, col_start, line_no);
        let decl = sc.parse_decl()?;
        decls.push(decl);
    }
    Ok(GlobusFile { decls })
}

/// Character-level scanner over one logical line, tracking absolute columns.
struct Scanner<'a> {
    s: &'a str,
    i: usize,
    base_col: usize,
    line_no: usize,
}

impl<'a> Scanner<'a> {
    fn new(s: &'a str, base_col: usize, line_no: usize) -> Self {
        Self {
            s,
            i: 0,
            base_col,
            line_no,
        }
    }

    fn err(&self, at: usize, expected: &str) -> ParseError {
        ParseError {
            line: self.line_no,
            col: self.base_col + at,
            expected: expected.to_string(),
        }
    }

    fn skip_ws(&mut self) {
        while self.i < self.s.len() && self.s.as_bytes()[self.i].is_ascii_whitespace() {
            self.i += 1;
        }
    }

    fn peek_byte(&self) -> Option<u8> {
        self.s.as_bytes().get(self.i).copied()
    }

    /// Scan a `NAME` per SPEC.md §2: `[a-z][a-z0-9-]*`.
    fn name(&mut self, context: &str) -> Result<String, ParseError> {
        self.skip_ws();
        let start = self.i;
        match self.peek_byte() {
            Some(b) if b.is_ascii_lowercase() => {}
            _ => return Err(self.err(start, &format!("{context}: expected a lowercase name"))),
        }
        self.i += 1;
        while let Some(b) = self.peek_byte() {
            if b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-' {
                self.i += 1;
            } else {
                break;
            }
        }
        if self.i == start {
            return Err(self.err(start, &format!("{context}: expected a lowercase name")));
        }
        Ok(self.s[start..self.i].to_string())
    }

    /// Consume an exact bare keyword (must be followed by whitespace or EOL).
    fn keyword(&mut self, kw: &str, context: &str) -> Result<(), ParseError> {
        self.skip_ws();
        if !self.s[self.i..].starts_with(kw) {
            return Err(self.err(self.i, &format!("{context}: expected '{kw}'")));
        }
        let after = self.i + kw.len();
        match self.s.as_bytes().get(after) {
            None => {}
            Some(&b) if b.is_ascii_whitespace() => {}
            Some(_) => {
                return Err(self.err(
                    self.i,
                    &format!("{context}: expected '{kw}' (found longer word)"),
                ));
            }
        }
        self.i = after;
        Ok(())
    }

    /// Consume a `key=` field prefix; the '=' must follow the key directly
    /// (GLN fields are `key=value`, SPEC.md §2–§3). A longer word sharing the
    /// key prefix (e.g. `kindx=`) is rejected at the offending byte.
    fn field_prefix(&mut self, key: &str, context: &str) -> Result<(), ParseError> {
        self.skip_ws();
        if !self.s[self.i..].starts_with(key) {
            return Err(self.err(self.i, &format!("{context}: expected '{key}='")));
        }
        let after = self.i + key.len();
        if self.s.as_bytes().get(after) != Some(&b'=') {
            return Err(self.err(after, &format!("{context}: expected '{key}='")));
        }
        self.i = after + 1;
        Ok(())
    }

    /// Scan the next whitespace-delimited word of lowercase letters
    /// (used to dispatch locus/nest fields and detect unknown ones).
    fn word(&mut self) -> Option<&'a str> {
        self.skip_ws();
        let start = self.i;
        while let Some(b) = self.peek_byte() {
            if b.is_ascii_lowercase() {
                self.i += 1;
            } else {
                break;
            }
        }
        if self.i == start {
            None
        } else {
            Some(&self.s[start..self.i])
        }
    }

    /// Scan a field value: either a balanced-parenthesised descriptor
    /// (possibly preceded by a head name, e.g. `sphere(r=1)`) or a bare atom.
    fn value(&mut self, context: &str) -> Result<String, ParseError> {
        self.skip_ws();
        let start = self.i;
        // Head atoms: letters/digits/-/_/.
        while let Some(b) = self.peek_byte() {
            if b.is_ascii_alphanumeric() || b == b'-' || b == b'_' || b == b'.' {
                self.i += 1;
            } else {
                break;
            }
        }
        if self.i == start {
            return Err(self.err(start, &format!("{context}: expected a value")));
        }
        // Optional balanced-paren descriptor attached to the head.
        if self.peek_byte() == Some(b'(') {
            self.consume_balanced_parens(context)?;
        }
        Ok(self.s[start..self.i].to_string())
    }

    /// Consume a balanced `( ... )` group starting at the current '('.
    fn consume_balanced_parens(&mut self, context: &str) -> Result<(), ParseError> {
        let mut depth = 0usize;
        while self.i < self.s.len() {
            match self.s.as_bytes()[self.i] {
                b'(' => {
                    depth += 1;
                    self.i += 1;
                }
                b')' => {
                    depth -= 1;
                    self.i += 1;
                    if depth == 0 {
                        return Ok(());
                    }
                }
                _ => self.i += 1,
            }
        }
        Err(self.err(self.s.len(), &format!("{context}: unclosed parenthesis")))
    }

    /// Parse a trailing `dynamics` action list (SPEC.md §7): a sequence of
    /// `action(arg=key=value, ...)` tokens; arguments are stored verbatim.
    fn dynamics(&mut self) -> Result<Vec<DynamicsAction>, ParseError> {
        let mut actions = Vec::new();
        loop {
            self.skip_ws();
            if self.i >= self.s.len() {
                break;
            }
            let action_start = self.i;
            let action = self.name("dynamics action")?;
            if !matches!(action.as_str(), "appears" | "disappears" | "change") {
                return Err(self.err(
                    action_start,
                    "dynamics: expected an action (appears, disappears, change)",
                ));
            }
            self.skip_ws();
            if self.peek_byte() != Some(b'(') {
                return Err(self.err(self.i, "dynamics: expected '(' after action"));
            }
            self.i += 1;
            let mut args = Vec::new();
            self.skip_ws();
            if self.peek_byte() == Some(b')') {
                self.i += 1;
            } else {
                loop {
                    self.skip_ws();
                    let key = self.name("dynamics argument key")?;
                    self.skip_ws();
                    if self.peek_byte() != Some(b'=') {
                        return Err(self.err(self.i, "dynamics argument: expected '='"));
                    }
                    self.i += 1;
                    let value = self.atom_value("dynamics argument value")?;
                    args.push(format!("{key}={value}"));
                    self.skip_ws();
                    match self.peek_byte() {
                        Some(b',') => {
                            self.i += 1;
                        }
                        Some(b')') => {
                            self.i += 1;
                            break;
                        }
                        _ => {
                            return Err(self.err(self.i, "dynamics arguments: expected ',' or ')'"));
                        }
                    }
                }
            }
            actions.push(DynamicsAction {
                action,
                args,
                span: Span {
                    line: self.line_no,
                    col_start: self.base_col + action_start,
                    col_end: self.i,
                },
            });
        }
        Ok(actions)
    }

    /// Atom value inside dynamics arguments: NUMBER | NAME (incl. the
    /// reserved parameter `proper-time`). Parenthesised descriptors are not
    /// allowed here.
    fn atom_value(&mut self, context: &str) -> Result<String, ParseError> {
        self.skip_ws();
        let start = self.i;
        while let Some(b) = self.peek_byte() {
            if b.is_ascii_alphanumeric() || b == b'-' || b == b'_' || b == b'.' {
                self.i += 1;
            } else {
                break;
            }
        }
        if self.i == start {
            return Err(self.err(start, &format!("{context}: expected a value")));
        }
        Ok(self.s[start..self.i].to_string())
    }

    /// Dispatch one whole declaration line by its leading keyword.
    fn parse_decl(&mut self) -> Result<Decl, ParseError> {
        self.skip_ws();
        let kw_start = self.i;
        let kw = {
            let s = self.i;
            while self.i < self.s.len() && self.s.as_bytes()[self.i].is_ascii_lowercase() {
                self.i += 1;
            }
            if self.i == s {
                return Err(self.err(
                    kw_start,
                    "expected a declaration keyword (globus, kind, aspect, void, locus, \
                     nest, edgekind, edge, crossref)",
                ));
            }
            self.s[s..self.i].to_string()
        };
        let span_start = kw_start;

        let decl = match kw.as_str() {
            "globus" | "kind" | "aspect" | "void" | "edgekind" => {
                let name = self.name(&format!("'{kw}' declaration"))?;
                self.finish_line(&format!("'{kw}' declaration"))?;
                match kw.as_str() {
                    "globus" => Decl::Identity {
                        name,
                        span: self.span(span_start),
                    },
                    "kind" => Decl::Kind {
                        name,
                        span: self.span(span_start),
                    },
                    "aspect" => Decl::Aspect {
                        name,
                        span: self.span(span_start),
                    },
                    "void" => Decl::Void {
                        name,
                        span: self.span(span_start),
                    },
                    _ => Decl::EdgeKind {
                        name,
                        span: self.span(span_start),
                    },
                }
            }
            "locus" => {
                let name = self.name("'locus' declaration")?;
                let mut kind = None;
                let mut aspect = None;
                let mut parent = None;
                let mut boundary = None;
                let mut integral = None;
                let mut dynamics = Vec::new();
                let mut seen: Vec<&str> = Vec::new();
                loop {
                    self.skip_ws();
                    if self.i >= self.s.len() {
                        break;
                    }
                    let at = self.i;
                    let w = self.word().map(str::to_string);
                    match w.as_deref() {
                        Some("kind") | Some("aspect") | Some("parent") | Some("boundary")
                        | Some("integral") => {
                            let key = w.clone().unwrap();
                            self.i = at;
                            if seen.contains(&key_leak(&key)) {
                                return Err(
                                    self.err(at, &format!("locus field '{key}' declared twice"))
                                );
                            }
                            seen.push(key_leak(&key));
                            let value = self.raw_field(&key, "'locus' declaration")?;
                            match key.as_str() {
                                "kind" => kind = Some(value),
                                "aspect" => aspect = Some(value),
                                "parent" => parent = Some(value),
                                "boundary" => boundary = Some(value),
                                _ => integral = Some(value),
                            }
                        }
                        Some("dynamics") => {
                            if seen.contains(&"dynamics") {
                                return Err(self.err(at, "locus field 'dynamics' declared twice"));
                            }
                            seen.push("dynamics");
                            dynamics = self.dynamics()?;
                        }
                        _ => {
                            return Err(self.err(
                                at,
                                "locus: unknown field (expected kind=, aspect=, parent=, \
                                 boundary=, integral=, or dynamics)",
                            ));
                        }
                    }
                }
                Decl::Locus {
                    name,
                    kind,
                    aspect,
                    parent,
                    boundary,
                    integral,
                    dynamics,
                    span: self.span(span_start),
                }
            }
            "nest" => {
                self.keyword("rule", "'nest' declaration")?;
                let name = self.name("'nest rule' name")?;
                let mut parent_kind = None;
                let mut child_kind = None;
                loop {
                    self.skip_ws();
                    if self.i >= self.s.len() {
                        break;
                    }
                    let at = self.i;
                    let w = self.word().map(str::to_string);
                    match w.as_deref() {
                        Some("parent") | Some("child") => {
                            let key = w.clone().unwrap();
                            self.i = at;
                            let value = self.raw_field(&key, "'nest rule' declaration")?;
                            if key == "parent" {
                                parent_kind = Some(value);
                            } else {
                                child_kind = Some(value);
                            }
                        }
                        _ => {
                            return Err(self
                                .err(at, "'nest rule': expected parent=<kind> and child=<kind>"));
                        }
                    }
                }
                let (Some(pk), Some(ck)) = (parent_kind, child_kind) else {
                    return Err(self.err(
                        self.s.len(),
                        "'nest rule': missing required field (need parent= and child=)",
                    ));
                };
                Decl::NestRule {
                    name,
                    parent_kind: pk,
                    child_kind: ck,
                    span: self.span(span_start),
                }
            }
            "edge" => {
                let kind = self.name("'edge' topology kind")?;
                let mut from = None;
                let mut to = None;
                loop {
                    self.skip_ws();
                    if self.i >= self.s.len() {
                        break;
                    }
                    let at = self.i;
                    let w = self.word().map(str::to_string);
                    match w.as_deref() {
                        Some("from") | Some("to") => {
                            let key = w.clone().unwrap();
                            self.i = at;
                            let value = self.raw_field(&key, "'edge' declaration")?;
                            if key == "from" {
                                from = Some(value);
                            } else {
                                to = Some(value);
                            }
                        }
                        _ => {
                            return Err(
                                self.err(at, "'edge': expected from=<locus> and to=<locus>")
                            );
                        }
                    }
                }
                let (Some(f), Some(t)) = (from, to) else {
                    return Err(self.err(
                        self.s.len(),
                        "'edge': missing required field (need from= and to=)",
                    ));
                };
                Decl::Edge {
                    kind,
                    from: f,
                    to: t,
                    span: self.span(span_start),
                }
            }
            "crossref" => {
                let target = self.name("'crossref' target globus name")?;
                let via = self.raw_field("via", "'crossref' declaration")?;
                self.finish_line("'crossref' declaration")?;
                Decl::CrossRef {
                    target,
                    via,
                    span: self.span(span_start),
                }
            }
            other => {
                return Err(self.err(
                    kw_start,
                    &format!(
                        "unknown declaration keyword '{other}' (expected globus, kind, \
                         aspect, void, locus, nest, edgekind, edge, crossref)"
                    ),
                ));
            }
        };
        Ok(decl)
    }

    /// Read `key=<value>` verbatim (used by locus/nest/edge/crossref fields).
    fn raw_field(&mut self, key: &str, context: &str) -> Result<String, ParseError> {
        self.field_prefix(key, context)?;
        self.value(&format!("{context} field '{key}'"))
    }

    /// Ensure nothing but whitespace remains on the line.
    fn finish_line(&mut self, context: &str) -> Result<(), ParseError> {
        self.skip_ws();
        if self.i < self.s.len() {
            return Err(self.err(self.i, &format!("{context}: unexpected trailing tokens")));
        }
        Ok(())
    }

    fn span(&self, col_start: usize) -> Span {
        Span {
            line: self.line_no,
            col_start: self.base_col + col_start,
            col_end: self.s.trim_end().len(),
        }
    }
}

// Field-key dedup helper: locus/nest/edge field keys are static literals from
// this fixed set; interning to 'static avoids lifetime entanglement between
// the scanned line and per-declaration `seen` lists.
const FIELD_KEYS: [&str; 6] = [
    "kind", "aspect", "parent", "boundary", "integral", "dynamics",
];

fn key_leak(key: &str) -> &'static str {
    FIELD_KEYS
        .iter()
        .copied()
        .find(|k| *k == key)
        .unwrap_or("kind")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_parse_identity_block_minimal() {
        let f = parse("globus demo\n").expect("minimal identity file must parse");
        assert_eq!(f.decls.len(), 1);
        assert_eq!(f.identity_count(), 1);
        match &f.decls[0] {
            Decl::Identity { name, span } => {
                assert_eq!(name, "demo");
                assert_eq!(span.line, 1);
                assert_eq!(span.col_start, 0);
                assert_eq!(span.col_end, "globus demo".len());
            }
            other => panic!("expected Identity, got {other:?}"),
        }
    }

    #[test]
    fn test_parse_preserves_declaration_order() {
        let src = "\
# lead comment
kind room

edgekind door
locus hall kind=room
globus ordered-demo
";
        let f = parse(src).expect("ordered file must parse");
        let kinds: Vec<&str> = f
            .decls
            .iter()
            .map(|d| match d {
                Decl::Kind { .. } => "kind",
                Decl::EdgeKind { .. } => "edgekind",
                Decl::Locus { .. } => "locus",
                Decl::Identity { .. } => "identity",
                _ => "?",
            })
            .collect();
        assert_eq!(kinds, vec!["kind", "edgekind", "locus", "identity"]);
        // Comment-only and blank lines contribute no declarations.
        assert_eq!(f.decls[0].declared_name(), "room");
    }

    #[test]
    fn test_parse_malformed_returns_spanned_error() {
        // Uppercase name: invalid NAME per SPEC.md §2.
        let e = parse("locus Hall kind=room").expect_err("uppercase name must fail");
        assert_eq!(e.line, 1);
        assert_eq!(e.col, 6);
        assert!(e.expected.contains("name"), "got: {}", e.expected);

        // Unknown leading keyword.
        let e = parse("frobnicate x").expect_err("unknown keyword must fail");
        assert_eq!(e.line, 1);
        assert_eq!(e.col, 0);
        assert!(e.expected.contains("keyword"), "got: {}", e.expected);

        // Unclosed parenthesis in an integral descriptor.
        let e =
            parse("locus hall kind=room integral=box(w=4").expect_err("unclosed paren must fail");
        assert_eq!(e.line, 1);
        assert!(e.expected.contains("parenthesis"), "got: {}", e.expected);

        // Missing required edge endpoint field.
        let e = parse("edge door from=hall").expect_err("missing to= must fail");
        assert!(e.expected.contains("to="), "got: {}", e.expected);

        // Non-dynamics action word.
        let e =
            parse("locus hall kind=room dynamics explode(now)").expect_err("bad action must fail");
        assert!(e.expected.contains("dynamics"), "got: {}", e.expected);

        // Display carries line:col context.
        assert!(format!("{e}").starts_with("[line 1:"));
    }

    #[test]
    fn test_parse_locus_full_fields_and_dynamics() {
        let src = "locus crypt kind=room aspect=play boundary=threshold \
                   integral=sphere(r=6371, units=km) \
                   dynamics appears(at=proper-time) change(sealed=true) disappears(at=t7)";
        let f = parse(src).expect("full-field locus must parse");
        match &f.decls[0] {
            Decl::Locus {
                name,
                kind,
                aspect,
                parent,
                boundary,
                integral,
                dynamics,
                ..
            } => {
                assert_eq!(name, "crypt");
                assert_eq!(kind.as_deref(), Some("room"));
                assert_eq!(aspect.as_deref(), Some("play"));
                assert_eq!(parent.as_deref(), None);
                assert_eq!(boundary.as_deref(), Some("threshold"));
                assert_eq!(integral.as_deref(), Some("sphere(r=6371, units=km)"));
                assert_eq!(dynamics.len(), 3);
                assert_eq!(dynamics[0].action, "appears");
                assert_eq!(dynamics[0].args, vec!["at=proper-time".to_string()]);
                assert_eq!(dynamics[1].action, "change");
                assert_eq!(dynamics[1].args, vec!["sealed=true".to_string()]);
                assert_eq!(dynamics[2].action, "disappears");
            }
            other => panic!("expected Locus, got {other:?}"),
        }
    }

    #[test]
    fn test_parse_trailing_comments_and_crlf() {
        let src = "globus crlf-demo\r\nkind room # trailing comment\r\n\r\n";
        let f = parse(src).expect("CRLF + comment file must parse");
        assert_eq!(f.decls.len(), 2);
        assert_eq!(f.decls[0].declared_name(), "crlf-demo");
        assert_eq!(f.decls[1].declared_name(), "room");
    }

    #[test]
    fn test_duplicate_locus_field_rejected() {
        let e = parse("locus hall kind=room kind=crypt").expect_err("duplicate field must fail");
        assert!(e.expected.contains("twice"), "got: {}", e.expected);
    }
}
