# ClockBar

A dumb, simple menu bar clock. It shows the date and time in the format you pick (`EEE d HH:mm` gives `Wed 23 14:00`) for the time zone you pick, and when you click it, the time in your other time zones. That's all it does.

## Why I made it

My Mac's time zone is set to the US, and I leave it that way. ChatGPT and some other apps restrict features by region, and the system time zone is one of the ways they check, so I don't change my location. I still wanted my menu bar to show my real local time, and the time in the other places I care about.

I was looking for a status bar clock that was only a clock and let me switch time zones. I tried Itsycal, Stats, Calendr and Clocker. They're good apps, but each one either didn't do multiple time zones or did a lot more than show the time. So I made this.

Use it alongside [Thaw](https://getthaw.app) to hide the system clock and use ClockBar instead (see [Hiding the system clock](#hiding-the-system-clock)).

## Install

Download `ClockBar.dmg` from the [latest release](https://github.com/sethhorsley/clockbar/releases/latest), open it and drag ClockBar to Applications.

Or with [Homebrew](https://brew.sh):

```sh
brew install --cask sethhorsley/tap/clockbar
```

The cask lives in [sethhorsley/homebrew-tap](https://github.com/sethhorsley/homebrew-tap). If Homebrew refuses an untrusted tap, run `brew trust --tap sethhorsley/tap` first.

Then open ClockBar from Applications. It needs macOS 14 or later (Apple Silicon or Intel).

ClockBar isn't notarized by Apple, so macOS blocks it the first time you open it. Open it once, then go to **System Settings › Privacy & Security** and click **Open Anyway**. You only need to do this once per install.

To update: `brew upgrade --cask clockbar`. To remove: `brew uninstall --cask clockbar` (add `--zap` to delete its settings too).

## Use

- **Click the clock** for the current time in each of your time zones. Clicking a time copies it.
- **Settings… (⌘,)** sets the menu bar format and adds or removes time zones. Type a city or `UTC` to add one.
- **Menu bar time zone:** in Settings, pick any of your time zones for the menu bar, so it can show a different time from your Mac's own time zone.
- The format is a [Unicode date pattern](https://www.unicode.org/reports/tr35/tr35-dates.html#Date_Field_Symbol_Table), for example:

  | Pattern | Shows |
  | --- | --- |
  | `EEE d HH:mm` | Wed 23 08:28 |
  | `h:mm a` | 8:28 AM |
  | `yyyy-MM-dd HH:mm:ss` | 2026-12-23 08:28:05 |

## Hiding the system clock

macOS doesn't let apps hide the built-in clock. Use a menu bar manager such as [Thaw](https://getthaw.app) or Bartender: put the system clock in its hidden section and leave ClockBar visible. ClockBar's menu bar item has a fixed name (`com.mrseth.clockbar.clock`), so those apps keep it where you put it.

## Build from source

```sh
./build.sh
open ClockBar.app
```

Needs Xcode. The Xcode project is generated from `project.yml` by [XcodeGen](https://github.com/yonaskolb/XcodeGen): run `xcodegen` after changing it. The icon is drawn into `Assets.xcassets` by `icon.swift`, the DMG window background by `dmg-background.swift`.

## Release

```sh
./release.sh 0.2.0
```

Builds the app, uploads `ClockBar.zip` (for Homebrew) and `ClockBar.dmg` (made by `dmg.sh`) as a GitHub release, and pushes the new version and checksum to `Casks/clockbar.rb` in [sethhorsley/homebrew-tap](https://github.com/sethhorsley/homebrew-tap).

## App Store

```sh
./appstore.sh 0.2.0
```

Archives the app, signs it for the App Store with Xcode's automatic signing and uploads it to App Store Connect. `EXPORT_ONLY=1` signs it into `.build/export` without uploading. The listing text is in `store/listing.md` and the privacy policy in `PRIVACY.md`.
