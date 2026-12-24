# Owner: Time And Time Studio
# Date: 2026-10-09 08:50 +0700
#
# Shared reader for <repo>/tma.conf. Sourced by build.sh and scripts/*.sh.
# The binary name is locked to "tma"; tma.conf only carries the shell version.
#
# Syntax the parser understands is deliberately tiny: flat `key = value`, one
# per line, `#` at the start of a line is a comment, and the value runs verbatim
# to the end of the line (so a value must not contain `#`).

_tma_conf_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMA_CONF="${TMA_CONF:-$_tma_conf_dir/tma.conf}"

# tma_conf_get <key>
#
# Prints the last assignment of <key>, with surrounding whitespace removed.
# Exits 1 if the key is absent, so callers that want a default should use
# `$(tma_conf_get key) || true` or supply their own fallback.
tma_conf_get() {
  local key="$1" raw
  [[ -f "$TMA_CONF" ]] || return 1
  raw="$(grep -E "^[[:space:]]*${key}[[:space:]]*=" "$TMA_CONF" | tail -n1)"
  # Absent key: grep produced no line. A present key with an empty value does
  # reach here and is returned as an empty string on success.
  [[ -n "$raw" ]] || return 1
  raw="${raw#*=}"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  printf '%s\n' "$raw"
}

# tma_conf_name
#
# The binary is always named "tma". app_name is not configurable.
tma_conf_name() {
  printf 'tma\n'
}

# tma_conf_valid_name <value>
#
# True when <value> is safe to use as a GN string and spliced into a
# percent-encoded URL: ASCII, starts with a letter or digit, then only
# letters, digits, '.', '_' and '-'.
tma_conf_valid_name() {
  [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]]
}

# tma_conf_gn_escape <value>
#
# Escapes a value for the inside of a GN string literal, which is what
# setup_chromium.sh needs when it turns the file into GN arguments.
tma_conf_gn_escape() {
  local v="$1"
  v="${v//\\/\\\\}"
  v="${v//\"/\\\"}"
  printf '%s' "$v"
}
