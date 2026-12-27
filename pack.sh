#!/usr/bin/env bash
# Package a staged TMA-Linux runtime as a GitHub Release archive.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT/scripts/tma_ui.sh"
VERSION="$(tr -d '[:space:]' < "$ROOT/APP_VERSION")"
STAGE="${TMFORGE_APP_WORK_ROOT:-$ROOT/.tmforge-work/apps}/TMA/stage"
[[ -x "$STAGE/tma" ]] || { echo "error: TMA stage is missing: $STAGE/tma" >&2; exit 1; }
OUT="${TMFORGE_APP_OUTPUT_ROOT:-$ROOT/dist}/TMA"
NAME="tma-linux-$VERSION"
mkdir -p "$OUT" "$OUT/release"
rm -rf -- "$OUT/release/$NAME"
mkdir -p "$OUT/release/$NAME"
cp -a "$STAGE/." "$OUT/release/$NAME/"
rm -f "$OUT/release/$NAME"/*.log
cp -f "$ROOT/install.sh" "$OUT/release/$NAME/install.sh"
chmod 0755 "$OUT/release/$NAME/install.sh"
tar -C "$OUT/release" -czf "$OUT/$NAME.tar.gz" "$NAME"
( cd "$OUT" && sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256" )
printf 'Packed: %s\n' "$OUT/$NAME.tar.gz"
