# 2. Constraints

## 2.1 Technical constraints

- The frontend is a Flutter/Dart application (`macless_haystack/`) using
  Provider for state management.
- UI imports use `material_ui` in this project.
- Frontend persistence uses `flutter_secure_storage`,
  `flutter_settings_screens` and JSON serialization.
- Report decryption stays client-side and uses the `secp224r1` curve.
- Flutter Dart-WASM builds use a Rust WebAssembly crypto module for ECDH,
  SHA-256 key derivation and AES-GCM. JavaScript and unsupported-browser builds
  use the Pointy Castle implementation.
- Android/Linux native FFI is not part of this web-specific crypto integration.
- The endpoint is Python-based and runs as a Docker container.
- The endpoint API is a simple HTTP(S) service on port 6176 with `GET /`,
  `GET /health` and `POST /`.
- The current endpoint registration requires CoreADI; an optional legacy path
  uses `auth.json` and Anisette.
- Firmware keys are embedded as binary 28-byte values in a firmware image.

## 2.2 Organizational and legal constraints

- The project is licensed under AGPLv3.
- CoreADI is proprietary and is not distributed in this repository.
- According to the README, use is for research purposes and at the user's own
  risk.
- Apple Find My is an external service; availability, rate limits and report
  delivery are outside the system's control.

## 2.3 Operational constraints

- The endpoint requires persistent storage for configuration, authentication,
  CoreADI state and certificates.
- The Flutter application is delivered as an Android APK or Web build; the Web
  build is published through GitHub Pages.
- Firmware is board-specific; in particular, the nRF51 build is more thoroughly
  tested than the nRF52 build.

Sources: `README.md`, `docs/*.md`, `macless_haystack/pubspec.yaml`,
`endpoint/mh_config.py`, `endpoint/Dockerfile`,
`firmware/*/README.md`.
