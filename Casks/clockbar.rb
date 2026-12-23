cask "clockbar" do
  version "0.1.0"
  sha256 "47fabc45c84e13de6e70e2fbc301a18bcc20c28753afed6c666295ba517fbf58"

  url "https://github.com/sethhorsley/clockbar/releases/download/v#{version}/ClockBar.zip"
  name "ClockBar"
  desc "Menu bar clock with a configurable format and time zones"
  homepage "https://github.com/sethhorsley/clockbar"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "ClockBar.app"

  uninstall quit: "local.clockbar"

  zap trash: "~/Library/Preferences/local.clockbar.plist"

  caveats <<~EOS
    ClockBar is not notarized by Apple, so macOS blocks it the first time you open it.
    Open it once, then go to System Settings > Privacy & Security and click "Open Anyway".
  EOS
end
