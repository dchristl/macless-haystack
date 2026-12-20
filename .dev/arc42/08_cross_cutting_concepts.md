# 8. Cross-Cutting Concepts

## 8.1 Cryptography and keys

Keys are processed using `secp224r1`. SHA-256 hashes of public or advertisement
key data are used as retrieval IDs. Private keys are stored in client secure
storage under the hash. Report decryption itself is performed in the client
using Pointy Castle.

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
