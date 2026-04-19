#!/usr/bin/env bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/danfrieber/goldeneye/main"
CLAUDE_DIR="$HOME/.claude"
SCRIPTS_DIR="$CLAUDE_DIR/scripts"
SETTINGS="$CLAUDE_DIR/settings.json"
BINARY_DEST="$SCRIPTS_DIR/goldeneye"
HOOK_CMD='~/.claude/scripts/goldeneye'

say() { printf "\033[1;33m[goldeneye]\033[0m %s\n" "$*"; }
err() { printf "\033[1;31m[goldeneye]\033[0m %s\n" "$*" >&2; }

if [[ "$(uname)" != "Darwin" ]]; then
  err "Goldeneye is macOS only. Aborting."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  err "This installer requires jq for safe JSON editing."
  err "Install with: brew install jq"
  exit 1
fi

if [[ ! -d "$CLAUDE_DIR" ]]; then
  err "No ~/.claude directory found. Is Claude Code installed?"
  exit 1
fi

mkdir -p "$SCRIPTS_DIR"

say "Downloading binary..."
curl -fsSL "$REPO_RAW/goldeneye" -o "$BINARY_DEST.tmp"
chmod +x "$BINARY_DEST.tmp"
mv "$BINARY_DEST.tmp" "$BINARY_DEST"

if [[ ! -f "$SETTINGS" ]]; then
  say "No settings.json found. Creating a new one with the Stop hook."
  cat > "$SETTINGS" <<EOF
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$HOOK_CMD",
            "async": true
          }
        ]
      }
    ]
  }
}
EOF
  say "Installed. Run a Claude turn to see the flash."
  exit 0
fi

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="$SETTINGS.goldeneye-backup-$TIMESTAMP"
cp "$SETTINGS" "$BACKUP"
say "Backed up settings.json to: $BACKUP"

if jq -e --arg cmd "$HOOK_CMD" '
  (.hooks.Stop // []) | any(.hooks // [] | any(.command == $cmd))
' "$SETTINGS" >/dev/null; then
  say "Goldeneye hook already present in settings.json. Nothing to do."
  exit 0
fi

PROPOSED=$(jq --arg cmd "$HOOK_CMD" '
  .hooks //= {} |
  .hooks.Stop //= [] |
  .hooks.Stop += [{
    "hooks": [{
      "type": "command",
      "command": $cmd,
      "async": true
    }]
  }]
' "$SETTINGS")

echo
say "Proposed change to $SETTINGS:"
echo "---"
diff <(cat "$SETTINGS") <(echo "$PROPOSED") || true
echo "---"
echo
read -r -p "Apply this change? [y/N] " reply
if [[ "$reply" != "y" && "$reply" != "Y" ]]; then
  say "Aborted. Binary is at $BINARY_DEST but not wired up."
  say "Your settings.json was not modified. Backup at $BACKUP is still there if you want to remove it."
  exit 0
fi

echo "$PROPOSED" > "$SETTINGS.tmp"
mv "$SETTINGS.tmp" "$SETTINGS"

say "Installed. Run a Claude turn to see the flash."
say "Uninstall anytime: curl -fsSL $REPO_RAW/uninstall.sh | bash"
