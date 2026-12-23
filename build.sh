#!/bin/sh
# Builds ClockBar.app (Release, ad-hoc signed) for the GitHub release and Homebrew.
# The App Store build is appstore.sh. Needs Xcode. Usage: VERSION=0.2.0 ./build.sh
set -e
cd "$(dirname "$0")"
xcodebuild -project ClockBar.xcodeproj -scheme ClockBar -configuration Release -derivedDataPath .build -destination 'generic/platform=macOS' \
  ${VERSION:+MARKETING_VERSION=$VERSION} CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= \
  -quiet build
rm -rf ClockBar.app
ditto .build/Build/Products/Release/ClockBar.app ClockBar.app
echo "Built ClockBar.app"
