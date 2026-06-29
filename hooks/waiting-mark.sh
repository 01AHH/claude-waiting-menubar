#!/bin/bash
# Stop hook: Claude finished a turn in this session -> mark it as "waiting on user".
# Reads hook JSON from stdin (session_id, cwd). Writes a state file the menu bar reads.

WAITING_DIR="$HOME/.claude/waiting"
mkdir -p "$WAITING_DIR"

input=$(cat)
sid=$(printf '%s' "$input" | jq -r '.session_id // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')

# Fall back to a stable id if session_id is missing, so we never write a junk file.
[ -z "$sid" ] && sid="unknown-$PPID"
[ -z "$cwd" ] && cwd="$PWD"

label=$(basename "$cwd")
ts=$(date +%s)

# Format: epoch<TAB>display-label  (one line, read by the SwiftBar plugin)
printf '%s\t%s\n' "$ts" "$label" > "$WAITING_DIR/$sid"

# Nudge SwiftBar to refresh immediately (no-op if SwiftBar isn't running).
open -g "swiftbar://refreshplugin?name=claude-waiting" >/dev/null 2>&1 || true

exit 0
