# 5. Building Block View

## 5.1 Level 1: Overall system

```mermaid
flowchart TB
    Firmware[ESP32 / nRF5x firmware]
    Keys[generate_keys.py]
    Client[Flutter client]
    Endpoint[Python endpoint]
    Apple[Apple Find My service]

    Keys -->|keyfile| Firmware
    Keys -->|devices.json / private keys| Client
    Firmware -->|BLE advertisements| Apple
    Client -->|POST ids, days| Endpoint
    Endpoint -->|fetch| Apple
    Apple -->|encrypted reports| Endpoint
    Endpoint -->|JSON results| Client
```

## 5.2 Flutter client

| Building block | Responsibility |
| --- | --- |
| `lib/main.dart` | Initialization, Provider wiring and splash/dashboard selection |
| `accessory/` | Accessory model, registry, battery/icon display |
| `findMy/` | Key pairs, report retrieval, cryptographic decryption |
| `crypto_wasm/` | Rust WASM implementation of Find My crypto operations |
| `web/crypto_wasm_bridge.js` + `findMy/wasm_decryptor_web.dart` | Load the module and bridge Dart calls |
| `item_management/` | Accessory import, export and management |
| `dashboard/` and `map/` | Dashboard, map and history display |
| `preferences/` | Endpoint, authentication and runtime settings |
| `location/` | Device location and geocoding |
| `history/` | Time-based display of stored locations |

`AccessoryRegistry` coordinates persistence, report retrieval, decryption,
history merging and notifications to Provider consumers.

`DecryptReports` selects the Rust module for Dart-WASM builds. Other builds
retain the Pointy Castle implementation.

## 5.3 Endpoint

| Building block | Responsibility |
| --- | --- |
| `mh_endpoint.py` | HTTP server, CORS, Basic Auth, Apple query and response |
| `mh_config.py` | Reading `config.ini`, paths, port and credentials |
| `register/` | CoreADI and legacy authentication |
| Dockerfile | Runtime environment, sparse checkout, healthcheck and startup |

## 5.4 Firmware and generator

- `generate_keys.py` creates keys, device JSON, text output and a binary
  keyfile.
- `firmware/ESP32` implements BLE advertising for supported ESP32 boards.
- `firmware/nrf5x` contains builds and the patch/flash process for nRF51/nRF52.
