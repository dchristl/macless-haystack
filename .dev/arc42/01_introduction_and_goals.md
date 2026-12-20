# 1. Introduction and Goals

## 1.1 Overview

Macless-Haystack enables users to operate their own trackers compatible with
the Apple Find My network. The repository combines:

- a Python HTTP endpoint for querying Find My reports,
- a Flutter application for Android, Linux and Web,
- firmware for ESP32- and nRF5x-based trackers,
- a generator for keys and import files,
- CI and release automation for Docker, Flutter and firmware artifacts.

## 1.2 Functional goals

1. Generate keys for one or more trackers and transfer them to firmware and
   the application.
2. Operate trackers using Find My-compatible BLE advertisements.
3. Retrieve encrypted location reports through a self-hosted endpoint.
4. Decrypt, validate, deduplicate and display reports locally in the Flutter
   application.
5. Manage, activate/deactivate, sort and import accessories.
6. Deploy the endpoint and frontend independently.

## 1.3 Stakeholders and concerns

| Stakeholder | Concern |
| --- | --- |
| Operator | Reproducible operation of the endpoint and frontend |
| User | Simple management of keys, accessories and locations |
| Firmware/hardware user | Safely flash supported boards |
| Developer | Separate, testable components and automated builds |
| Security-conscious user | Control private keys and endpoint access |

## 1.4 Primary quality goals

The priorities are:

1. **Privacy:** Private keys remain on the client; the endpoint forwards
   encrypted reports.
2. **Operability:** The endpoint, frontend and firmware can be versioned and
   delivered independently.
3. **Portability:** Flutter targets Android, Linux and Web, plus ESP32/nRF5x
   firmware.
4. **Traceability:** Versions, branch and build artifacts are combined in CI
   and partly exposed in the endpoint status.
