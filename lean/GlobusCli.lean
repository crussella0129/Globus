import Globus

/-!
# `globus-lean` CLI (v0.1 `.glob` validator and content-identity printer)

Usage:
  globus-lean <file.glob>              -> exit 0 stdout `ok` if valid; exit 1 with sorted
                                          rule codes on stderr if invalid; exit 2 on parse/read error.
  globus-lean --identity <file.glob>   -> exit 0 stdout `sha256:...` on valid files;
                                          exit 1 on invalid; exit 2 on parse/read error.
-/

namespace GlobusCli

open Globus

def dedupStringsGo : Nat → List String → List String
  | 0, _ => []
  | _ + 1, [] => []
  | fuel + 1, s :: ss => s :: dedupStringsGo fuel (ss.filter (fun t => t != s))

def dedupStrings (ss : List String) : List String :=
  dedupStringsGo (ss.length + 1) ss

def ruleCodeList (diags : List RuleId) : List String :=
  let codes := diags.map (fun r => r.code)
  let uniq := dedupStrings codes
  sortBy strBaLe uniq

end GlobusCli

def main (args : List String) : IO Unit := do
  let parsedArgs : Option (Bool × String) :=
    match args with
    | ["--identity", path] => some (true, path)
    | [path] => some (false, path)
    | _ => none
  match parsedArgs with
  | none =>
    IO.eprintln "usage: globus-lean [--identity] <file.glob>"
    IO.Process.exit 2
  | some (idMode, path) =>
    let bytes? ← try
      pure (some (← IO.FS.readBinFile path))
    catch _ =>
      pure none
    match bytes? with
    | none =>
      IO.eprintln s!"error: cannot read '{path}'"
      IO.Process.exit 2
    | some bytes =>
      match Globus.parseSource bytes with
      | .error msg =>
        IO.eprintln s!"ParseError: {msg}"
        IO.Process.exit 2
      | .ok decls =>
        let diags := Globus.validateV01 decls
        let codes := GlobusCli.ruleCodeList diags
        if codes.isEmpty then
          if idMode then IO.println (Globus.contentIdentity decls)
          else IO.println "ok"
          IO.Process.exit 0
        else
          for c in codes do
            IO.eprintln c
          IO.Process.exit 1
