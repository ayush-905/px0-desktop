#!/bin/bash
# Installs px0 Desktop. Run it from Terminal:
#
#   bash install.sh                 into /Applications (or ~/Applications when that can't be written)
#   bash install.sh --to FOLDER     into another folder
#   bash install.sh --no-start      copy only: leaves a running px0 Desktop alone and doesn't open the new one
#
# What it does, and nothing else:
#   1. quits a running px0 Desktop, so the copy can be replaced (it asks first if px0 has unsaved edits)
#   2. copies the "px0 Desktop.app" next to this script into the folder, replacing an older copy there
#   3. clears the "downloaded" flag on that copy. px0 Desktop is not notarised by Apple, so macOS would
#      otherwise refuse to open it
#   4. opens it
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$HERE/px0 Desktop.app"
FOLDER=""
START=1
while [ $# -gt 0 ]; do
  case "$1" in
    --to) [ $# -ge 2 ] || { echo "--to needs a folder" >&2; exit 2; }; FOLDER="$2"; shift 2 ;;
    --no-start) START=0; shift ;;
    *) echo "usage: bash install.sh [--to FOLDER] [--no-start]" >&2; exit 2 ;;
  esac
done

[ -d "$SOURCE" ] || { echo "px0 Desktop.app should be next to this script (unzip the whole folder first)." >&2; exit 1; }
MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
[ "$MAJOR" -ge 12 ] || { echo "px0 Desktop needs macOS 12 or later; this Mac has $(sw_vers -productVersion)." >&2; exit 1; }

if [ -z "$FOLDER" ]; then
  FOLDER="/Applications"
  [ -w "$FOLDER" ] || FOLDER="$HOME/Applications"
fi
mkdir -p "$FOLDER"
DEST="$FOLDER/px0 Desktop.app"

if [ "$START" = 1 ] && pgrep -xq px0-desktop; then
  # A normal quit, so px0 Desktop can ask about unsaved edits and stop its px0 processes.
  osascript -e 'tell application id "local.px0.desktop" to quit' >/dev/null 2>&1 || true
  for _ in $(seq 1 30); do pgrep -xq px0-desktop || break; sleep 0.5; done
  if pgrep -xq px0-desktop; then
    echo "px0 Desktop is still open. Quit it, then run this script again." >&2
    exit 1
  fi
fi
rm -rf "$DEST"
ditto "$SOURCE" "$DEST"
xattr -dr com.apple.quarantine "$DEST" 2>/dev/null || true

echo "Installed: $DEST"
if ! command -v px0 >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/px0" ] && [ ! -x /usr/local/bin/px0 ] && [ ! -x /opt/homebrew/bin/px0 ]; then
  echo "px0 itself isn't installed yet. Install it with:  curl -fsSL https://px0.ai/install.sh | sh"
fi
if [ "$START" = 1 ]; then
  open "$DEST"
fi
