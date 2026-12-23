cask "clockbar" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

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
