#!/bin/sh
# Usage: ./release.sh 0.2.0
# Builds ClockBar.app, uploads it as a GitHub release (zip for Homebrew, dmg for manual
# installs) and points the cask in sethhorsley/homebrew-tap at it.
set -e
cd "$(dirname "$0")"
VERSION=${1:?usage: ./release.sh VERSION}
VERSION=$VERSION ./build.sh
rm -f ClockBar.zip ClockBar.dmg
ditto -c -k --keepParent ClockBar.app ClockBar.zip
./dmg.sh ClockBar.app
gh release create "v$VERSION" ClockBar.zip ClockBar.dmg --title "ClockBar $VERSION" --notes "Download ClockBar.dmg and drag ClockBar to Applications, or install with Homebrew:

    brew install --cask sethhorsley/tap/clockbar"

SHA=$(shasum -a 256 ClockBar.zip | cut -d' ' -f1)
TAP=$(mktemp -d)
git clone -q git@github.com:sethhorsley/homebrew-tap.git "$TAP"
sed -i '' -e "s/^  version \".*\"/  version \"$VERSION\"/" -e "s/^  sha256 \".*\"/  sha256 \"$SHA\"/" "$TAP/Casks/clockbar.rb"
git -C "$TAP" commit -qam "clockbar $VERSION"
git -C "$TAP" push -q origin main
rm -rf "$TAP"
echo "Released v$VERSION and updated sethhorsley/tap/clockbar."
