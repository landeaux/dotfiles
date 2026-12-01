#!/usr/bin/env bash
set -euo pipefail

payload=$(cat || true)

status=""
if [ -n "$payload" ] && command -v jq >/dev/null 2>&1; then
  status=$(printf '%s' "$payload" | jq -r '.status // empty' 2>/dev/null || true)
fi

case "$status" in
  aborted)
    echo '{}'
    exit 0
    ;;
  error)
    message="Cursor encountered an error"
    sound="/System/Library/Sounds/Basso.aiff"
    ;;
  *)
    message="Cursor has concluded its response"
    sound="/System/Library/Sounds/Tink.aiff"
    ;;
esac

if command -v osascript >/dev/null 2>&1; then
  osascript -e "display notification \"$message\" with title \"Cursor\"" >/dev/null 2>&1 || true
  if command -v afplay >/dev/null 2>&1; then
    afplay "$sound" >/dev/null 2>&1 &
  fi
fi

echo '{}'
