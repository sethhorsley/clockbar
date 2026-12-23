#!/bin/sh
# Usage: ./dmg.sh path/to/ClockBar.app  ->  ClockBar.dmg with a drag-to-Applications window
set -e
APP=${1:?usage: ./dmg.sh path/to/ClockBar.app}
STAGE=$(mktemp -d)
ditto "$APP" "$STAGE/ClockBar.app"
ln -s /Applications "$STAGE/Applications"
rm -f ClockBar.dmg
diskutil image create from --format UDZO --volumeName ClockBar "$STAGE" ClockBar.dmg >/dev/null
rm -rf "$STAGE"
echo "Built ClockBar.dmg"
