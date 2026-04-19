# Goldeneye

A brief red flash across your screen when Claude Code finishes a turn. macOS only.

Useful when you're in a different window and want to know Claude's done without tabbing over.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/danfrieber/goldeneye/main/install.sh | bash
```

The installer:
- Backs up your existing `~/.claude/settings.json` to `~/.claude/settings.json.goldeneye-backup-<timestamp>`
- Shows you the proposed change and asks `y/n` before modifying anything
- Adds a single Stop hook that runs the Goldeneye binary
- Does **not** use sudo, does **not** read or modify anything else

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/danfrieber/goldeneye/main/uninstall.sh | bash
```

Removes the hook from `settings.json` and deletes the binary from `~/.claude/scripts/`. Your settings backup is left in place.

## Configure

Override defaults via environment variables in the hook command (edit `~/.claude/settings.json` directly):

| Variable | Default | Values |
| --- | --- | --- |
| `GOLDENEYE_COLOR` | `red` | `red`, `green`, `blue`, `gold`, `purple`, `white`, or hex like `#ff6600` |
| `GOLDENEYE_DURATION` | `0.7` | seconds (clamped 0.05–5.0) |
| `GOLDENEYE_OPACITY` | `0.45` | 0.05–1.0 |

Example — gold color, 1.2s fade, 60% opacity:

```json
{
  "type": "command",
  "command": "GOLDENEYE_COLOR=gold GOLDENEYE_DURATION=1.2 GOLDENEYE_OPACITY=0.6 ~/.claude/scripts/goldeneye",
  "async": true
}
```

## Build from source

If you don't want to run the installer or prefer to compile it yourself:

```bash
swiftc goldeneye.swift -o goldeneye
mv goldeneye ~/.claude/scripts/
```

Then add this to the `Stop` hooks array in `~/.claude/settings.json`:

```json
{
  "type": "command",
  "command": "~/.claude/scripts/goldeneye",
  "async": true
}
```

Requires Xcode Command Line Tools (`xcode-select --install`).

## How it works

On every Claude Code turn completion, the Stop hook launches the Goldeneye binary. Goldeneye creates a borderless, full-screen, click-through window on every attached display at the screen-saver window level, sets it to 45% opacity in your chosen color, and fades it to 0 over 0.7s before exiting.

- **Multi-monitor aware** — iterates every attached display
- **Click-through** — `ignoresMouseEvents`, so the flash never blocks your input
- **No permissions required** — doesn't need Screen Recording, Accessibility, or any other macOS permission
- **No file I/O, no network** — the binary only draws windows and exits

## Safety note

The default red flash is brief (~700ms, once per Claude turn) and far below the 3 Hz threshold associated with photosensitive seizures. If you're photosensitive, you can still lower the opacity, switch to a softer color, or skip installing.

## License

MIT. See [LICENSE](LICENSE).
