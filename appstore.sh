#!/bin/sh
# Archives ClockBar and sends it to App Store Connect, signed by Xcode for team 9Q5FSL46W6.
# Needs Xcode signed in to that team (Xcode > Settings > Accounts) and the app record
# for com.mrseth.clockbar created in App Store Connect.
# Usage: ./appstore.sh 0.2.0            upload
#        EXPORT_ONLY=1 ./appstore.sh 0.2.0   sign into .build/export, no upload
set -e
cd "$(dirname "$0")"
VERSION=${1:?usage: ./appstore.sh VERSION}
BUILD=$(date +%Y%m%d%H%M) # must grow with every upload
if [ -n "$EXPORT_ONLY" ]; then DEST=export; else DEST=upload; fi
ARCHIVE=.build/ClockBar.xcarchive
OPTIONS=.build/ExportOptions.plist
mkdir -p .build
rm -rf "$ARCHIVE" .build/export
xcodebuild -project ClockBar.xcodeproj -scheme ClockBar -configuration Release \
  -destination 'generic/platform=macOS' -archivePath "$ARCHIVE" -allowProvisioningUpdates \
  MARKETING_VERSION="$VERSION" CURRENT_PROJECT_VERSION="$BUILD" -quiet archive
cat > "$OPTIONS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>$DEST</string>
<key>teamID</key><string>9Q5FSL46W6</string>
<key>signingStyle</key><string>automatic</string>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OPTIONS" \
  -exportPath .build/export -allowProvisioningUpdates
echo "ClockBar $VERSION ($BUILD): $DEST done"
