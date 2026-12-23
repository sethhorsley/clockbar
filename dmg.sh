#!/bin/sh
# Usage: ./dmg.sh path/to/ClockBar.app  ->  ClockBar.dmg
# The window shows dmg-background.tiff with the app on the left and Applications on the right.
# Finder saves that layout into the image, so this needs Finder (and Automation permission).
set -e
APP=${1:?usage: ./dmg.sh path/to/ClockBar.app}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
mkdir -p "$TMP/src/.background"
ditto "$APP" "$TMP/src/ClockBar.app"
ln -s /Applications "$TMP/src/Applications"
cp "$HERE/dmg-background.tiff" "$TMP/src/.background/background.tiff"

# Finder finds the disk by name, so another mounted "ClockBar" would get the layout instead.
if [ -e /Volumes/ClockBar ]; then echo "Eject /Volumes/ClockBar first" >&2; exit 1; fi

# Writable copy first, so Finder can store the window layout in it.
diskutil image create from --format UDSB --volumeName ClockBar "$TMP/src" "$TMP/rw.sparsebundle" >/dev/null
diskutil image attach "$TMP/rw.sparsebundle" >/dev/null

# Icon spots must match the arrow in dmg-background.swift. Bounds are 600x400 plus the title bar.
osascript -e 'tell application "Finder" to activate' -e 'tell application "Finder" to open disk "ClockBar"'
sleep 1
# A tiling window manager would save its tile size instead of ours.
if command -v aerospace >/dev/null; then aerospace layout floating; fi
osascript <<'EOF'
tell application "Finder"
    tell disk "ClockBar"
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set pathbar visible of container window to false
        set bounds of container window to {200, 120, 800, 548}
        set opts to icon view options of container window
        set arrangement of opts to not arranged
        set icon size of opts to 128
        set text size of opts to 13
        set background picture of opts to file ".background:background.tiff"
        set position of item "ClockBar.app" of container window to {150, 190}
        set position of item "Applications" of container window to {450, 190}
        update without registering applications
        delay 1
        close
    end tell
end tell
EOF

rm -rf /Volumes/ClockBar/.fseventsd
sync
diskutil eject /Volumes/ClockBar >/dev/null
rm -f ClockBar.dmg
diskutil image create from --format UDZO "$TMP/rw.sparsebundle" ClockBar.dmg >/dev/null 2>&1
rm -rf "$TMP"
echo "Built ClockBar.dmg"
