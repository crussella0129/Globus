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

## `.zip` digests (selected for CI — verified in Plan)

CI uses the `.zip` archives because Python 3 stdlib `zipfile` extraction works on all three OSes without `zstd` or `unzip` binaries (neither of which is installed in this machine's WSL Ubuntu):

| Archive | SHA-256 |
|---|---|
| `lean-4.37.1-linux.zip` | `989267d989e6fa830df3106dc5fccddc97abf63e3ad9e19e697f47df62e5094c` |
| `lean-4.37.1-darwin.zip` (x86_64) | `eca187bcedcdd372d6c675cda394c6005b36194c7bcc3e4ecd5799b308e7f156` |
| `lean-4.37.1-darwin_aarch64.zip` (Apple Silicon arm64) | `9a8b6e4ada5a92736a48dbb841fe7ce8a87a716adaa1b55cf84734e6c73f409d` |
| `lean-4.37.1-linux_aarch64.zip` (reference only, not in CI matrix) | `8cb24d17a0aeab2d3d81b2113e31775e5130a5b0da61afd6f1f1675371ca2f21` |

Archive selection in CI must use `uname -s` **and** `uname -m` (`Linux`/`x86_64` → `linux.zip`; `Darwin`/`arm64` → `darwin_aarch64.zip`; `Darwin`/`x86_64` → `darwin.zip`), because `macos-latest` can be an arm64 runner while `darwin.zip` without suffix is x86_64. Top-level directory inside the zip is derived from the archive entries rather than hardcoded.

Also verified in WSL Plan phase with direct toolchain `bin` on `PATH` (no elan proxies ahead):
- `lake build` and `lake exe <name>` work for `[[lean_exe]]` targets in `lakefile.toml` (C objects compiled and ELF linked, exit 0).
- `lake env leanchecker` with no arguments fails on default module-name casing (`Could not find any oleans for: Lcprobe`); `lake env leanchecker <Mod1> <Mod2> ...` with explicit module names exits 0. Plan passes the explicit list of all `Globus*` library modules.

Verified end-to-end in WSL during Plan: downloaded `lean-4.37.1-linux.zip`, asserted `sha256` matched `989267d9…`, extracted via `zipfile` restoring `(info.external_attr >> 16) & 0o777` permissions, and ran `lean --version` and `lake --version` successfully from the extracted `bin/` directory. On Windows Git Bash prefer `python` (real Python 3.13) over `python3` (`WindowsApps` Store alias stub on this host).

## Local toolchain locations used on this machine

- Windows: `%USERPROFILE%\.elan\toolchains\leanprover--lean4---v4.37.1` (installed via
  `elan-init.ps1 -NoPrompt:$true -NoModifyPath:$true -DefaultToolchain none`; user PATH not
  modified). Invoke via `$env:ELAN_TOOLCHAIN = "leanprover/lean4:v4.37.1"` with
  `$env:USERPROFILE\.elan\bin` prepended to session `PATH` for `lake`/`lean` proxies, or
  invoke the toolchain `bin/lean.exe` / `bin/lake.exe` directly with `lean-toolchain` present.
- WSL (Ubuntu 26.04, user `charles`): `/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1`
  (re-extracted cleanly as above). Invoke via `/home/charles/.elan/toolchains/leanprover--lean4---v4.37.1/bin/lean`
  and `…/bin/lake` directly (no elan proxy needed).
