#!/usr/bin/env bash
# TMA-Linux — build the Linux-only shared TMA Chromium shell.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
source "$SCRIPT_DIR/scripts/tma_conf.sh"
source "$SCRIPT_DIR/scripts/tma_ui.sh"
REPO_ROOT="$SCRIPT_DIR"
MEDIA_SUDO_POLICY=none
TMOS_CLI_SUDO_POLICY=none
tma_ui_bootstrap 'TMA-LINUX BUILD' "$REPO_ROOT" "$REPO_ROOT/build.log" "$0" "$@"
tma_ui_begin 'TMA-LINUX BUILD'
tma_plan_singleton "action-${BASHPID}-tma-linux-build" 'TMA-LINUX BUILD'

jobs_args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --jobs)
      [[ $# -ge 2 ]] || { echo 'error: --jobs needs a number' >&2; exit 2; }
      jobs_args+=("--jobs" "$2"); shift 2 ;;
    --jobs=*)
      jobs_args+=("$1"); shift ;;
    *) break ;;
  esac
done

case "${1:-}" in
  '')
    scripts/install_deps.sh
    scripts/setup_chromium.sh
    scripts/build_tma.sh ${jobs_args[@]+"${jobs_args[@]}"}
    scripts/package_tma.sh
    ;;
  deps)
    shift; scripts/install_deps.sh "$@";;
  setup)
    shift; scripts/setup_chromium.sh "$@";;
  build)
    shift; scripts/build_tma.sh "$@" ${jobs_args[@]+"${jobs_args[@]}"};;
  package)
    shift; scripts/package_tma.sh "$@";;
  run)
    shift; scripts/run_tma.sh "$@";;
  clean)
    rm -rf "${CHROMIUM_SRC:-$HOME/chromium/src}/out/Default" "$SCRIPT_DIR/.tmos-work";;
  distclean)
    rm -rf "${CHROMIUM_SRC:-$HOME/chromium/src}" "${DEPOT_TOOLS:-$HOME/depot_tools}" "$SCRIPT_DIR/.tmos-work";;
  *)
    echo "usage: $0 [--jobs N] [deps|setup|build|package|run|clean|distclean]" >&2
    exit 2;;
esac
