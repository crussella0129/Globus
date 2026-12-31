# Extension Prior Art — `.glob` and `.loc`

Research artifact for Sprint 1 (INT-0002, decision D10). Answers the owner's question:
"make sure `.glob` is not a common file type so it doesn't cause confusion" — and
records what exists for `.loc`.

## Method

Targeted searches for both extensions (file-extension registries, project
documentation for the incumbents, and ecosystem usage), then a confusion-risk judgment:
*dominant consumer format* vs *niche domain incumbent* vs *free*.

## `.glob` incumbents

| Incumbent | What `.glob` is there | Domain | Confusion risk |
|-----------|----------------------|--------|----------------|
| [Coq](https://datatypes.net/ext/glob) | Machine-generated *globalization data* emitted alongside compiled modules (name/scoping metadata for the proof assistant) | Formal proof toolchain | Low — generated artifacts, never hand-authored; different audience |
| [Urbit](https://docs.urbit.org/build-on-urbit/userspace/dist/glob) | A client bundle (HTML/JS/CSS) distributed as a single `.glob` archive | App distribution | Low — binary-ish archive, different domain |
| "glob" as a term | Wildcard pattern matching (`*.txt`); the Python `glob` module | Programming vocabulary | Soft — someone may guess `.glob` files contain glob patterns; mitigated because Globus files are self-describing from their first line (`globus <name>`) |

No OS-level association (no default application, no standard MIME registration for a
hand-authored text format in this namespace).

## `.loc` incumbents

| Incumbent | What `.loc` is there | Domain | Confusion risk |
|-----------|----------------------|--------|----------------|
| [GPS location files](https://docs.fileformat.com/gis/loc/) | TopoGrafix LOC — XML waypoint data (EasyGPS, DeLorme Topo lineage; superseded by GPX) | Mapping/GPS | Low, and *semantically friendly* — "location" matches what a Locus is |
| Game localization tables | Several engines/toolsets use `.loc` for localized string tables (e.g. Total War `localisation.loc`, Aurora/NWN-lineage tooling, Drova mods) | Game modding | Low — string tables, different content |
| `.locus` variant | A small application-configuration DSL ([PlustOrg/locus](https://github.com/PlustOrg/locus)); a RAG tool's state directory ([SylphxAI/locus](https://github.com/SylphxAI/locus)) | Dev tooling | Low — and no advantage over `.loc` for us |

Also found in genomic contexts ("locus files" in bioinformatics are conventionally
`.gtf`/BED — the *term* is standard, the extension is not).

## Verdict

**Keep `.glob` and `.loc`.** Neither is a dominant consumer format (the class of
`.jpg`/`.pdf`/`.docx`); the incumbents are machine-generated metadata, archives, or
XML waypoints in unrelated toolchains, and both names carry the right semantics for
this project (global object / place). A Globus file is self-describing from its first
line, so accidental-open confusion is bounded and recoverable.

## Alternatives recorded (rejected)

- **`.globus` / `.loci`** — unambiguous, but longer; kept as a fallback if a future
  namespace conflict ever matters. (No incumbent found for `.globus`; `.loci` is
  likewise free but plural-file-extension conventions are unusual.)
- **`.glb`** — rejected: collides *worse* (glTF Binary — a widely used 3D asset
  format).
- **`.gln`** — rejected: collides with the notation's own name (GLN), conflating
  format and notion.

## Spec integration

SPEC v0.2 carries this survey as its prior-art appendix (condensed) with the naming
decision annotated per the house rule (`Design notes` block; decision D10 in
`duality-survey.md`).
