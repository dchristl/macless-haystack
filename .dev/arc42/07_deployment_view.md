# 7. Deployment View

## 7.1 Production-oriented topology

```mermaid
flowchart LR
    Tracker[Tracker<br/>ESP32 / nRF5x]
    Apple[Apple Find My network]
    Docker[Docker host<br/>Macless-Haystack endpoint]
    Pages[GitHub Pages<br/>Flutter Web]
    Android[Android device<br/>Flutter APK]
    Linux[Linux desktop<br/>Flutter app]

    Tracker -. BLE .-> Apple
    Docker -->|HTTPS / Apple API| Apple
    Pages -->|HTTPS JSON| Docker
    Android -->|HTTPS JSON| Docker
    Linux -->|HTTP(S) JSON| Docker
```

## 7.2 Nodes and artifacts

| Node | Artifacts / data |
| --- | --- |
| Docker host | Container, `config.ini`, CoreADI, auth file, certificates |
| Browser | Flutter Web app, local settings, secure storage adapter |
| Android device | APK, local accessory data, private keys |
| Linux desktop | Flutter Linux app, local accessory data, private keys |
| Tracker | Firmware and binary `PREFIX_keyfile` |
| CI | Docker images, APK, Web ZIP, ESP32/nRF5x binaries |

## 7.3 Deployment and environment variants

- The endpoint can be operated locally or remotely.
- HTTPS and endpoint Basic Authentication are intended for untrusted networks.
- The Web frontend is built with a configurable base href.
- Docker images are built for `linux/amd64` and `linux/arm64`.
- On `dev`, CI publishes a development image; on `main`, it publishes the main
  image and creates release artifacts.

## 7.4 Persistence locations

- Endpoint: Docker volume `mh_data` or mounted `endpoint/data`.
- Client: Secure storage for keys; settings and serialized data through the
  Flutter plugins in use.
- Tracker: Keys in the firmware/flash area.
