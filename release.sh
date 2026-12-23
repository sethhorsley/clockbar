#!/bin/sh
# Usage: ./release.sh 0.2.0
# Builds ClockBar.app, uploads it as a GitHub release (zip for Homebrew, dmg for manual
# installs) and points the cask at it.
set -e
cd "$(dirname "$0")"
VERSION=${1:?usage: ./release.sh VERSION}
VERSION=$VERSION ./build.sh
rm -f ClockBar.zip ClockBar.dmg
ditto -c -k --keepParent ClockBar.app ClockBar.zip
./dmg.sh ClockBar.app
gh release create "v$VERSION" ClockBar.zip ClockBar.dmg --title "ClockBar $VERSION" --notes "Download ClockBar.dmg and drag ClockBar to Applications, or install with Homebrew:

    brew tap sethhorsley/clockbar https://github.com/sethhorsley/clockbar
    brew install --cask clockbar"
SHA=$(shasum -a 256 ClockBar.zip | cut -d' ' -f1)
sed -i '' -e "s/^  version \".*\"/  version \"$VERSION\"/" -e "s/^  sha256 \".*\"/  sha256 \"$SHA\"/" Casks/clockbar.rb
echo "Released v$VERSION. Commit and push Casks/clockbar.rb."
