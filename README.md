# Google Clock – Pixel Watch Alarm Sync (No Pixel Phone Required)

Enable Google Clock's built-in alarm synchronisation between a non-Pixel Android phone and a Google Pixel Watch.

Google officially offers this feature on Pixel Watch 2 and later when paired with a compatible Pixel phone. This independent project patches the original Google Clock phone and Wear OS apps to enable the same alarm-sync path on non-Pixel phones, without root or a separate alarm synchronisation service.

**Experimental release:** tested on a Motorola Edge 70 Fusion and Pixel Watch 2 LTE. Other devices and app versions are not yet verified. Test alarms thoroughly before relying on them.

[Google's official alarm sync requirements](https://support.google.com/googlepixelwatch/answer/13532591?hl=en)

## Features

- Built-in Google Clock alarm sync on a non-Pixel Android phone.
- Original Google Clock interface on both devices.
- Watch alarm notifications and optional full-screen watch alarm controls.
- No root required; installation uses Android's normal APK installation mechanisms and ADB.
- Patched Clock can coexist with the original Clock on both devices.

The patched apps use the package name `dev.codex.clocklab` and share a signing certificate so they can communicate through the [Wear OS Data Layer](https://developer.android.com/training/wearables/data/overview).

**Important:** the patched Clock has its own alarm data. Existing alarms remain in the original app and are not migrated automatically.

## Compatibility

| Device or software | Status |
| --- | --- |
| Motorola Edge 70 Fusion + Pixel Watch 2 LTE | Tested combination |
| Other Motorola phones, Samsung Galaxy and other Android phones | Not yet verified |
| Pixel Watch 3 and later | Not yet verified |
| Other Wear OS watches | Not yet verified |

The current release targets these exact Google Clock builds:

| Component | Version | Version code | Requirements |
| --- | --- | --- | --- |
| Android phone | 9.3 (1033234942) | 76133280 | xxhdpi split |
| Wear OS watch | 6.13.126.996309516 | 60422050 | API 37 |

Other APK versions, screen-density splits and device combinations are unverified. An incompatible APK may fail to install or work correctly.

## Downloads

Download both components from the **same release**.

| File | Purpose |
| --- | --- |
| [Clock-Phone.zip](https://github.com/liongalahad/clock-sync-patches/releases/download/v0.1.1/Clock-Phone.zip) | Android phone (base APK + xxhdpi split APK) |
| [Clock-Watch.apk](https://github.com/liongalahad/clock-sync-patches/releases/download/v0.1.1/Clock-Watch.apk) | Pixel Watch |
| [SHA256SUMS](https://github.com/liongalahad/clock-sync-patches/releases/download/v0.1.1/SHA256SUMS) | Download integrity checks |

[All releases](https://github.com/liongalahad/clock-sync-patches/releases) · Current documented release: v0.1.1

Already using v0.1.0? Install the new watch APK over your existing patched watch app to keep its alarms. Both releases use the same signing certificate. The phone ZIP is identical, so you can keep the phone app installed.

Verify the SHA-256 checksums before extracting the phone ZIP. For example, on Linux use `sha256sum -c SHA256SUMS` with both downloads in the same directory; on Windows use `Get-FileHash -Algorithm SHA256` on each downloaded file and compare the results with SHA256SUMS.

Extract the ZIP to obtain `Clock-Phone-Base.apk` and `Clock-Phone-XXHDPI.apk`. Both must be installed together. The watch APK is installed separately.

All three APK components must use the same signing certificate. A local build or the retired on-device installer may use a different key; do not mix components.

## Quick installation guide

| Step | Using your phone | Using a computer (verified setup) |
| --- | --- | --- |
| Install patched phone Clock | Split-APK installer (not yet tested for this release) | ADB |
| Install patched watch Clock | Wear Installer 2 | ADB |
| Enable alarm sync | Clock settings | Clock settings |
| Enable automatic full-screen watch controls | Separate watch-side ADB access required by the verified method | ADB |
| Disable original Clock (optional) | Android settings, if available | ADB |

A fully phone-only setup, including the full-screen permission, has not yet been verified. The computer-based setup below is the verified method.

### Option A – Install using your phone

1. Extract the phone ZIP.
2. Use an Android split-APK installer that supports multiple local APKs. Select both phone APKs in one installation session and accept Android's installation prompt. This installation method has not been tested for this release.
3. Put `Clock-Watch.apk` in your phone's Downloads folder.
4. Install Wear Installer 2 on the phone. Follow its Wi-Fi and wireless debugging pairing setup, then choose **Custom APK → Clock-Watch.apk → Install**. Only the watch APK goes through this flow.
5. Continue to [Enable and test sync](#enable-and-test-sync). The full-screen permission still needs separate watch-side ADB access unless another method is verified.

[Wear Installer 2 guide](https://freepoc.org/wear-installer-2-help-page/)

### Option B – Install using a computer

Install [Android SDK Platform Tools](https://developer.android.com/tools/releases/platform-tools) and open a terminal in the folder containing the APKs.

#### Install on the phone

Enable USB debugging and connect the phone to a trusted computer, or use [Android wireless debugging](https://developer.android.com/tools/adb). Accept Android's authorization prompt.

```sh
adb devices -l
adb -s PHONE_SERIAL install-multiple -r Clock-Phone-Base.apk Clock-Phone-XXHDPI.apk
```

Replace `PHONE_SERIAL` with the actual phone serial shown by ADB. Install both files in the same session.

#### Install on the watch

1. On the watch, go to **Settings → System → About → Versions** and tap **Build number** repeatedly to enable Developer options.
2. Connect the computer and watch to the same Wi-Fi network. Under **Developer options**, enable **ADB debugging** and **Wireless debugging**.
3. Choose **Pair new device** and leave that screen open. Use its address, pairing port and pairing code with `adb pair`.
4. Return to the main **Wireless debugging** screen. Use its separate connection port with `adb connect`.
5. Identify the watch with `adb devices -l` and install the watch APK.

```sh
adb pair WATCH_IP:PAIR_PORT
adb connect WATCH_IP:CONNECT_PORT
adb devices -l
adb -s WATCH_SERIAL install -r Clock-Watch.apk
```

Replace all placeholders with the values shown on your devices. The pairing port and connection port are usually different.

## Enable and test sync

1. Open the patched Alarm app on the watch. Starting with v0.1.1, it asks once when notification access is missing. Tap **Allow** in the Android dialog to enable Clock notifications. If you dismiss or decline the prompt, or use the v0.1.0 watch APK, enable notifications for the patched Alarm app in the watch's app notification settings.
2. In the patched phone Clock, open **Settings → Alarms → Alarm sync**, select your watch and confirm sync.
3. If you want the full-screen alarm controls to open automatically, follow the optional permission instructions below.
4. Create a new test alarm on the patched phone Clock. Verify that it appears on the watch and rings. At alarm time, check the controls in the notification or on the full-screen alarm screen, depending on your setup. Verify Stop and Snooze in separate tests.
5. Before disabling the original app, recreate any essential alarms and verify the replacement. Also test alarm editing, deletion, and dismissal from each device if you rely on those behaviours.

### Optional full-screen alarm controls

The watch uses its alarm notification and playback when **display over other apps** is off. Turning that access on lets the patched Clock also request the automatic full-screen alarm activity. On the tested watch, use watch-side ADB:

```sh
adb -s WATCH_SERIAL shell cmd appops set --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW allow
adb -s WATCH_SERIAL shell cmd appops get --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW
```

This permission allows an app to draw over other apps. Grant it only to a build you trust. Wear Installer 2 can install the APK, but its ability to grant this app-op has not been tested. Android's background activity launch rules may still affect full-screen behaviour.

To turn off automatic full-screen launch and keep the notification controls, run:

```sh
adb -s WATCH_SERIAL shell cmd appops set --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW ignore
adb -s WATCH_SERIAL shell cmd appops get --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW
```

[Android background activity launch rules](https://developer.android.com/guide/components/activities/secure-bal)

Turn off wireless debugging (and USB/ADB debugging if no longer needed) after setup.

## Disable or restore the original Clock

The original and patched Clocks have separate alarms. **Disabling an original Clock stops its alarms on that device**, but does not uninstall it or erase its data. First recreate any alarms you need in the patched Clock and test them. Disable each original separately; disabling one does not affect the other.

On the phone, try **Settings → Apps → See all apps → Clock → Disable**. Select the original Clock, not the patched copy; labels may be identical. On the watch, check **Settings → Apps & notifications → App info → System apps → Clock → Disable**. Menu names vary, and the watch's Disable control may be unavailable or greyed out.

Alternatively, connect both devices using the ADB setup above. Use `adb devices -l` to identify each device and substitute its actual serial; wireless serials and addresses can change:

```sh
adb devices -l
adb -s PHONE_SERIAL shell pm disable-user --user 0 com.google.android.deskclock
adb -s WATCH_SERIAL shell pm disable-user --user 0 com.google.android.deskclock
```

To restore either original Clock:

```sh
adb -s PHONE_SERIAL shell pm enable --user 0 com.google.android.deskclock
adb -s WATCH_SERIAL shell pm enable --user 0 com.google.android.deskclock
```

The watch clone's overlay access is separate from disabling the stock app. To revert that access when you no longer need it:

```sh
adb -s WATCH_SERIAL shell cmd appops set --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW default
```

You can then remove the patched Clock in Android's app settings. Uninstalling it deletes its separate alarms. If a release fails to install because an existing patched copy uses another key, Android requires removal of that copy before installing the replacement. Check which alarms are stored there before removing it.

## Troubleshooting

| Problem | Checks |
| --- | --- |
| Alarm sync setting is missing | Make sure you are opening the patched Clock (`dev.codex.clocklab`), not the original. Verify the supported APK build. |
| Watch does not appear in Clock | Confirm the watch is paired and connected, the patched app is installed on both devices, and all APK components share the same signing certificate. |
| Watch alarm rings but does not open full-screen | Check notification permissions, the watch-side overlay app-op, and Android background launch restrictions. |
| Phone APK installation fails | Install both APKs together. Check the required density split and whether an existing patched copy has a different signing key. |
| Watch APK installation fails | Check watch API level, available storage, ADB connection and signing-key compatibility. |
| Both apps ring | Check for duplicate alarms in the original and patched apps. |
| Existing alarms are missing | The original and patched Clock have separate data. Recreate alarms manually. |
| A Play Store update is available | It updates the original Clock, not this independently signed patched package. Obtain compatible patched updates separately. |

For signing-key conflicts, uninstalling the old patched copy may be required before installing a new one. This deletes its alarm data; record and test replacement alarms first.

## Known limitations and updates

- Only the exact device combination and APK builds listed above have been tested.
- Alarm data is not migrated from the original Clock.
- Full-screen controls depend on the watch permission and Android's background activity launch restrictions.
- Complete two-way coverage of every alarm operation and behaviour across disconnections, reboots and other devices is not yet documented.
- The phone-only installation path is not verified end to end.
- Patched builds do not receive standard Google Play updates. Future upstream Google Clock builds may require new patches; no update schedule or universal compatibility is promised.
- Treat this as experimental software, not a guaranteed replacement for critical alarms. Keep a backup alarm until you are satisfied with reliability.

## Build from source

Use Python 3, JDK 21, Apktool 3.0.3, and Android SDK Build Tools 37.0.0. The build script checks the exact three stock APK hashes before decoding and applying the source patches. Supply original APKs from your own devices or known original distributions. On your own paired devices, use `adb -s SERIAL shell pm path com.google.android.deskclock` to obtain installed paths and `adb -s SERIAL pull REMOTE_PATH LOCAL_FILE` to copy them. Ensure the phone copy contains both the original base and the xxhdpi split.

Set the paths to your Apktool JAR, SDK Build Tools and signing key. The JDK’s `keytool` and Android APK Signer support a locally generated key. Keep the same key for all three outputs and for updates to those installations. `CLOCK_KEY_PASSWORD_FILE` is optional and, when configured, should be a private local file. [Android app signing](https://developer.android.com/studio/publish/app-signing)

```sh
export APKTOOL_JAR=/path/to/apktool_3.0.3.jar
export ANDROID_BUILD_TOOLS=/path/to/android-sdk/build-tools/37.0.0
export CLOCK_KEYSTORE=/path/to/private/clock-release.p12
export CLOCK_KEY_ALIAS=clock-release
./scripts/build.sh phone-base.apk phone-xxhdpi.apk watch-base.apk out
```

The phone preparation changes the eligibility supplier for this exact build and renames selected app identifiers. The Wear OS preparation renames matching identifiers and applies the alarm launch, playback, dismissal and notification request changes. Source changes are in `scripts/` and `patches/`.

The source tree contains no signing secrets, device logs or Google Clock binaries.

Locally rebuilt phone APKs omit the release's optional ART compiler profiles. Android can generate fresh profiles after installation. The release files retain the profiles from the device-tested build.

## Contributing and compatibility reports

Report reproducible bugs or successful device combinations through [GitHub Issues](https://github.com/liongalahad/clock-sync-patches/issues). Include:

- Phone model and Android version.
- Watch model and Wear OS version.
- Patched release and installation method.
- Which alarm operations worked (create, edit, delete, ring, full-screen, Stop, Snooze).
- Whether the overlay app-op was granted, and clear reproduction steps for failures.

Remove personal information, identifiers and sensitive data from logs before sharing.

## Privacy, security and disclaimer

This is an independent, unofficial patch project, not affiliated with or endorsed by Google. Google Clock, Pixel Watch and Wear OS are Google products. The project uses the original apps' built-in sync path rather than a separate alarm-sync service. No independent privacy or security audit is claimed; the original apps retain their underlying functionality and users should review the patch source and permissions.

The repository contains patch source and build scripts. The Google Clock APKs and original app code remain proprietary to their respective rights holders. No licence to redistribute Google's proprietary software is granted by this project. Review applicable redistribution rights before publishing or redistributing modified APKs. A separate licence for the original patch code has not yet been specified.

