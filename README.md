# Claude Code "waiting on you" menu bar indicator

A single macOS menu bar icon (🤖) that shows how many Claude Code sessions have
finished and are waiting for your reply — across all your tabs/projects.

- **🤖** — nothing waiting on you
- **🤖 3** — 3 sessions finished and waiting for your response
- Click it → dropdown lists which projects are waiting and for how long

The count goes **up** when Claude finishes a turn (`Stop` hook) and **down**
when you send your next message (`UserPromptSubmit` hook).

## How it works

| Piece | What it does |
|-------|--------------|
| `hooks/waiting-mark.sh` | `Stop` hook — writes a state file for the session into `~/.claude/waiting/` |
| `hooks/waiting-clear.sh` | `UserPromptSubmit` hook — removes that session's state file |
| `plugins/claude-waiting.5s.sh` | [SwiftBar](https://swiftbar.app) plugin that renders the icon + count |

State lives in `~/.claude/waiting/` (one tiny file per waiting session).
Hooks ping SwiftBar to refresh instantly; it also polls every 5s as a backstop.
Stale entries (terminal closed without replying) auto-expire after 24h.

## Install

Requires [Homebrew](https://brew.sh) and `jq` (`brew install jq`).

```sh
git clone https://github.com/<you>/claude-waiting-menubar.git
cd claude-waiting-menubar
./install.sh
```

The installer is idempotent — it installs SwiftBar if missing, copies the
scripts, and merges the two hooks into your `~/.claude/settings.json` without
touching anything else. Optionally pass a custom plugin folder:

```sh
./install.sh "$HOME/Documents/Swiftbar"
```

If the menu bar shows the word "SwiftBar" instead of 🤖, click it →
**Change Plugin Folder** → choose your plugin folder (default
`~/Documents/Swiftbar`). macOS may ask to grant SwiftBar access to that folder.

> Note: Claude Code reads `settings.json` at session start, so only sessions
> opened **after** install will report. Restart any already-running sessions.

## Uninstall

```sh
rm -rf ~/.claude/waiting ~/.claude/hooks/waiting-*.sh
# then remove the two hook entries from ~/.claude/settings.json
brew uninstall --cask swiftbar   # optional
```
