#!/bin/sh
# Builds ClockBar.app (menu-bar only, no Dock icon).
set -e
cd "$(dirname "$0")"
swift build -c release
APP=ClockBar.app/Contents
rm -rf ClockBar.app && mkdir -p "$APP/MacOS" "$APP/Resources"
cp AppIcon.icns "$APP/Resources/"
cp .build/release/ClockBar "$APP/MacOS/"
cat > "$APP/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>ClockBar</string>
<key>CFBundleIdentifier</key><string>local.clockbar</string>
<key>CFBundleExecutable</key><string>ClockBar</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>LSUIElement</key><true/>
</dict></plist>
EOF
echo "Built ClockBar.app. Run: open ClockBar.app"
