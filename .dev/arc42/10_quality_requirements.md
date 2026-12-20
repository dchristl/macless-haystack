# 10. Quality Requirements

## 10.1 Quality tree

```mermaid
mindmap
  root((Macless-Haystack))
    Datenschutz
      Keys local
      Limited history
      Endpoint does not expose tokens
    Operability
      Docker
      Healthcheck
      Persistent volume
    Portability
      Android
      Linux
      Web
      ESP32
      nRF5x
    Maintainability
    Separate components
    Provider
    CI artifacts
    Usability
    Import/export
    Map view
    Status messages
```

## 10.2 Scenarios

| Quality | Scenario | Expected result |
| --- | --- | --- |
| Privacy | A client retrieves reports | Only hashed IDs leave the client; payloads are decrypted locally |
| Availability | The container restarts | Configuration and registration remain in the persistent volume |
| Fault tolerance | Apple responds with HTTP 401 | The client shows an authentication error instead of a success list |
| Portability | CI builds a release | APK, Web and firmware artifacts are generated reproducibly |
| Maintainability | The endpoint URL changes | The change is made through settings instead of code |
| Data quality | A report contains invalid coordinates | The report is not added to history |

## 10.3 Measurement and verification points

- Flutter tests are located under `macless_haystack/test/`.
- CI runs `flutter test` before the Android build.
- Docker uses a recurring healthcheck against `/health`.
- Firmware builds run in CI for the supported target environments; board
  compatibility remains an operational verification.
