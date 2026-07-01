# Menu Time Zone Clock

A tiny macOS menu bar app that shows one selected time zone right next to the
system clock — without changing your system time zone.

The default menu bar title is Beijing time, shown as `BJ HH:mm`. Click it to
switch time zones, enter a custom one, or toggle seconds.

---

## Install (for most people)

You do **not** need Xcode or any developer tools for this path.

1. Download `MenuTimeZoneClock.app.zip` from the
   [latest release](https://github.com/Fiona2016/menu-timezone-clock/releases/latest).
2. Unzip it and drag **MenuTimeZoneClock.app** into `/Applications`.
3. The app is ad-hoc signed, so on first launch macOS Gatekeeper will block it.
   Clear the download quarantine once, from Terminal:

   ```zsh
   xattr -dr com.apple.quarantine /Applications/MenuTimeZoneClock.app
   ```

   (Alternatively: right-click the app → **Open** → **Open** in the dialog.)
4. Double-click the app. `BJ HH:mm` appears in your menu bar.

### Launch it automatically at login

- **Menu bar app already placed in `/Applications`:** open
  System Settings → General → Login Items → add MenuTimeZoneClock, **or**
- Register a Login-item LaunchAgent in one step by running the installer from a
  cloned source tree (see below).

### Position it next to the system clock

Hold **Command** and drag the `BJ HH:mm` item to the left of the macOS clock.
macOS controls menu bar ordering; the app keeps a stable position after you move
it once.

---

## Using it

Click the menu bar item to:

- switch between common time zones — Beijing, Los Angeles, New York, London,
  Tokyo, UTC (the active one is checkmarked)
- enter a **Custom Time Zone…** using an IANA identifier such as
  `Asia/Shanghai` or `Europe/Paris`
- toggle **Show Seconds** (`HH:mm` ↔ `HH:mm:ss`)
- quit the app

Your choice is remembered across restarts.

---

## Build from source (for developers)

Requires macOS 13+ and the Swift toolchain (Xcode or Command Line Tools).

```zsh
git clone git@github.com:Fiona2016/menu-timezone-clock.git
cd menu-timezone-clock

# Build the .app bundle → .build/release/MenuTimeZoneClock.app
./Scripts/build-app.sh

# Run it directly
open .build/release/MenuTimeZoneClock.app
```

Run the tests with:

```zsh
swift test
```

### One-command install with auto-launch

```zsh
./Scripts/install.sh
```

That builds the app, copies it to `/Applications/MenuTimeZoneClock.app`, and
registers a LaunchAgent (`local.codex.MenuTimeZoneClock`) so it starts when you
log in.

### Package a shareable zip

```zsh
./Scripts/package.sh
# → dist/MenuTimeZoneClock.app.zip
```

Attach that zip to a GitHub release for colleagues to download.

---

## Uninstall

```zsh
launchctl bootout "gui/$(id -u)/local.codex.MenuTimeZoneClock" 2>/dev/null
rm -f ~/Library/LaunchAgents/local.codex.MenuTimeZoneClock.plist
rm -rf /Applications/MenuTimeZoneClock.app
```

## License

[MIT](LICENSE)
