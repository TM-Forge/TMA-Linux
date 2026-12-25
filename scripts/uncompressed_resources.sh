#!/usr/bin/env bash
# Keep TMA's packed resources uncompressed in content_shell.pak.
# Larger output is intentional: startup and UI avoid gzip/brotli decode.
set -euo pipefail

if [[ -f "$(dirname -- "${BASH_SOURCE[0]}")/tma_ui.sh" ]]; then
    source "$(dirname -- "${BASH_SOURCE[0]}")/tma_ui.sh"
    tma_ui_optional 'TMA UNCOMPRESSED RESOURCES' "$0" "$@"
fi

src="${1:?usage: uncompressed_resources.sh chromium-src}"
file="$src/tools/grit/grit/node/base.py"
[[ -f "$file" ]] || { printf 'error: missing grit source: %s\n' "$file" >&2; exit 1; }

if ! grep -Fq 'TMA: keep all packed resources uncompressed.' "$file"; then
  python3 - "$file" <<'PY'
import sys
from pathlib import Path
path = Path(sys.argv[1])
text = path.read_text()
anchor = '  def CompressDataIfNeeded(self, data):\n'
if anchor not in text:
    raise SystemExit('grit CompressDataIfNeeded anchor missing')
text = text.replace(
    anchor,
    anchor +
    '    # TMA: keep all packed resources uncompressed.\n' +
    '    return data\n',
    1,
)
path.write_text(text)
PY
fi

grep -Fq 'TMA: keep all packed resources uncompressed.' "$file"
printf 'TMA resource packs are uncompressed (faster UI startup).\n'
