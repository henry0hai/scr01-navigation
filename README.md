# SCR01 Navigation

**Use Nova Launcher on your Samsung Galaxy 5G Mobile Wi-Fi without losing access
to Samsung's hotspot controls.**

SCR01 Nav adds a **Recents / Home / Back** navigation bar to the **Samsung SCR01
running Android 11 (SDK 30)**. No root or Google Play Services required.

This is the [official community distribution](https://github.com/henry0hai/scr01-navigation):
an APK and a standalone ADB installer. The application source code is private;
this is not an open-source application. The project is not affiliated with
Samsung, Google, or Nova Launcher. Only install APKs from a publisher you trust.

## Screenshots

Captured via ADB on the tested SCR01 running Android 11. The app interface is
currently in Vietnamese. Click an image to see it at full resolution.

| Nova Home | Recent-app switcher | Setup status |
| --- | --- | --- |
| [<img src="screenshots/nova-home.png" alt="Nova Launcher with the SCR01 Nav Recents, Home, and Back buttons" width="220">](screenshots/nova-home.png) | [<img src="screenshots/recent-apps.png" alt="Recent-app cards for Settings and Clock, with the Clear all button" width="220">](screenshots/recent-apps.png) | [<img src="screenshots/setup-status.png" alt="SCR01 Nav showing accessibility enabled, usage access granted, and Nova selected for Home" width="220">](screenshots/setup-status.png) |
| Home opens Nova; hold it to reach Samsung's controls. | Tap a card to switch apps, or swipe it upward to dismiss. | Check permissions and the launcher used by Home. |

## Why this exists

On the tested SCR01 firmware, the stock square button opens Samsung's launcher
even when Nova is the default Home app. SCR01 Nav overlays the stock navigation
bar and provides a direct route to Nova while keeping Samsung's controls available.

**It does not modify Samsung's firmware or disable Samsung packages.** If the
overlay is hidden or its service is disabled, the original button can still open
Samsung's launcher.

## Controls

| Control | Action |
| --- | --- |
| **Home** (center square) | Open Nova after installation. |
| **Hold Home** | Open Samsung's Wi-Fi, SIM, and hotspot control panel. |
| **Recents** | Switch apps by tapping a card; swipe a card upward to dismiss it. |
| **Clear all** | Dismiss eligible recent apps, including those beyond the 20 visible cards. |
| **Back** | Go back. Samsung's main panel may have no previous screen to return to. |

Recents uses app activity from the last **three days**, not a list of every running
process. Dismissing a card is **not a force-stop**; foreground services may continue
running. Opening an app again makes it eligible to appear in Recents again.

The app interface is currently in Vietnamese. Exact app labels are quoted below
where needed.

## Requirements

### Computer

- Install the official [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools)
  and make sure `adb` is on your `PATH`. Use a recent version supporting
  `--no-incremental`.
- Have **Bash**, **Make**, and either `sha256sum` or `shasum`.
  Make is optional if you use the Bash command below.
- No JDK, application source code, or full Android build SDK is needed.

The installer has been tested on **macOS**. Linux needs working USB permissions
and ADB access. Windows needs a Bash environment with working USB ADB access;
WSL USB forwarding requires separate setup. Linux and Windows have not been
validated by this project.

### SCR01

1. Use **SCR01 / Android 11 / Android owner user 0**. Other models and Android
   versions are rejected by the installer.
2. Enable **USB debugging** in Developer options using the steps appropriate
   for your firmware. The installer does not enable debugging, unlock the
   bootloader, or root the device.
3. Connect a USB data cable, unlock the screen, and accept **Allow USB debugging**.
4. **Install Nova Launcher first.** Choose the **Stable APK** from
   [Nova's official download page](https://novalauncher.com/beta/).
   Nova is not included in this bundle; avoid repackaged APKs from unknown sources.

Check the connection:

```bash
adb devices
```

If Nova is not already installed, download its APK and run:

```bash
adb -s YOUR_SERIAL install --no-incremental "/path/to/NovaLauncher.apk"
```

Replace `YOUR_SERIAL` with the serial from `adb devices` and use the actual APK
path. A "Nova Settings" icon alone does not mean Samsung's navigation bar has been
replaced; the installation step below configures Home and the overlay.

## Download

Clone this public repository:

```bash
git clone https://github.com/henry0hai/scr01-navigation.git
cd scr01-navigation
```

Alternatively, use **Code > Download ZIP** on
[GitHub](https://github.com/henry0hai/scr01-navigation) and extract it.
Download the **complete bundle**, not just the APK. Keep these files together:

```text
README.md
Makefile
install.sh
scr01-nav.apk
SHA256SUMS
```

## Install

From a terminal **inside the downloaded folder**:

```bash
make check
make install
```

`make check` only runs preflight checks; it does not change the device.
If more than one Android device is connected, select the SCR01 explicitly:

```bash
make check ADB_SERIAL=YOUR_SERIAL
make install ADB_SERIAL=YOUR_SERIAL
```

Without Make, use Bash:

```bash
ADB_SERIAL=YOUR_SERIAL bash install.sh --check
ADB_SERIAL=YOUR_SERIAL bash install.sh
```

Avoid touching the screen during installation. The installer:

1. Verifies the APK's SHA-256 checksum, authorized ADB connection, model, Android
   version, owner user, and Nova availability.
2. Installs or updates SCR01 Nav with **non-incremental installation**.
3. Grants **Usage access** for the recent-app list.
4. Enables the **Thanh 3 nút SCR01** accessibility service, preserving other
   enabled accessibility services.
5. Sets Nova as the default Home, verifies permissions and the connected service,
   and confirms Nova is in the foreground.

It does **not** remove Nova or Samsung apps, change APN/Wi-Fi settings, reboot the
device, or install Google services. The stock bar may appear briefly during an
update. Firmware variants may behave differently; keep ADB available for recovery.

### Permissions, privacy, and updates

Accessibility is a sensitive permission. SCR01 Nav uses it to draw the navigation
overlay and perform Back; it does not request access to window contents.
Usage access reveals which apps were recently used. The app does not request
Internet permission. Grant these permissions only to an APK you trust.

The checksum detects incomplete or corrupted downloads; it **does not authenticate
the publisher**. Android also checks that an update's signing identity matches
the installed app.

The initial public APK uses the project's existing development signing key for
update compatibility. A different key cannot update it in place. Do not uninstall
the app just to bypass a signing error, because that deletes its app data.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| `adb: command not found` | Install Platform-Tools and add the directory containing `adb` to `PATH`. |
| `unauthorized` / `offline` | Unlock SCR01, approve USB debugging, check the cable, and reconnect. |
| Multiple devices | Set `ADB_SERIAL`; the installer will not guess which device to modify. |
| Nova is missing | Install Nova from its official source, then retry. |
| Unsupported model / SDK / user | Stop; this bundle supports only SCR01 on Android 11 under owner user 0. |
| Checksum mismatch | Download the APK and checksum again from the same revision of this repository. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | The signing key differs. Contact the maintainer; do not uninstall to bypass the error. |
| Permissions saved, but no navigation bar | Open Android Settings > Accessibility > Installed services > **Thanh 3 nút SCR01**. Check its state, then retry the installer if needed. |
| Recents asks for usage access | Open SCR01 Nav and select **Mở quyền Truy cập dữ liệu sử dụng**, or rerun the installer. |
| Stuck in Samsung's launcher | Open Nova with the command below, then check the accessibility service. |

```bash
adb -s YOUR_SERIAL shell am start -a android.intent.action.MAIN \
  -c android.intent.category.HOME -p com.teslacoilsw.launcher
```

You can rerun `make install`: it does not duplicate the accessibility service or
erase app data. If a later step fails, earlier steps may already have completed.
The installer reports the failure rather than claiming success or resetting the
device automatically.

## Disable or uninstall

- To disable only the bar, open Android Settings > Accessibility and turn off
  **Thanh 3 nút SCR01**.
- To restore Samsung Home and remove SCR01 Nav:

  ```bash
  adb -s YOUR_SERIAL shell cmd package set-home-activity --user 0 com.samsung.android.mhshome
  adb -s YOUR_SERIAL uninstall com.henryhai.scr01nav
  ```

  Uninstalling deletes SCR01 Nav's own data. It does not uninstall Nova or
  Samsung's apps.

## Google Play and alternative app stores

This installer does not require GMS. GMS was not present on the tested device,
and SCR01 was absent from the
[Google supported-devices list](https://storage.googleapis.com/play_public/supported_devices.html)
checked on **2026-12-05**. Sideloading Play Store does not add device certification
or supported system integration; see
[Google's Play Protect guidance](https://support.google.com/googleplay/answer/7165974?hl=en).

You may separately install [Aurora Store from F-Droid](https://f-droid.org/en/packages/com.aurora.store/)
to download apps without installing GMS. Aurora **does not replace Google Play
Services**: apps relying on Google sign-in, FCM, Maps, licensing, or Play Integrity
may still lack functionality. Prefer fewer background services on a Wi-Fi hotspot.

GMS installation and its effect on stability, battery use, or temperature have
not been tested by this project.

## Support

Report problems through [GitHub Issues](https://github.com/henry0hai/scr01-navigation/issues).
Include the firmware/Android version, computer OS, and exact error message.
Redact device serials and other personal information before sharing logs.
