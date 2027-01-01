# INT-0005 — Universal (or near-universal) Unix compatibility

<!-- sprint-loop-intent-v2 -->
- **Intent ID:** INT-0005
- **State:** active
- **Work evidence:** [Sprint 2 build plan (T-201, T-202, T-204, T-207, T-210, T-211)](../sprints/s2/sprint-plans/build-plan.md), [T-212 carry-forward backlog](../work/tasks.md)
- **Completion evidence:** none
- **Code evidence:** [verify-cross-os.sh](../../scripts/verify-cross-os.sh), [cross_platform_paths.rs](../../tests/cross_platform_paths.rs)
- **Test evidence:** [Sprint 2 test report](../sprints/s2/sprint-tests/test-report.md)
- **Documentation evidence:** [Standing Unix gate in Book README](../README.md), [SPEC.md §17.1 path rules](../../SPEC.md)

## Intent

Make **Unix compatibility — universal or close to universal across the Unix family —**
a durable, standing property of Globus, so the project remains buildable,
testable, and semantically identical across operating systems for the long term.

"Universal (or close to universal)" covers Linux (including WSL2 on Windows;
glibc distributions as the primary target), macOS (Darwin), and other POSIX/BSD-family
systems by code portability, alongside native Windows. It is secured by five
commitments:

1. **Portable substrate.** Keep the reference implementation stdlib-only Rust
   (INT-0001) and the formal model pure Lean 4 over the toolchain's bundled
   `Init`/`Std` (no OS-specific FFI in definitions or proofs). No OS-gated
   semantics (`#[cfg(windows)]`-only logic, hard-coded `\` path parsing, or
   CRLF-dependent hashing).
2. **Host-independent semantics and identity.** A world's validation outcome
   (accept/reject and rule IDs) and its canonical form / content identity must not
   depend on the host OS: `/` separators in `host path=` (SPEC §17.1), line
   endings normalized to `\n` (SPEC §18.1), deterministic UTF-8 encoding (BOM
   policy stated in SPEC), and **case-sensitivity discipline** — no hosted paths
   or fixture file names that differ only in case, and no reliance on
   case-insensitive lookup, so case-sensitive ext4/Btrfs/APFS-case-sensitive and
   case-insensitive NTFS/APFS-default behave identically. Avoid Windows-reserved
   file names (`CON`, `NUL`, `PRN`, etc.) in repository fixtures.
3. **Dual-OS local verification on Windows hosts.** When work is done on a
   Windows machine with WSL available, sprint build and test verification runs in
   **both native Windows and WSL**. WSL builds run in a **WSL-native ext4
   directory** (not `/mnt/c` DrvFS), so case-sensitivity and Unix path semantics
   are genuinely exercised and `.lake/` / `target/` artifacts never cross-contaminate
   between OSes.
4. **Multi-OS CI.** Host CI exercises both the Rust validator and the Lean proof
   build on Linux (`ubuntu-latest`) and macOS (`macos-latest`), keeping the
   substrate CI guards (`tests/ci_workflow.rs`) and the manual SHA-256-compatible
   checkout intact. Windows CI (`windows-latest`, `shell: bash` for checkout) is
   included where it stays reliable under the SHA-256 object database.
5. **Standing sprint gate.** Every future sprint's test plan includes a Unix
   compatibility check (Linux/macOS CI plus WSL local verification where WSL is
   available), so compatibility is maintained continuously rather than
   rediscovered per feature.

Non-goals: bare-metal / freestanding targets, WASM sandboxes, or guaranteed
native BSD CI runners on hosts that do not offer them. Human-readable diagnostic
text that quotes host paths may differ in path prefix; accept/reject decisions,
rule IDs, canonical bytes, and content identities may not.

## Acceptance criteria

1. Host CI runs the Rust suite and the Lean build on `ubuntu-latest` and
   `macos-latest` (and on `windows-latest` if enabled) with all jobs green, and
   `tests/ci_workflow.rs` passes unchanged in its guard semantics.
2. A checked-in, repeatable cross-OS verification script (invoked from Windows
   and driving WSL) syncs the working tree to a WSL-native ext4 directory and
   runs the Rust tests and the Lean build/tests there to green, alongside
   native Windows runs. Sprint test reports record both Windows and WSL runs.
3. SPEC states the cross-platform conventions of commitment 2 (`/` separators
   in `host path=`, line-ending and UTF-8/BOM handling, case-collision rule for
   hosted paths, and Windows-reserved fixture-name avoidance), and tests or
   proof obligations cover line-ending invariance of canonical identity.
4. Repository fixtures and `examples/` paths obey case-collision and
   reserved-name rules on a case-sensitive filesystem (verified in WSL ext4).
5. The standing Unix gate (commitment 5) is recorded where future test plans
   are drafted, and INT-0005 remains active as long as new platforms or
   platform-specific features are added (it is not closed merely because one
   sprint's matrix passes).

## Rationale

The owner directed (Sprint 2 research): make WSL verification alongside Windows a
priority on this computer because full Unix compatibility is wanted, and
"universal (or close to universal) Unix compatibility is an intent and will make
this a far more longeval project." A world-description format and its reference
validator/proofs are long-lived artifacts; formats that silently bake in one OS's
path separator, case-folding, or newline conventions fragment their ecosystems.
Because GLN v0.2 introduces multi-file hosting (`host path=`) and content
addressing (SHA-256 of canonical bytes), OS differences can otherwise silently
break content identity itself. Establishing cross-OS rules now — before the v0.2
implementation (INT-0003) writes its file-hosting code — prevents baking Windows
assumptions into the format's loader and canonicalizer.

## Alternatives

- **Linux-only CI as "Unix covered"** — rejected: macOS (Darwin, BSD userland,
  case-insensitive APFS by default) and WSL catch real differences (BSD tools,
  case-folding, locale defaults) that Ubuntu does not.
- **Building on `/mnt/c` from WSL** — rejected for verification: DrvFS defaults to
  case-insensitive lookup and hides case-sensitivity bugs, is slower for
  many-small-file builds, and shares `.lake`/`target` output directories with
  Windows, causing cross-OS artifact clobbering.
- **Treating Unix compatibility as an informal habit** — rejected: owner directed
  it be recorded as an intent; informal habits decay as features accrete.
- **Adding OS-specific compatibility shims with divergent semantics** — rejected:
  portability belongs in portable definitions and canonical normalization, not in
  per-OS semantic branches.

## Consequences

- CI runs more jobs (matrix across OSes for Rust and Lean); wall-clock CI time
  grows modestly, parallelized across runners. Manual git checkout is required in
  every job (SHA-256 object DB; `actions/checkout` cannot negotiate it). Lean
  toolchains in CI install from official archives verified against pinned SHA-256
  digests (see INT-0004 Consequences for why default elan 4.5.0 `.tar.zst` unpacking
  and `lean-action` are bypassed).
- WSL invocation hygiene on Windows hosts (Sprint 2 research findings):
  - Shell scripts (`.sh`) and `lean-toolchain` must be pinned to LF in `.gitattributes`
    (`text eol=lf`) so a Windows checkout never injects `\r` into bash or toolchain names.
  - Cross-OS scripts are invoked **by script file path** (`wsl.exe -e bash <script.sh>`),
    never via inline `wsl.exe -e bash -lc "...$var..."` strings (PowerShell mangles
    nested quotes and `$` expansion).
  - WSL `/tmp` is tmpfs and can be wiped when the WSL VM stops between invocations; scripts
    and installers must not rely on `/tmp` persisting across separate `wsl.exe` calls.
  - macOS `darwin` CI jobs and local macOS behavior differ in filesystem case-sensitivity
    (APFS default is case-insensitive); case-collision checks in INT-0005 AC3/AC4 guard
    cross-OS path identity regardless of filesystem case-folding.
- Local verification on this machine runs twice (native Windows + WSL ext4 copy);
  scripts must keep the WSL copy synchronized with the exact working tree being
  tested (including uncommitted Build/Test edits during a sprint).
- Future file-hosting and path features (INT-0003) inherit explicit path,
  case-sensitivity, and EOL constraints; tests that pass only on Windows fail the
  sprint's Unix gate.
- Case-collision and reserved-name checks may constrain fixture naming choices
  slightly; accepted for cross-OS determinism.
- The standing Unix test-plan policy (commitment 5 / AC5) lives in `docs/README.md`
  (the Book README read before drafting future plans), and README / sprint test
  reports state the exact platforms exercised (Windows native, WSL2 Ubuntu ext4
  local verification, CI `ubuntu-latest` and `macos-latest`) and explicitly do
  not imply CI coverage on BSD or other untested Unix platforms.

## Transition history

- 2026-12-31: created as `proposed` (Sprint 2 research; owner direction to make
  WSL verification alongside Windows a priority and to record universal / near-universal
  Unix compatibility as a durable intent for project longevity).
- 2026-12-31: `proposed` → `planned`; Sprint 2 Plan phase adopts stage-1 cross-OS
  substrate and WSL/Windows dual verification tasks (T-201, T-202, T-204, T-207, T-210,
  T-211); Work evidence attached. Remains expected to stay `active` after Sprint 2 per AC5.
  (During plan-critique remediation, Consequences also recorded `docs/README.md` as the
  standing policy home and exact-tested-platform reporting; state unchanged `planned`.)
- 2026-12-31: `planned` → `active`; Sprint 2 Build phase began executing stage-1
  cross-OS tasks; Work evidence retained. Intent remains expected to stay `active` after close per AC5.
