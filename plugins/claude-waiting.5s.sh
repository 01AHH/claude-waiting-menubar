#!/bin/bash
# <xbar.title>Claude Waiting</xbar.title>
# <xbar.desc>Shows how many Claude Code sessions are waiting on you to reply.</xbar.desc>
# SwiftBar refreshes this every 5s, and Claude Code hooks refresh it instantly.

WAITING_DIR="$HOME/.claude/waiting"
mkdir -p "$WAITING_DIR"

# Prune stale entries (terminal closed without replying) older than 24h.
now=$(date +%s)
for f in "$WAITING_DIR"/*; do
  [ -e "$f" ] || continue
  ts=$(cut -f1 "$f" 2>/dev/null)
  [[ "$ts" =~ ^[0-9]+$ ]] || { rm -f "$f"; continue; }
  (( now - ts > 86400 )) && rm -f "$f"
done

# Count and collect waiting sessions.
count=0
lines=""
for f in "$WAITING_DIR"/*; do
  [ -e "$f" ] || continue
  count=$((count + 1))
  ts=$(cut -f1 "$f")
  label=$(cut -f2 "$f")
  mins=$(( (now - ts) / 60 ))
  if (( mins < 1 )); then age="just now"; elif (( mins < 60 )); then age="${mins}m ago"; else age="$(( mins / 60 ))h ago"; fi
  lines+="${label}    ${age}"$'\n'
done

# --- Menu bar (single icon). One line before the first separator = one menu bar item. ---
if (( count == 0 )); then
  echo "🤖"
else
  echo "🤖 $count"
fi

echo "---"

if (( count == 0 )); then
  echo "No sessions waiting on you"
else
  echo "$count session(s) waiting on you | size=13"
  echo "---"
  printf '%s' "$lines" | while IFS= read -r l; do
    [ -n "$l" ] && echo "$l | font=Menlo size=12"
  done
fi
echo "---"
echo "Refresh | refresh=true"
