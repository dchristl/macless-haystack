# Macless Haystack application

The Flutter application provides the Android, Linux and web clients for
Macless Haystack. It imports generated accessory keys, requests encrypted
reports from a configured Macless Haystack endpoint and decrypts them locally.

## Development

This project is written in [Dart](https://dart.dev/) with
[Flutter](https://flutter.dev/).

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Android SDK / Android Studio for Android builds
- A Linux desktop toolchain for Linux builds
- An optional IDE plugin such as
  [VS Code](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter)

Run `flutter doctor` and resolve any reported errors before continuing.

### Getting started

Install dependencies from this directory:

```bash
flutter pub get
```

The endpoint URL is configured at runtime in the application settings. For a
local endpoint, the default is `http://localhost:6176`; for a remote endpoint,
use its HTTPS URL and configure the optional endpoint credentials.

Run a supported device or emulator and start the debug version:

```bash
flutter run
```

Keys can be generated or imported from the running application.

### Project structure

- `lib/`: UI, preferences, endpoint requests, decryption and storage
- `android/`, `linux/`, `web/`: platform-specific Flutter projects
- `test/`: unit and widget tests
- `assets/`: application icons and other bundled assets

The feature-oriented source layout separates accessories, Find My report
handling, location state, history, preferences, deployment instructions,
item import/export and the dashboard. `main.dart` initializes providers and
presents the root `MaterialApp`; `Provider` supplies the shared
`AccessoryRegistry`, `LocationModel` and `UserPreferences` instances.

Persistent accessory and history data is stored with
`flutter_secure_storage`. The Find My report flow fetches encrypted reports
from the endpoint, derives and caches private keys, decrypts reports locally
and merges valid coordinates into accessory history.

### Building

The project currently supports Android, Linux and web targets. iOS is not
configured in this repository.

Run the test suite:

```bash
flutter test
```

Build a distributable artifact:

```bash
flutter build apk
flutter build linux
flutter build web
```

For a web deployment below a sub-path, pass a base href with leading and
trailing slashes:

```bash
flutter build web --base-href "/macless-haystack/"
```

Build artifacts are written below `build/`. The CI workflow also publishes the
Android APK, web artifact and firmware artifacts for releases.
