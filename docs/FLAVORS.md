# Per-company build flavors (AXILR-154)

AXIL-REP is white-label: each company gets its own store app with its own app id, name, icon, API address, Firebase project and Google Maps key. None of that is in git. Each company lives in a folder `flavors/<name>/` that the build reads; only the neutral sample `flavors/demo/` is committed, every other folder is git-ignored.

## Folder layout

```text
flavors/<name>/                 <name>: lowercase letters and digits, starts with a letter
  flavor.properties             Android: applicationId, appName, mapsApiKey
  dart_defines.json             App settings: API_BASE_URL, USE_MOCK_API, FIREBASE_*
  signing.properties            Android release key (optional; never committed)
  <keystore>.jks                The key file signing.properties points to (never committed)
  android/res/mipmap-*/ic_launcher.png   Launcher icon (optional; default icon otherwise)
  ios/Company.xcconfig          iOS: APP_BUNDLE_ID, APP_DISPLAY_NAME, MAPS_API_KEY
```

Start a company by copying `flavors/demo/` and filling in its values. Keep the real folder in the company's secure storage (password manager, CI secret files), not in git.

### flavor.properties

| Key | Example | Notes |
|---|---|---|
| applicationId | `com.example.rep` | Play Store id; cannot change after the first upload |
| appName | `Example Rep` | Launcher name; UTF-8, so an Arabic name works |
| mapsApiKey | | Android Maps key, restricted in Google Cloud to this applicationId and the signing certificate. Empty turns maps off |

### dart_defines.json

| Key | Notes |
|---|---|
| API_BASE_URL | The company's BE address, e.g. `https://api.example.com/` |
| USE_MOCK_API | `"true"` only for demos and development; refused in release builds |
| FIREBASE_PROJECT_ID, FIREBASE_MESSAGING_SENDER_ID, FIREBASE_API_KEY, FIREBASE_ANDROID_APP_ID, FIREBASE_IOS_APP_ID | From the company's Firebase project settings. All empty means no push; a partial set stops the app at launch (`FirebaseSettings`, `lib/core/config/firebase_settings.dart`) |

The app reads Firebase values from these settings instead of `google-services.json` / `GoogleService-Info.plist`, so no Firebase file is committed and no Gradle plugin is needed. Push registration itself is AXILR-121.

Firebase and Maps keys end up inside the app binary on every platform; they are client identifiers, not secrets, and must be protected by restricting them to the company's app ids in the Google Cloud / Firebase console. Real secrets (SMS credentials, server keys) belong to the BE only.

### signing.properties (Android release)

```properties
storeFile=upload-keystore.jks      # relative to flavors/<name>/
storePassword=...
keyAlias=upload
keyPassword=...
```

Without this file the release build is signed with the debug key: fine on a device, refused by Google Play.

### ios/Company.xcconfig

```text
APP_BUNDLE_ID = com.example.rep
APP_DISPLAY_NAME = Example Rep
MAPS_API_KEY =
```

## Android

Every folder with a `flavor.properties` becomes a Gradle product flavor of the same name (`android/app/build.gradle.kts`), so a build always names one. Release builds need JDK 21 (STACK.md; `flutter config --jdk-dir <jdk-21 path>`):

```bash
# Run or debug a company build
flutter run --flavor <name> --dart-define-from-file=flavors/<name>/dart_defines.json

# Sample flavor (mock BE, no Firebase, no Maps)
flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json

# Demo APK to install on a phone: mock BE and its demo data, fast like a
# release build, no corner ribbon (AXILR-180). Profile, because the app
# refuses USE_MOCK_API in release builds. Signed with the debug key.
flutter build apk --profile --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json

# Play Store bundle
flutter build appbundle --release --flavor <name> --dart-define-from-file=flavors/<name>/dart_defines.json
```

Output: `build/app/outputs/bundle/<name>Release/app-<name>-release.aab` for the store, `build/app/outputs/flutter-apk/app-<name>-<mode>.apk` for APKs.

Play Store first release: create the app in Play Console under the company's developer account, enrol in Play App Signing, upload the `.aab` signed with the upload key from `signing.properties`, then add the Play signing certificate's SHA-1 to the Maps key restriction.

## iOS (needs macOS)

Xcode schemes are not generated per company. Instead the selected company's settings are copied in before the build; `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` include `Company.xcconfig` when it exists (git-ignored) and fall back to neutral defaults:

```bash
cp flavors/<name>/ios/Company.xcconfig ios/Flutter/Company.xcconfig
flutter build ipa --release --dart-define-from-file=flavors/<name>/dart_defines.json
```

- The bundle id comes from `APP_BUNDLE_ID`, the home-screen name from `APP_DISPLAY_NAME` (Info.plist `CFBundleDisplayName`), the Maps key from `MAPS_API_KEY` (read by `AppDelegate.swift`).
- Per-company app icon: replace `ios/Runner/Assets.xcassets/AppIcon.appiconset` from the company folder before the build (not automated yet).
- Signing: select the company's team and provisioning profile in Xcode (or with `--export-options-plist`), then upload the `.ipa` from `build/ios/ipa/` with Transporter or Xcode. Register the bundle id in the company's Apple Developer account first.
- Do not use `--flavor` on iOS: it needs a scheme per company, which this setup avoids.

## Checklist for a new company
1. Copy `flavors/demo/` to `flavors/<name>/`; fill in `flavor.properties`, `dart_defines.json` (real API address, `USE_MOCK_API` `"false"`), `ios/Company.xcconfig`.
2. Create the Firebase project and the Android/iOS apps with the same ids; copy their values into `dart_defines.json`.
3. Create Maps keys restricted to the app ids; put them in `flavor.properties` and `Company.xcconfig`.
4. Create the Android upload key and `signing.properties`; set up iOS signing in the company's Apple account.
5. Add launcher icons.
6. Build, install and sign in against the company's BE before uploading to the stores.
