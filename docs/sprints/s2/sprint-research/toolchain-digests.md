# Pinned Lean Toolchain Digests and WSL Install Record (Sprint 2 Research)

- Lean version: `4.37.1` (commit `6be762c4573d467cf3159beda61a8e74cc269a36`, Release).
- Toolchain identifier (`lean/lean-toolchain`): `leanprover/lean4:v4.37.1` (kept LF via `.gitattributes`).
- Release page: https://github.com/leanprover/lean4/releases/tag/v4.37.1
  (asset `digest` fields returned by `https://api.github.com/repos/leanprover/lean4/releases/tags/v4.37.1`).

## Official SHA-256 digests (GitHub release asset `digest` field)

| Archive | SHA-256 | Verification performed in research |
|---|---|---|
| `lean-4.37.1-linux.tar.zst` | `dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1` | Downloaded tarball `sha256sum` in WSL matched this value byte-for-byte. |
| `lean-4.37.1-darwin.tar.zst` | `ec5de78c1ee5749b68de230e7181211d99ab79517b674d63f05ddeee94682b27` | Recorded from GitHub API asset `digest` field (not downloaded locally; verified in CI). |
| `lean-4.37.1-windows.tar.zst` | `a1e619c20898254ca487566410ff56fcaf896c8ce7e93a6dcd73119dcd66bdc1` | Recorded from GitHub API asset `digest` field (Windows local elan unpack verified working). |

Release also publishes `.zip` equivalents (`lean-4.37.1-linux.zip`, `lean-4.37.1-darwin.zip`,
`lean-4.37.1-windows.zip`, plus `aarch64` variants for `linux` and `darwin`). For CI on
`x86_64` (`ubuntu-latest` / `macos-latest`), `.tar.zst` extracted with system `tar` (after
verifying SHA-256 of the downloaded archive) or `.zip` extracted with Python `zipfile`
are both available; Build selects one and immediately runs `lean --version` and
`lake --version` as a fail-fast smoke test.

## Observed failure: elan 4.5.0 `.tar.zst` unpack on Linux (WSL2)

On this Windows host, elan `4.5.0 (36ddaff58 2026-11-30)` installed for Windows unpacked
`lean-4.37.1-windows` cleanly (`lean --version` and `CoreProbe.lean` both green). The same
elan version installing `leanprover/lean4:v4.37.1` for Linux under WSL2 (ext4,
`/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1`) produced shared libraries
with **all-zero leading blocks**:

- `libleanshared.so` (258,441,920 bytes): first 32 bytes `00 00 …`, `file` → `data`.
- `libleanshared_1.so` (6,240 bytes): first 32 bytes `00 00 …`, `file` → `data`.
- `libleanshared_2.so` / `_3.so` had valid `7f 45 4c 46` ELF magic.

`lean` failed with `error while loading shared libraries: …/libleanshared_1.so: invalid ELF header`.

**Fix applied in WSL (verified working):** re-downloaded official
`lean-4.37.1-linux.tar.zst`, verified `sha256sum` matched `dd354d8f…`, extracted with
Python 3.14 stdlib `tarfile` (`r:zst`, backed by `compression.zstd`), replaced the elan
toolchain directory contents with the clean extraction, and confirmed:
- `libleanshared.so` and `libleanshared_1.so` start with `7f 45 4c 46` ELF magic;
- `lean --version` and `lake --version` run;
- `CoreProbe.lean` typechecks/proves cleanly (`coreprobe_exit=0`) in WSL;
- a scratch `lake new` package builds to a native ELF executable (`lake build` 13 jobs,
  `Build completed successfully`, linked via `/usr/bin/cc` / gcc).

**Consequence for CI:** `leanprover/lean-action` bootstraps elan from `master` and lets elan
unpack toolchains; to keep CI deterministic and avoid this failure mode, CI downloads the
pinned official archive directly, verifies its SHA-256, extracts with system tools, puts
`<extract>/bin` on `PATH` (or `$GITHUB_PATH`), and runs `lake`/`lean` directly without elan
proxies (set `ELAN` unused / call real toolchain binaries directly).

## Local toolchain locations used on this machine

- Windows: `%USERPROFILE%\.elan\toolchains\leanprover--lean4---v4.37.1` (installed via
  `elan-init.ps1 -NoPrompt:$true -NoModifyPath:$true -DefaultToolchain none`; user PATH not
  modified). Invoke via `$env:ELAN_TOOLCHAIN = "leanprover/lean4:v4.37.1"` with
  `$env:USERPROFILE\.elan\bin` prepended to session `PATH` for `lake`/`lean` proxies, or
  invoke the toolchain `bin/lean.exe` / `bin/lake.exe` directly with `lean-toolchain` present.
- WSL (Ubuntu 26.04, user `charles`): `/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1`
  (re-extracted cleanly as above). Invoke via `/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean`
  and `…/bin/lake` directly (no elan proxy needed).
