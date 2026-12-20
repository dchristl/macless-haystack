# 6. Runtime View

## 6.1 Client initialization

1. `main()` initializes Flutter, settings and date formatting.
2. `MultiProvider` creates `AccessoryRegistry`, `UserPreferences` and
   `LocationModel`.
3. `AppLayout` loads accessories and shows the splash screen meanwhile.
4. The dashboard is displayed after successful initialization.

## 6.2 Location retrieval and processing

```mermaid
sequenceDiagram
    participant U as User/UI
    participant R as AccessoryRegistry
    participant C as FindMyController
    participant E as Endpoint
    participant A as Apple Find My
    participant D as DecryptReports
    participant W as Rust crypto WASM
    participant S as Secure Storage

    U->>R: Refresh / automatic startup
    R->>S: Read private keys
    R->>C: computeResults(keyPairs, endpointUrl)
    C->>E: POST {ids, days}
    E->>A: Fetch reports
    A-->>E: Encrypted results
    E-->>C: JSON results
    C->>D: Decrypt report
    alt Dart-WASM build selected by Flutter
        D->>W: Private key + encrypted payload
        W->>W: ECDH, SHA-256 KDF, AES-GCM and tag validation
        W-->>D: Decrypted payload
    else JavaScript or non-WASM fallback
        D->>D: Pointy Castle ECDH, KDF and AES-GCM
    end
    D-->>C: Coordinates, time, accuracy, battery
    C-->>R: FindMyLocationReport list
    R->>R: Hash deduplication, validation, history
    R->>S: Store accessories and history
    R-->>U: Provider update / status message
```

The Rust module is initialized on the first WASM decryption and reused for
subsequent reports. Private keys and decrypted payloads remain in the browser;
only encrypted reports are returned by the endpoint. If Flutter selects its
JavaScript build because the browser cannot run the WASM renderer, decryption
uses the Pointy Castle path.

## 6.3 Error paths

- HTTP 401 is reported as an authentication error in the client.
- Other HTTP status codes and network errors are propagated as errors.
- Invalid report authentication tags or crypto-module failures reject the
  report instead of producing coordinates.
- The UI shows an error message when retrieval fails.
- Invalid coordinates are discarded when adding them to history.
- Reports that cannot be decrypted are not used as valid map positions.

## 6.4 Endpoint startup

The container starts `updateRepo` and then `mh_endpoint.py`. Depending on the
available authentication file, it uses CoreADI, the legacy Anisette path or a
new registration. A `/health` endpoint is called by the Docker healthcheck.
