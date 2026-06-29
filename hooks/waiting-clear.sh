#!/bin/bash
# UserPromptSubmit hook: user just replied in this session -> no longer waiting.
# Removes this session's state file so the menu bar count drops.

WAITING_DIR="$HOME/.claude/waiting"

input=$(cat)
sid=$(printf '%s' "$input" | jq -r '.session_id // empty')
[ -z "$sid" ] && sid="unknown-$PPID"

rm -f "$WAITING_DIR/$sid"

open -g "swiftbar://refreshplugin?name=claude-waiting" >/dev/null 2>&1 || true

exit 0
