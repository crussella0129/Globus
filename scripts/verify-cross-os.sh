#!/usr/bin/env bash
# Dual-OS verification script (Sprint 2 T-210, INT-0005 AC2 / AC4 / AC5, INT-0004 AC5).
#
# Usage (from Git Bash on Windows or Linux bash):
#   bash scripts/verify-cross-os.sh                  # native Windows checks, then WSL ext4 checks
#   bash scripts/verify-cross-os.sh --windows-only   # native Windows checks only
#   bash scripts/verify-cross-os.sh --inside-wsl <repo-wsl-path>
#                                                   # inner mode (invoked by wsl.exe): rsync into
#                                                   # $HOME/globus-wsl-verify on native ext4 and test there
#
# Invariants (INT-0005 Consequences):
# - LF-only file (enforced by .gitattributes and tests/cross_platform_paths.rs).
# - Invoked by file path (`wsl.exe -e bash <script>`), never inline `bash -c` strings from PowerShell.
# - WSL builds run in WSL-native filesystem ($HOME, ext4), never on /mnt/c DrvFS, so case-sensitivity
#   is real and .lake / target build artifacts never cross-contaminate Windows builds.

set -euo pipefail

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

LECHECK_MODS="Globus Globus.Types Globus.Combine Globus.Sort Globus.Sha256 Globus.Canonical Globus.Checks Globus.Parse"

to_wsl_mount_path() {
  local p="$1"
  p="${p//\\//}"
  if [[ "$p" =~ ^/([a-zA-Z])/(.*)$ ]]; then
    local d="${BASH_REMATCH[1],,}"
    printf '/mnt/%s/%s' "$d" "${BASH_REMATCH[2]}"
  elif [[ "$p" =~ ^([a-zA-Z]):/(.*)$ ]]; then
    local d="${BASH_REMATCH[1],,}"
    printf '/mnt/%s/%s' "$d" "${BASH_REMATCH[2]}"
  else
    printf '%s' "$p"
  fi
}

is_windows_host() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

run_windows_checks() {
  local tc_bin="${LEAN_TC_BIN:-$USERPROFILE/.elan/toolchains/leanprover--lean4---v4.37.1/bin}"
  tc_bin="$(cygpath -u "$tc_bin")"
  export PATH="$tc_bin:$PATH"

  echo "== Windows toolchain =="
  lean --version
  lake --version

  echo "== Windows Rust fmt/clippy =="
  (cd "$ROOT" && cargo fmt --check)
  (cd "$ROOT" && cargo clippy --all-targets -- -D warnings)

  echo "== Windows Lean build, tests, axiom audit, leanchecker =="
  (cd "$ROOT/lean" && lake build)
  (cd "$ROOT/lean" && lake exe globus-lean-tests)
  (cd "$ROOT/lean" && lake exe globus-lean-audit)
  (cd "$ROOT/lean" && lake exe globus-lean-audit --self-test)
  (cd "$ROOT/lean" && lake env leanchecker $LECHECK_MODS)

  echo "== Windows Rust tests + enforced Lean conformance =="
  (cd "$ROOT" && GLOBUS_REQUIRE_LEAN=1 cargo test --all)
  (cd "$ROOT" && GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance)

  echo "WINDOWS_OK"
}

run_wsl_checks_in_dir() {
  local workdir="$1"
  export PATH="/home/charles/.cargo/bin:$HOME/.cargo/bin:$HOME/.elan/toolchains/leanprover--lean4---v4.37.1/bin:$PATH"

  echo "== WSL filesystem =="
  case "$workdir" in
    /mnt/*)
      echo "refusing to build on /mnt DrvFS (case-insensitive / cross-OS artifact sharing risk): $workdir" >&2
      return 1
      ;;
  esac
  df -T "$workdir" | tail -n 2

  echo "== WSL Lean build, tests, axiom audit, leanchecker =="
  (cd "$workdir/lean" && lake build)
  (cd "$workdir/lean" && lake exe globus-lean-tests)
  (cd "$workdir/lean" && lake exe globus-lean-audit)
  (cd "$workdir/lean" && lake exe globus-lean-audit --self-test)
  (cd "$workdir/lean" && lake env leanchecker $LECHECK_MODS)

  echo "== WSL direct audit without LEAN_PATH / elan on PATH =="
  local clean_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
  (cd "$workdir/lean" && env -u LEAN_PATH PATH="$clean_path" ./.lake/build/bin/globus-lean-audit)
  (cd "$workdir/lean" && env -u LEAN_PATH PATH="$clean_path" ./.lake/build/bin/globus-lean-audit --self-test)

  echo "== WSL Rust tests + enforced Lean conformance =="
  (cd "$workdir" && GLOBUS_REQUIRE_LEAN=1 cargo test --all)
  (cd "$workdir" && GLOBUS_REQUIRE_LEAN=1 cargo test --test lean_conformance)

  echo "== WSL case-sensitivity probe on native filesystem =="
  local tmpd
  tmpd="$(mktemp -d "$HOME/case-probe.XXXXXX")"
  echo "lower" > "$tmpd/CaseProbe"
  if [ -f "$tmpd/caseprobe" ]; then
    echo "case-sensitivity probe FAILED: lowercase path matched on filesystem" >&2
    rm -rf "$tmpd"
    return 1
  fi
  rm -rf "$tmpd"
  echo "case-sensitivity probe passed (case-distinct paths behave as Unix case-sensitive)"
}

run_inner_wsl() {
  local repo_wsl="$1"
  local dest="$HOME/globus-wsl-verify"
  mkdir -p "$dest"
  rsync -a --delete --exclude=.git --exclude=target --exclude=lean/.lake "$repo_wsl/" "$dest/"
  run_wsl_checks_in_dir "$dest"
  echo "WSL_OK"
}

case "${1:-}" in
  --inside-wsl)
    if [ "$#" -ne 2 ]; then
      echo "usage: $0 --inside-wsl <repo-wsl-path>" >&2
      exit 2
    fi
    run_inner_wsl "$2"
    ;;
  --windows-only)
    run_windows_checks
    ;;
  "")
    if is_windows_host; then
      run_windows_checks
      script_wsl="$(to_wsl_mount_path "$SCRIPT_PATH")"
      repo_wsl="$(to_wsl_mount_path "$ROOT")"
      MSYS2_ARG_CONV_EXCL="*" MSYS_NO_PATHCONV=1 wsl.exe -e bash "$script_wsl" --inside-wsl "$repo_wsl"
    else
      run_wsl_checks_in_dir "$ROOT"
      echo "WSL_OK"
    fi
    ;;
  *)
    echo "unknown argument: $1" >&2
    echo "usage: $0 [--windows-only | --inside-wsl <repo-wsl-path>]" >&2
    exit 2
    ;;
esac
