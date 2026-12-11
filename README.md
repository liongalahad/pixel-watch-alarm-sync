# Clock Sync Patches

Google officially offers Google Clock alarm sync on Pixel Watch 2 and later when paired with a Pixel phone. This project enables the same Clock alarm sync path on a non-Pixel Android phone paired with a Pixel Watch. It is experimental and supports the exact builds below. [Google Pixel Watch alarm sync requirements](https://support.google.com/googlepixelwatch/answer/13532591?hl=en)

The patch enables the phone app's alarm-sync path and gives both patched apps the same package name and signing certificate. The watch patch supports opening Clock's existing full-screen alarm controls when Android permits the background launch. [Wear OS Data Layer identity requirements](https://developer.android.com/training/wearables/data/overview)

The tested combination was a Motorola Edge 70 Fusion and Pixel Watch 2 LTE. The phone build is Google Clock **9.3 (1033234942)**, version code **76133280**, with an **xxhdpi** split. The Wear OS build is **6.13.126.996309516**, version code **60422050**, and requires API 37. Other APK versions, density splits, phones, and watches are unverified.

The patched package is `dev.codex.clocklab`. It has its own alarms. Your existing alarms stay in the original Clock, and installing the patched package does not migrate them. Start with a test alarm before relying on the patched apps. Signatures must match across the phone base, phone split and watch APK. A fresh local build or the retired on-device setup app may use a different key from these release files.

## Download

From the same release, download `Clock-Phone.zip` and `Clock-Watch.apk`. The phone ZIP contains `Clock-Phone-Base.apk` and `Clock-Phone-XXHDPI.apk`. Keep the archive intact until you've verified its SHA-256 against `SHA256SUMS`, then extract both files. The watch APK is installed as one file.

## Install on the phone

Enable USB debugging and connect the phone to a trusted computer, or pair it with Android's [wireless debugging instructions](https://developer.android.com/tools/adb). Accept Android's authorization prompt on the phone.

```sh
adb devices -l
adb -s PHONE_SERIAL install-multiple -r Clock-Phone-Base.apk Clock-Phone-XXHDPI.apk
```

Replace `PHONE_SERIAL` with the phone's serial shown by ADB. Install both files in the same session. On the phone, an Android split-APK installer that accepts multiple local APKs can also submit both files in one session through its normal confirmation screen. That alternative has not been tested for this release.

## Install on the watch with ADB

1. On the watch, go to **Settings → System → About → Versions** and tap **Build number** repeatedly to enable Developer options.
2. Connect the computer and watch to the same Wi-Fi network. Under **Developer options**, enable **ADB debugging** and **Wireless debugging**. Choose **Pair new device** and leave that screen open while pairing.
3. Use the address and port on the pairing screen with `adb pair`, and enter the pairing code when prompted. Return to the main **Wireless debugging** screen and use its separate connection port with `adb connect`.
4. Identify the watch with `adb devices -l`, and install the watch APK.

```sh
adb pair WATCH_IP:PAIR_PORT
adb connect WATCH_IP:CONNECT_PORT
adb devices -l
adb -s WATCH_SERIAL install -r Clock-Watch.apk
```

## Install on the watch with Wear Installer 2

Wear Installer 2 runs on your phone and uses wireless ADB to install APKs on the watch. Place `Clock-Watch.apk` in the phone's Downloads folder. Follow the app's Wi-Fi and pairing setup, then choose **Custom APK → Clock-Watch.apk → Install**. Only the watch APK goes through this flow. [Wear Installer 2 guide](https://freepoc.org/wear-installer-2-help-page/)

## Enable and test sync

1. Open the patched Clock on both devices. Allow the watch notification prompt and open **Settings → Alarms → Alarm sync** in the patched phone Clock, then select your watch and confirm sync.
2. To enable automatic full-screen alarms on the tested watch, grant **display over other apps** to the patched Clock. The verified method was this watch-side ADB command. This permission allows an app to draw over other apps, so grant it only to a build you trust.

   ```sh
   adb -s WATCH_SERIAL shell cmd appops set --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW allow
   adb -s WATCH_SERIAL shell cmd appops get --user 0 dev.codex.clocklab SYSTEM_ALERT_WINDOW
   ```

   The verified method uses Android Platform Tools. Wear Installer 2 can install the APK, but its ability to grant this app-op has not been tested. [Android background activity launch rules](https://developer.android.com/guide/components/activities/secure-bal)

3. Set a new test alarm in the patched phone Clock. Check that it appears on the watch, opens the alarm screen when due, and that Stop works. Test Snooze in a separate run.
4. After testing, optionally disable the original Clock on either device using the steps below.

Turn off wireless debugging when you finish setup.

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

The phone preparation changes the eligibility supplier for this exact build and renames selected app identifiers. The Wear OS preparation renames matching identifiers and applies the alarm launch, playback, and dismissal changes. Source changes are in `scripts/` and `patches/`. The source tree contains no signing secrets, device logs, or Google Clock binaries. Google Clock and Pixel Watch are Google products. This is an independent patch project.

Locally rebuilt phone APKs omit the release's optional ART compiler profiles. Android can generate fresh profiles after installation. The release files retain the profiles from the device-tested build.
