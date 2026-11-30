<img src="assets/icon.svg" width="64" height="64" alt="">

# Prochain Train

A Flutter app for SNCFT suburban trains around Tunis and in the Sahel: when the next train comes to
the station nearest to you, where each train is on the line, and alerts for the trains you follow.

Mini-project for the Flutter course. It uses Firebase (Cloud Firestore, FirebaseAuth with
email/password and Google Sign-In, Cloud Messaging), and the app is available in French, English
and Arabic.

> **Status:** project skeleton only. The development environment and the default Flutter app are
> set up; the features are still to be built.

## Getting started

The whole toolchain comes from [`flake.nix`](flake.nix): Flutter, JDK 17, the Android SDK (platform,
build tools, NDK, emulator, Google Play system image) and the Firebase CLI. You don't need Android
Studio or a separate Flutter install.

### Requirements

- [Nix](https://nixos.org/download/) with flakes enabled (`experimental-features = nix-command flakes`).
- About 10 GB of free disk space for the Android SDK, Gradle's cache and the emulator.
- macOS (Apple Silicon or Intel) or Linux.

### First run

```bash
nix develop            # shell with flutter, adb, java and firebase (first time: a few GB to download)
flutter pub get
nix run .#emulator     # in a second terminal: starts the Android emulator
flutter run            # builds the app and installs it on the emulator
```

Inside `nix develop` you can check the setup with `flutter doctor`. The Chrome, Xcode and Android
Studio lines can be ignored; only the Flutter and Android toolchain lines matter.

### The emulator

`nix run .#emulator` starts a Pixel device running Android 16 with the Google Play image, which
Google Sign-In and push notifications need. It waits until the device has booted, then returns.

- **The device is kept between runs**, in `~/.android/avd/pixel_6.avd`, so a Google account added
  on it stays signed in.
- **To reset it** (or apply a changed setting from `flake.nix`), delete it and start it again:
  `rm -rf ~/.android/avd/pixel_6.avd ~/.android/avd/pixel_6.ini`.
- **A real phone** works too: enable USB debugging, plug it in, and `flutter run` will offer it.

### Firebase

The app uses the Firebase project **`prochain-train-tn`**
([console](https://console.firebase.google.com/project/prochain-train-tn/overview)). Its client
configuration is committed: `lib/firebase_options.dart` and `android/app/google-services.json`.
These identify the project and are not secrets; access is controlled by the Firestore rules.

| File | What it is |
| --- | --- |
| `firebase.json`, `.firebaserc` | Firebase CLI settings, with `prochain-train-tn` as the default project |
| `firestore.rules` | Firestore security rules. Locked (no client access) until the data model is written |

Deploy the rules after changing them with `firebase deploy --only firestore:rules`. To use the
CLI, log in once per machine with `firebase login`; your Google account needs access to the
project.

To regenerate the client configuration, for example after enabling a sign-in method:

```bash
dart pub global activate flutterfire_cli    # once per machine
flutterfire configure --project=prochain-train-tn --platforms=android \
  --android-package-name=tn.prochaintrain.prochain_train --yes
```

Google Sign-In only works with a debug key that is registered in the project, and each
developer's machine has its own. To register yours, run this inside `nix develop`:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA1
firebase apps:android:sha:create 1:149907961876:android:f266bf81ec4f7461598f01 <your SHA1>
```

## Common commands

| Command | What it does |
| --- | --- |
| `nix develop` | Opens the development shell |
| `nix run .#emulator` | Starts the Android emulator |
| `flutter run` | Runs the app on the emulator or a connected phone |
| `flutter analyze` | Static analysis (lints from `analysis_options.yaml`) |
| `flutter test` | Runs the tests in `test/` |
| `flutter build apk --debug` | Builds an APK in `build/app/outputs/flutter-apk/` |

## Project layout

```
flake.nix                 toolchain: Flutter, Android SDK, emulator, Firebase CLI
lib/
  main.dart               starts Firebase, opens the saved preferences, runs the app
  app.dart                MaterialApp: theme, language, router
  core/                   preferences, theme and language (Riverpod notifiers)
  router/app_router.dart  named routes; the four tabs are a nested StatefulShellRoute
  features/<screen>/      one folder per screen
  l10n/                   translations: app_fr.arb, app_en.arb, app_ar.arb
test/                     widget tests
android/                  Android project (Gradle)
firestore.rules           Firestore security rules
```

### Conventions

- **State:** Riverpod (`flutter_riverpod`) notifiers, without code generation.
- **Material:** Flutter 3.50 ships Material as the `material_ui` package. Import
  `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
- **Text:** every string shown on screen goes in the three `.arb` files. French (`app_fr.arb`) is
  the template, and the fallback when the device language isn't supported. `flutter run` and
  `flutter test` regenerate `lib/l10n/app_localizations*.dart`; run `flutter gen-l10n` to do it
  by hand.
- **Right to left:** use `EdgeInsetsDirectional` and `AlignmentDirectional` (start/end), not
  left/right, so Arabic screens mirror correctly.

## Updating the toolchain

`flake.lock` pins every tool, so the whole team gets the same versions. `nix flake update` moves
them to the latest nixpkgs.

The Android SDK lives in the read-only Nix store, so Gradle can't download a missing SDK part. If a
build fails with *"Failed to install the following SDK components"* or *"NDK not found"*, add that
version to `androidSdkArgs` in `flake.nix` and re-enter `nix develop`. The versions there follow
Flutter 3.50: compile SDK 36, NDK 28.2.13676358, build tools 35.0.0 and 36.0.0. Platforms 34 and
35 are there too, because plugins compile against their own level (`firebase_core` uses 34).

The shell holds only what building the app needs: about 2 GB from the Nix cache, plus the SDK
parts that come from Google. Flutter is limited to the Android target, and the shell's SDK has no
emulator or system images; `nix run .#emulator` fetches those separately, the first time it runs.

### "Error resolving plugin dev.flutter.flutter-plugin-loader"

After an update or a garbage collection, `flutter build` can fail with this error, pointing at
`~/.cache/flutter/nix-flutter-tools-gradle/<rev>/build.gradle.kts`. nixpkgs' Flutter keeps two
links to its Gradle plugin in that folder, and doesn't update them when Flutter moves to a new
store path. Delete the two links; the next build recreates them:

```bash
rm ~/.cache/flutter/nix-flutter-tools-gradle/*/build.gradle.kts ~/.cache/flutter/nix-flutter-tools-gradle/*/src
```

## Credits

- Timetables: SNCFT, winter 2026–2027 suburban timetables.
- Map and track data: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, ODbL.
