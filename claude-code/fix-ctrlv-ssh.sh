#!/usr/bin/env bash
# Fix "No image found in clipboard. You're SSH'd; try scp?" when pressing Ctrl+V
# in Claude Code over SSH (Windows -> Linux).
#   - keybindings.json: "ctrl+v": "chat:imagePaste"  ->  "ctrl+v": null
#   - settings.json:    removes "tui": "fullscreen"
# Backs up both files first, validates the JSON, and restores the backup if anything breaks.
#
# Usage: ./fix-ctrlv-ssh.sh [--dry-run | --undo]
# Run it as the user who runs Claude Code (not root). Then quit and restart claude.
# Issue: https://github.com/anthropics/claude-code/issues/98469
# Guide: https://forum.vpsstorages.com/viewtopic.php?t=158
set -euo pipefail

DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
KB="$DIR/keybindings.json"
ST="$DIR/settings.json"
TAG=".before-ctrlv-fix"
MODE="${1:-fix}"

say() { printf '%s\n' "$*"; }
valid_json() { python3 -m json.tool "$1" >/dev/null 2>&1; }

command -v python3 >/dev/null || { say "python3 is required (used to edit and validate JSON)."; exit 1; }
[ "$(id -u)" -eq 0 ] && say "Warning: running as root, so this changes root's Claude Code settings in $DIR."

case "$MODE" in
  --undo)
    for f in "$KB" "$ST"; do
      b=$(ls -1t "$f$TAG"-* 2>/dev/null | head -1 || true)
      if [ -n "$b" ]; then cp -p "$b" "$f"; say "restored $f from $b"; else say "no backup for $f, left as is"; fi
    done
    say "Done. Quit and restart claude."
    exit 0 ;;
  --dry-run|fix) ;;
  *) say "Usage: $0 [--dry-run | --undo]"; exit 2 ;;
esac

kb_fix=0; st_fix=0
if [ -f "$KB" ] && grep -Eq '"ctrl\+v"[[:space:]]*:[[:space:]]*"chat:imagePaste"' "$KB"; then kb_fix=1; fi
if [ -f "$ST" ] && ! valid_json "$ST"; then say "ERROR: $ST is not valid JSON, fix it by hand first."; exit 1; fi
if [ -f "$ST" ] && python3 - "$ST" <<'PY'
import json, sys
sys.exit(0 if json.load(open(sys.argv[1])).get("tui") == "fullscreen" else 1)
PY
then st_fix=1; fi

say "Config dir: $DIR"
say "keybindings.json: $([ $kb_fix = 1 ] && echo 'ctrl+v -> chat:imagePaste found, will set to null' || echo 'nothing to change')"
say "settings.json:    $([ $st_fix = 1 ] && echo '"tui": "fullscreen" found, will remove' || echo 'nothing to change')"

if [ $kb_fix = 0 ] && [ $st_fix = 0 ]; then
  say "Nothing to do. For text paste over SSH use Ctrl+Shift+V, Shift+Insert or right-click."
  exit 0
fi
[ "$MODE" = "--dry-run" ] && { say "Dry run: no files changed."; exit 0; }

ts=$(date +%Y%m%d-%H%M%S)
if [ $kb_fix = 1 ]; then
  cp -p "$KB" "$KB$TAG-$ts"
  perl -0pi -e 's/"ctrl\+v"(\s*):(\s*)"chat:imagePaste"/"ctrl+v"$1:$2null/g' "$KB"
  if valid_json "$KB"; then say "fixed $KB (backup $KB$TAG-$ts)"
  else cp -p "$KB$TAG-$ts" "$KB"; say "ERROR: $KB became invalid JSON, backup restored"; exit 1; fi
fi
if [ $st_fix = 1 ]; then
  cp -p "$ST" "$ST$TAG-$ts"
  python3 - "$ST" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p)); d.pop("tui", None)
open(p, "w").write(json.dumps(d, indent=2) + "\n")
PY
  if valid_json "$ST"; then say "fixed $ST (backup $ST$TAG-$ts)"
  else cp -p "$ST$TAG-$ts" "$ST"; say "ERROR: $ST became invalid JSON, backup restored"; exit 1; fi
fi

say ""
say "Done. Now: quit Claude Code completely, start it again, and run 'claude doctor' if you like."
say "Paste text over SSH with Ctrl+Shift+V, Shift+Insert or right-click. Undo: $0 --undo"
