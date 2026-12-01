#!/usr/bin/env bash
set -euo pipefail

payload=$(cat || true)

status=""
gen_id=""
if [ -n "$payload" ] && command -v jq >/dev/null 2>&1; then
  status=$(printf '%s' "$payload" | jq -r '.status // empty' 2>/dev/null || true)
  gen_id=$(printf '%s' "$payload" | jq -r '.generation_id // empty' 2>/dev/null || true)
fi

aborted_file="${TMPDIR:-/tmp}/cursor-stop-aborted-${UID:-$(id -u)}.log"

case "$status" in
  aborted)
    if [ -n "$gen_id" ]; then
      printf '%s\n' "$gen_id" >> "$aborted_file"
    fi
    echo '{}'
    exit 0
    ;;
  error)
    # Work around a Cursor CLI bug where cancelling a turn fires both
    # status="aborted" and status="error" for the same generation_id.
    if [ -n "$gen_id" ]; then
      sleep 0.3
      if [ -f "$aborted_file" ] && grep -Fxq "$gen_id" "$aborted_file" 2>/dev/null; then
        echo '{}'
        exit 0
      fi
    fi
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
