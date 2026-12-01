<img src="assets/app_icon.svg" width="64" height="64" alt="">

# Prochain Train

A Flutter app for SNCFT suburban trains around Tunis and in the Sahel: when the next train comes to
the station nearest to you, where each train is on the line, and alerts for the trains you follow.

Mini-project for the Flutter course. It uses Firebase (Cloud Firestore, FirebaseAuth with
email/password and Google Sign-In, Cloud Messaging), and the app is available in French, English
and Arabic. [`docs/EXIGENCES.md`](docs/EXIGENCES.md) maps each requirement of the brief to the
screens and code that meet it.

## What it does

- **Home:** the station nearest you (or one you choose), and the next train in each direction with
  a countdown. Today's service (weekday, Saturday, Sunday) follows the calendar: on a public
  holiday, including the religious ones, trains run the Sunday timetable.
- **Live:** SNCFT's live train list shows delays and cancellations. Trains are matched to the
  timetable, so a delay reported at Hammam Lif moves the times of every later stop.
- **Map:** the lines on OpenStreetMap, with every running train where the timetable and its delay
  put it, moving every second. These positions are estimates: SNCFT doesn't publish GPS data.
- **Follow a train:** you get a notification right away, and a reminder 10 minutes before it
  leaves your station. Notifications open the train's screen.
- **Also:** station search and favourites, each station's departures by direction, the holiday
  calendar, a form to report a problem, a profile, light and dark themes, French, English and
  Arabic (right to left).

### Screens

| | Screen | Route |
| --- | --- | --- |
| 1 | Splash | `/splash` |
| 2 | Sign in | `/login` |
| 3 | Create an account | `/register` |
| 4 | Forgot password | `/forgot-password?email=` |
| 5 | Home (tab) | `/home` |
| 6 | Choose a station (returns the chosen station) | `/home/pick-station` |
| 7 | Stations (tab) | `/stations` |
| 8 | Station detail, a TabBar per direction | `/stations/:stationId` |
| 9 | Map (tab) | `/map?station=` |
| 10 | My trains (tab): followed trains and notifications, TabBar | `/my-trains` |
| 11 | Train detail | `/train/:trainId?station=` |
| 12 | Live trains (REST: http + FutureBuilder + ListView.builder) | `/live` |
| 13 | Public holidays | `/holidays` |
| 14 | Report a problem (form) | `/report` |
| 15 | Profile | `/profile` |
| 16 | Edit profile (form) | `/profile/edit` |
| 17 | Settings: theme and language | `/settings` |
| 18 | About: data sources and credits | `/about` |

### How it fits together

```
 Flutter app ──────────── FirebaseAuth (email/password, Google)
   │  timetable:  bundled file → Hive cache → Cloud Firestore (lines, stations, trains)
   │  user data:  Cloud Firestore (users, follows, notifications, reports)
   │  live:       SNCFT live list (http)        holidays: Google public calendar (http, Hive)
   │  map tiles:  OpenStreetMap
   │
   └── POST /follow ──► backend/ (Cloudflare Worker) ──► FCM ──► phone
                          └ cron every minute: reminders 10 min before departure
```

- **State:** Riverpod. **Navigation:** go_router with named routes; the four tabs are a nested
  `StatefulShellRoute`, each keeping its own stack.
- **Offline:** the timetable is bundled in the app and cached with Hive, so departures and the
  map work without a network. The holiday calendar is cached too.
- **Why a Worker:** sending a push needs a server holding the service account key, which must
  never be in the app. Cloud Functions would need the paid Blaze plan; a Worker is free.

## Getting started

The whole toolchain comes from [`flake.nix`](flake.nix): Flutter, JDK 21, the Android SDK (platform,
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
| `firestore.rules` | Security rules: the timetable is public and read-only; each user reaches only their own data |
| `firestore.indexes.json` | The index for the backend's reminder query |

Deploy them after changing them with `firebase deploy --only firestore`. To use the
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

### The timetable in Firestore

The timetable data lives in [`data/`](data/): the SNCFT timetables transcribed into CSV (see
[`data/README.upstream.md`](data/README.upstream.md)), the tracks from OpenStreetMap, and
[`data/station_names_ar.csv`](data/station_names_ar.csv) for the Arabic station names.
`tools/build_data.py` turns it into `data/seed.json` (for Firestore) and the files in
`assets/data/` (bundled in the app).

Only one Firebase account can write the timetable: a "timetable editor" whose UID is in
`firestore.rules`. `tools/seed_firestore.py` signs in as that account through the normal client
API, so the rules apply. To set it up once and upload:

```bash
python3 tools/seed_firestore.py --create-editor   # creates the account; prints its UID
# put the UID in firestore.rules (TIMETABLE_EDITOR_UID), then:
firebase deploy --only firestore:rules
python3 tools/seed_firestore.py                   # uploads the timetable
```

The editor's password is saved in `~/.config/prochain-train/editor.json`, outside the
repository. After changing the data: `python3 tools/build_data.py`, then the upload again. The app
picks up the new version by itself (the About screen shows which one it uses).

### Notification backend

[`backend/`](backend/) is a Cloudflare Worker (managed with the `cf` CLI). It needs the Firebase
service account key: in the Firebase console, *Project settings → Service accounts → Generate new
private key*. Keep the file out of the repository, then:

```bash
tools/deploy_backend.sh path/to/service-account.json
```

Build the app with the Worker's URL so it can ask for notifications:

```bash
flutter build apk --dart-define=NOTIFY_URL=https://prochain-train-notify.<subdomain>.workers.dev
```

Without `NOTIFY_URL`, following a train still works, and the app says the confirmation couldn't
be sent. Backend checks: `cd backend && npm install && npx tsc && npm test`.

### Local Firebase

For development and tests without touching the real project, the Firebase emulators run Auth and
Firestore on your machine:

```bash
nix run .#firebase-emulators                       # terminal 1: Auth on :9099, Firestore on :8080
python3 tools/seed_firestore.py --emulator         # loads the timetable
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

Accounts made then exist only in the emulator. The Android emulator reaches it at `10.0.2.2`.

## Common commands

| Command | What it does |
| --- | --- |
| `nix develop` | Opens the development shell |
| `nix run .#emulator` | Starts the Android emulator |
| `flutter run` | Runs the app on the emulator or a connected phone |
| `flutter analyze` | Static analysis (lints from `analysis_options.yaml`) |
| `flutter test` | Runs the tests in `test/` |
| `flutter build apk --debug` | Builds an APK in `build/app/outputs/flutter-apk/` |
| `nix run .#firebase-emulators` | Starts the local Firebase emulators |
| `python3 tools/build_data.py` | Rebuilds the timetable files from `data/` |

## Project layout

```
flake.nix                 toolchain: Flutter, Android SDK, emulator, Firebase CLI and emulators
lib/
  main.dart               starts Firebase, Hive and ads; runs the app
  app.dart                MaterialApp: theme, language, router; notifications setup
  core/                   auth, providers, notifications, ads, location, theme, language
  data/                   timetable model, live feed, holidays, repositories (Firestore, Hive)
  router/app_router.dart  named routes, nested tabs, sign-in redirects
  features/<screen>/      one folder per screen
  l10n/                   translations: app_fr.arb, app_en.arb, app_ar.arb
assets/                   bundled timetable and tracks, Lottie animation, app icon
data/                     timetable sources (CSV, OSM tracks, Arabic names)
backend/                  notification backend (Cloudflare Worker, TypeScript)
tools/                    build_data.py, seed_firestore.py, deploy_backend.sh
test/                     unit and widget tests, with fixtures
docs/EXIGENCES.md         the brief's requirements, and where each is met
firestore.rules           Firestore security rules (+ firestore.indexes.json)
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
Flutter 3.50: compile SDK 36, NDK 28.2.13676358, build tools 35.0.0 and 36.0.0. Platforms 34, 35
and 37.0 are there too, because plugins compile against their own level (`firebase_core` uses
34, `flutter_local_notifications` 37.0).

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

## Known limits

- **Estimated positions:** SNCFT publishes no GPS data. Positions come from the timetable, shifted
  by the delay the live list reports. The app says so on the map and on each train.
- **Live coverage:** SNCFT's live list covers the Erriadh line and the Sahel metro, not lines D
  and E; those show the timetable only, and say so. The list is sometimes unavailable, and only a
  few stations report passages, so delays update in steps.
- **Arabic station names:** from OpenStreetMap, plus a few by hand; "Les Orangers" keeps its
  French name.
- **The Android emulator's GPS** didn't take `adb emu geo fix` positions in testing. On the
  emulator, choose the station by hand, or use a real phone.

## Credits

- Timetables: SNCFT, winter 2026–2027 suburban timetables. Live data: SNCFT's train tracking.
- Public holidays: Google's public calendar of Tunisian holidays.
- Map and track data: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, ODbL.
- Ads: Google's test ad units only.
