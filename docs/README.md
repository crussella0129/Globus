# Project Book

This directory is the canonical Sprint Loops Book: project intent, executable
work, realization evidence, and sprint provenance live here together.

## Standing Unix compatibility gate

Per [INT-0005](intents/INT-0005-unix-compatibility.md) (commitment 5 / AC5),
**every future sprint's test plan must include Unix compatibility checks** before
its plans are locked and before its sprint can close:

1. **Multi-OS host CI:** the Rust validator test suite and the Lean proof build
   (`lake build`, runtime Lean tests, axiom audit, `leanchecker`) must run green in
   CI on Linux (`ubuntu-latest`) and macOS (`macos-latest`), alongside the manual
   SHA-256-compatible git checkout that this repository requires.
2. **Dual-OS local verification on Windows hosts:** on Windows development hosts
   with WSL available, sprint build and test verification runs in **both** native
   **Windows** and **WSL** (native ext4 filesystem, not `/mnt/c` DrvFS), using
   `scripts/verify-cross-os.sh` (or an equivalent checked-in runner). Sprint test
   reports record the results of both Windows and WSL runs, and keep local
   Windows/WSL build artifact directories (`target/`, `lean/.lake/`) separate.
3. **Platform honesty:** README and sprint test reports state the exact platforms
   exercised and never imply CI coverage on untested Unix/BSD systems. INT-0005
   remains `active` as a standing gate and is not closed by one sprint's green run.
