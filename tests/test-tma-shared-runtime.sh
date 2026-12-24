#!/usr/bin/env bash
# Static checks for the single shared TMA runtime and its URL-argument bridge.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd -- "$ROOT/../.." && pwd)"
fail() { echo "FAIL: $*" >&2; exit 1; }

# Runtime argument support is implemented in the shared TMA source.
grep -q -- '--open-url' "$ROOT/tma/app/tma_main.cc" || fail 'missing --open-url parser'
grep -q -- '--app-id' "$ROOT/tma/app/tma_main.cc" || fail 'missing --app-id parser'
grep -q -- '--size' "$ROOT/tma/app/tma_main.cc" || fail 'missing --size parser'
grep -q 'RequestedUrl()' "$ROOT/tma/browser/tma_browser_main_parts.cc" || fail 'startup URL override not wired'
grep -q 'RuntimeAppId()' "$ROOT/tma/browser/tma_platform_delegate.cc" || fail 'runtime app id not wired'
grep -q 'RuntimeWindowWidth()' "$ROOT/tma/browser/tma_view.cc" || fail 'runtime window size not wired'

# Apps use the one TMA stage and never copy/rebuild TMA or enable the old lock.
for app in TML TMS TMG; do
  lower="$(printf '%s' "$app" | tr '[:upper:]' '[:lower:]')"
  grep -q 'tma_shared_ensure' "$REPO_ROOT/App/$app/build.sh" || fail "$app build does not use shared TMA"
  grep -q 'tma_shared_stage_dir' "$REPO_ROOT/App/$app/pack.sh" || fail "$app pack does not use shared TMA"
  grep -q -- '--open-url' "$REPO_ROOT/App/$app/run-$lower.sh" || fail "$app launcher does not pass URL"
  grep -q -- '--app-id' "$REPO_ROOT/App/$app/run-$lower.sh" || fail "$app launcher does not pass app id"
  ! grep -q 'enable_single_instance.cjs' "$REPO_ROOT/App/$app/build.sh" || fail "$app still builds its own TMA copy"
done

# TMA_BIN override is honoured by the shared runtime helper.
TMA_BIN="/bin/true" bash -c 'source "$1"; [[ "$(tma_shared_bin "$2")" == "$TMA_BIN" ]]' _ "$ROOT/scripts/tma_shared.sh" "$REPO_ROOT" || fail 'TMA_BIN override'
echo 'test-tma-shared-runtime: ok'
