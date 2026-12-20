# 8. Cross-Cutting Concepts

## 8.1 Cryptography and keys

Keys use `secp224r1`. SHA-256 hashes of public or advertisement key data are
used as retrieval IDs. Private keys are stored in client secure storage under
the hash.

Report decryption remains entirely client-side. In a Dart-WASM build,
`DecryptReports` passes the private key and normalized report payload through
the Dart/JavaScript bridge to the separately loaded Rust WASM module. The
module performs secp224r1 ECDH, derives the AES key and nonce with the
SHA-256-based counter KDF, then decrypts and authenticates the AES-GCM payload.
The plaintext is returned to Dart for coordinate and status decoding. The
module is initialized lazily and reused. JavaScript and unsupported-browser
builds perform the same operation with Pointy Castle instead.

Neither the private key nor decrypted coordinates are sent to the endpoint.
Both implementations reject an invalid GCM authentication tag.

## 8.2 Data model and lifecycle

An accessory contains metadata, a primary key hash, optional additional keys,
the last position, battery status and history. Reports are deduplicated using
payload hashes. History is limited to seven days; invalid coordinates are not
stored.

## 8.3 State management

The Flutter application uses `ChangeNotifier` and Provider. `AccessoryRegistry`
reports loading and data changes; `UserPreferences` and `LocationModel`
encapsulate their own state.

## 8.4 Communication

The client-endpoint interface uses JSON over POST. Optional HTTP Basic
Authentication is built from the username and password. The endpoint filters
Apple results by the requested time window and sorts them descending.

## 8.5 Configuration

Endpoint configuration is provided through `data/config.ini`; defaults are port
6176 and bind address `0.0.0.0`. The frontend URL and credentials are set at
runtime in the settings. Build-specific version data is injected through Dart
defines in CI.

## 8.6 Observability and operations

Python and Dart components log through logger implementations. The endpoint
provides status information through `GET /` and a machine-readable
`GET /health`. The status does not expose credentials or tokens.

## 8.7 Platform abstraction

The client uses Flutter plugins for secure storage, files, location, geocoding,
maps and downloads. Web and non-Web HTTP paths are separated in
`ReportsFetcher`, keeping platform-specific behavior at a defined boundary.
