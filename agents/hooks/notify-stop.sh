#!/usr/bin/env bash
set -euo pipefail

# Drain stdin (hook JSON payload) so callers do not hit EPIPE.
cat >/dev/null || true

if command -v osascript >/dev/null 2>&1; then
  if [ -n "${CURSOR_VERSION:-}" ]; then
    title="Cursor"
  else
    title="Claude Code"
  fi
  osascript -e "display notification \"$title has concluded its response\" with title \"$title\"" >/dev/null 2>&1 || true
  if command -v afplay >/dev/null 2>&1; then
    afplay /System/Library/Sounds/Tink.aiff >/dev/null 2>&1 &
  fi
fi

echo '{}'
