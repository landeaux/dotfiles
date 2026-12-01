#!/usr/bin/env bash
set -euo pipefail

# Drain stdin (hook JSON payload) so callers do not hit EPIPE.
cat >/dev/null || true

# Skip when invoked by Cursor's third-party Claude hook loader.
if [ -n "${CURSOR_VERSION:-}" ]; then
  echo '{}'
  exit 0
fi

if command -v osascript >/dev/null 2>&1; then
  osascript -e 'display notification "Claude Code has concluded its response" with title "Claude Code"' >/dev/null 2>&1 || true
  if command -v afplay >/dev/null 2>&1; then
    afplay /System/Library/Sounds/Tink.aiff >/dev/null 2>&1 &
  fi
fi

echo '{}'
