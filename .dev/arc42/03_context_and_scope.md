# 3. Context and Scope

## 3.1 Business context

```mermaid
flowchart LR
    User[User] --> App[Flutter application]
    App --> Endpoint[Macless-Haystack endpoint]
    Endpoint --> Apple[Apple Find My network]
    Tracker[BLE tracker] --> Apple
    Generator[generate_keys.py] --> Tracker
    Generator --> App
```

### Systems and responsibilities

| Neighboring system | Interface | Responsibility |
| --- | --- | --- |
| User | UI, import file, settings | Configuration and operation |
| Tracker firmware | BLE advertisement | Encrypted Find My-compatible advertisements |
| Key generator | Files in `output/` | Private keys, device JSON and firmware keyfile |
| Apple Find My | Indirectly through endpoint | Accepting and providing reports |
| Endpoint | HTTP(S), JSON | Authenticated querying and report filtering |
| Map/geocoding services | Flutter plugins | Display and optional address resolution |

## 3.2 Technical context

The Flutter application sends a JSON object containing `ids` (hashed
advertisement keys) and `days` to the configured endpoint. The endpoint uses
this data to call Apple's `acsnservice/fetch` and returns a JSON result with
`results`. The application decodes and decrypts the payloads locally.

The client can use HTTP and HTTPS. Browser CORS rules are relevant for Web; the
endpoint currently sets `Access-Control-Allow-Origin: *`.

The exact payload semantics of the Apple service and the CoreADI implementation
are outside this repository's system context.
