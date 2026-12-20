# EmeraldTok

An all-in-one TikTok customisation tweak for jailbroken iOS 14+ devices. Everything is driven from a
floating in-app editor inside TikTok (tap the Emerald gear, or shake the device) and mirrored in a
Settings.app preference pane.

## Features

**Fonts**
- Override UIKit fonts app-wide with 21 built-in iOS font families (Avenir Next, Futura, Menlo,
  Chalkboard SE, Marker Felt, Noteworthy, Snell Roundhand, Zapfino, Times New Roman, and more).
- Bold-face swap per family, and a global text-size scale (0.80×–1.30×).
- Hooks `UIFont` class methods (`systemFontOfSize:`, `systemFontOfSize:weight:`,
  `boldSystemFontOfSize:`, `italicSystemFontOfSize:`, `monospacedSystemFontOfSize:weight:`) and
  `-fontWithSize:`.

**Colours and theme**
- Accent colour (presets + custom hex) applied as window tint, control tint and editor accent.
- Brand remap: replaces TikTok's pink `#FE2C55` and cyan `#25F4EE` `UIColor` initialisers
  (`colorWithRed:green:blue:alpha:`, `colorWithDisplayP3Red:…`) with your accent colour.
- Interface style override: System / Dark / Light per window.
- Custom tab bar: background colour, tint colour, translucent switch, item colours.
- Custom navigation bar: background colour and tint colour.

**Tabs and UI filters**
- Hide individual tabs by position (tabs 1–5) or hide the entire tab bar.
- Text-based element hiding: any `UILabel` or `UIButton` whose text contains a configured token
  (default `Sponsored`, `Promoted`; add `Shop`, `LIVE`, `Upgrade`, …) is hidden as soon as it is
  populated.

**Playback**
- Playback speed override (0.50×–2.50×) via `AVPlayer` `setRate:`.
- Loop videos (`AVPlayerItemDidPlayToEndTimeNotification` → seek to zero → play).
- Force mute (`setMuted:` / `setVolume:`).

**Region and system**
- Region spoofing (`NSLocale` `currentLocale`, `autoupdatingCurrentLocale`, `countryCode`) with 29
  storefront selections.
- Keep screen awake (`idleTimerDisabled` forced while enabled).
- Disable haptic feedback (`UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`,
  `UISelectionFeedbackGenerator`).

**Editor**
- Draggable floating button (size 0.80×–1.40×, position persisted) that opens a full grouped
  settings panel inside TikTok.
- Shake gesture opens the editor as well.
- Optional Face ID / passcode lock in front of the editor (`LocalAuthentication`).
- Restart TikTok and reset-all actions.
- Settings.app pane (`EmeraldTok` in Settings) with quick toggles and an “Open full EmeraldTok
  editor” button.

## Layout

```
EmeraldTok/
├── Tweak.xm                  Logos hooks (fonts, colours, bars, tabs, filters, AVPlayer, locale…)
├── ETCommon.h/.m             cached prefs, defaults, colour/font/region tables
├── ETEditor.h/.m             in-app settings editor, picker and colour picker
├── ETMenuButton.h/.m         floating button window, editor presentation, Face ID gate
├── EmeraldTok.plist          MobileLoader filter (TikTok bundle IDs)
├── prefs/                    EmeraldTokPrefs.bundle (Settings.app pane)
├── layout/Library/PreferenceLoader/Preferences/EmeraldTok.plist
├── control, Makefile
└── .github/workflows/build.yml
```

## Build

Requires [Theos](https://theos.dev) with a recent iOS SDK and LLVM toolchain.

```bash
make package FINALPACKAGE=1                          # rootless (default)
make THEOS_PACKAGE_SCHEME= package FINALPACKAGE=1          # rootful
```

The GitHub Actions workflow builds both schemes on Ubuntu and uploads the `.deb` artifacts.

## Install

Copy the matching `.deb` to the device and install with `dpkg -i` (or `sileo`/`zebra`) then respring.
- **Rootless** (Dopamine, palera1n rootless): use the rootless package.
- **Rootful** (checkra1n, unc0ver, palera1n rootful): build/use the rootful package.

After installing, open TikTok — the Emerald gear appears near the bottom-right within a couple of
seconds. Drag it anywhere; tap it (or shake) to open the editor.

## Notes

- Changes to fonts, tab filtering, region and interface style are best applied by tapping **Restart
  TikTok** after editing. Colours, filters, playback speed/loop/mute, haptics and keep-awake take
  effect immediately.
- Tab hiding works on `UITabBarController`; if a TikTok version uses a fully custom tab bar the
  toggles will simply do nothing. Order is positional (tab 1 = first view controller).
- Cleared prefs live in the `com.emerald.emeraldtok` domain; “Reset all EmeraldTok settings” in the
  editor restores every default.
