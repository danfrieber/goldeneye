#!/usr/bin/env bash
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
SCRIPTS_DIR="$CLAUDE_DIR/scripts"
SETTINGS="$CLAUDE_DIR/settings.json"
BINARY_DEST="$SCRIPTS_DIR/goldeneye"
HOOK_CMD='~/.claude/scripts/goldeneye'

say() { printf "\033[1;33m[goldeneye]\033[0m %s\n" "$*"; }
err() { printf "\033[1;31m[goldeneye]\033[0m %s\n" "$*" >&2; }

if ! command -v jq >/dev/null 2>&1; then
  err "This uninstaller requires jq for safe JSON editing."
  err "Install with: brew install jq"
  exit 1
fi

if [[ -f "$BINARY_DEST" ]]; then
  rm -f "$BINARY_DEST"
  say "Removed binary: $BINARY_DEST"
else
  say "No binary found at $BINARY_DEST."
fi

if [[ ! -f "$SETTINGS" ]]; then
  say "No settings.json found. Nothing else to do."
  exit 0
fi

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="$SETTINGS.goldeneye-uninstall-backup-$TIMESTAMP"
cp "$SETTINGS" "$BACKUP"
say "Backed up settings.json to: $BACKUP"

UPDATED=$(jq --arg cmd "$HOOK_CMD" '
  if .hooks.Stop then
    .hooks.Stop |= map(
      .hooks |= (map(select(.command != $cmd))) |
      select(.hooks | length > 0)
    )
  else . end
' "$SETTINGS")

if [[ "$UPDATED" == "$(cat "$SETTINGS")" ]]; then
  say "Goldeneye hook was not present in settings.json. No change."
  exit 0
fi

echo "$UPDATED" > "$SETTINGS.tmp"
mv "$SETTINGS.tmp" "$SETTINGS"

say "Removed Goldeneye Stop hook from $SETTINGS."
