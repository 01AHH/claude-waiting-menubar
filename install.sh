#!/bin/bash
# Installer for the "Claude waiting" menu bar indicator.
# Safe to re-run: it won't duplicate hooks or clobber your existing settings.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="${1:-$HOME/Documents/Swiftbar}"   # optional arg: where to keep the SwiftBar plugin
HOOKS_DIR="$HOME/.claude/hooks"
SETTINGS="$HOME/.claude/settings.json"
PLUGIN_NAME="claude-waiting.5s.sh"

echo "==> Installing Claude waiting menu bar indicator"

# 1. Dependencies -----------------------------------------------------------
command -v jq >/dev/null || { echo "jq is required (brew install jq)"; exit 1; }
if ! [ -d /Applications/SwiftBar.app ]; then
  echo "==> Installing SwiftBar via Homebrew"
  brew install --cask swiftbar
fi

# 2. Hook scripts -----------------------------------------------------------
mkdir -p "$HOOKS_DIR" "$HOME/.claude/waiting" "$PLUGIN_DIR"
cp "$REPO_DIR/hooks/waiting-mark.sh"  "$HOOKS_DIR/"
cp "$REPO_DIR/hooks/waiting-clear.sh" "$HOOKS_DIR/"
chmod +x "$HOOKS_DIR/waiting-mark.sh" "$HOOKS_DIR/waiting-clear.sh"

# 3. SwiftBar plugin --------------------------------------------------------
cp "$REPO_DIR/plugins/$PLUGIN_NAME" "$PLUGIN_DIR/"
chmod +x "$PLUGIN_DIR/$PLUGIN_NAME"
xattr -cr "$PLUGIN_DIR/$PLUGIN_NAME" 2>/dev/null || true
defaults write com.ambar.SwiftBar PluginDirectory -string "$PLUGIN_DIR"
defaults write com.ambar.SwiftBar SwiftBarLaunchAtLogin -bool true

# 4. Merge hooks into settings.json (idempotent) ----------------------------
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
MARK_CMD="$HOOKS_DIR/waiting-mark.sh"
CLEAR_CMD="$HOOKS_DIR/waiting-clear.sh"

tmp="$(mktemp)"
jq \
  --arg mark "$MARK_CMD" \
  --arg clear "$CLEAR_CMD" '
  .hooks //= {}
  | .hooks.Stop //= []
  | .hooks.UserPromptSubmit //= []
  # add Stop hook only if not already present
  | (if [.hooks.Stop[].hooks[]?.command] | index($mark) then .
     else .hooks.Stop += [{"hooks":[{"type":"command","command":$mark,"async":true}]}] end)
  # add UserPromptSubmit hook only if not already present
  | (if [.hooks.UserPromptSubmit[].hooks[]?.command] | index($clear) then .
     else .hooks.UserPromptSubmit += [{"hooks":[{"type":"command","command":$clear,"async":true}]}] end)
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"

echo "==> Hooks merged into $SETTINGS"

# 5. Launch -----------------------------------------------------------------
killall SwiftBar 2>/dev/null || true
sleep 1
open -a SwiftBar

cat <<EOF

✅ Done.
   - Look for the 🤖 in your menu bar.
   - If SwiftBar shows "SwiftBar" instead, click it -> Change Plugin Folder ->
     choose: $PLUGIN_DIR
   - Open Claude Code sessions started AFTER this install will report automatically.
EOF
