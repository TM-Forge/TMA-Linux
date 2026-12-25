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
grep -q 'TMA requires --open-url URL' "$ROOT/tma/app/tma_main.cc" || fail 'missing --open-url refusal'
grep -q 'TMA requires --app-id ID' "$ROOT/tma/app/tma_main.cc" || fail 'missing --app-id refusal'
grep -q 'TMA requires --size WxH' "$ROOT/tma/app/tma_main.cc" || fail 'missing --size refusal'
! grep -q 'ValidUrl(arg) && url.empty()' "$ROOT/tma/app/tma_main.cc" || fail 'bare URL must be refused'
[[ ! -e "$ROOT/tma.conf" ]] || fail 'tma.conf should be removed; APP_VERSION is the only version source'
grep -q 'RuntimeAppId()' "$ROOT/tma/browser/tma_platform_delegate.cc" || fail 'runtime app id not wired'
grep -q 'RuntimeWindowWidth()' "$ROOT/tma/browser/tma_view.cc" || fail 'runtime window size not wired'

# Apps use the one TMA stage and never copy/rebuild TMA or enable the old lock.
for app in TML TMS TMG; do
  lower="$(printf '%s' "$app" | tr '[:upper:]' '[:lower:]')"
  grep -q 'tma_shared_ensure' "$REPO_ROOT/App/$app/pack.sh" || fail "$app pack does not fetch shared TMA"
  grep -q 'tma_shared_stage_dir' "$REPO_ROOT/App/$app/pack.sh" || fail "$app pack does not use shared TMA"
  ! grep -qE 'TMA_BIN|TMA_LOCAL_BUILD|TMA_DISABLE_RELEASE_FETCH|TMA_WINDOWS_DIR' "$REPO_ROOT/App/$app/scripts/tma_shared.sh" || fail "$app still has local TMA cache env"
  grep -q -- '--open-url' "$REPO_ROOT/App/$app/run-$lower.sh" || fail "$app launcher does not pass URL"
  grep -q -- '--app-id' "$REPO_ROOT/App/$app/run-$lower.sh" || fail "$app launcher does not pass app id"
  grep -q -- '--size' "$REPO_ROOT/App/$app/run-$lower.sh" || fail "$app launcher does not pass window size"
  ! grep -q 'enable_single_instance.cjs' "$REPO_ROOT/App/$app/build.sh" || fail "$app still builds its own TMA copy"
done

grep -q 'fetch_github_release.sh' "$ROOT/scripts/tma_shared.sh" || fail 'shared runtime must fetch from GitHub releases'
echo 'test-tma-shared-runtime: ok'
