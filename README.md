# Macless-Haystack

![last commit](https://img.shields.io/github/last-commit/dchristl/macless-haystack)
[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-Info-blue)](https://hub.docker.com/r/christld/macless-haystack)
[![Docker Pulls](https://img.shields.io/docker/pulls/christld/macless-haystack)](https://hub.docker.com/r/christld/macless-haystack)

Macless-Haystack helps you run a custom Apple Find My network. A real or
virtual Mac may be required during setup or registration, while the endpoint
can run independently afterward. The project combines an endpoint, frontend
applications and firmware for compatible tracking devices.

<img src="images/dashboard_web.png" width="500" />

## Choose your path

| I want to... | Start here |
| --- | --- |
| Run the server endpoint | [Endpoint setup](docs/endpoint.md) |
| Prepare and flash a tracker | [Firmware setup](docs/firmware.md) |
| Use the Android or web application | [Frontend setup](docs/frontend.md) |
| Solve a problem | [FAQ](FAQ.md) |

## Quick start

### 1. Prepare the endpoint

You need Docker and an Apple ID with two-factor authentication. On the first
start, the endpoint downloads and extracts the proprietary `CoreADI.x86_64`
library into the persistent Docker volume. See the [endpoint setup
guide](docs/endpoint.md) for details.

### 2. Generate device keys

Install Python and the required dependency:

```bash
python3 -m pip install cryptography
```

Download `generate_keys.py` from the [latest release][releases], then run:

```bash
python3 generate_keys.py
```

Keep `output/PREFIX_devices.json` for the application and copy
`output/PREFIX_keyfile` to the firmware directory. See the
[firmware setup guide](docs/firmware.md) for device-specific instructions.

### 3. Connect the application

Use the [web frontend](https://dchristl.github.io/macless-haystack/) or install
the Android APK from the [latest release][releases]. Configure the endpoint URL
in the application settings and import the generated device file.

## Documentation

- [Endpoint setup](docs/endpoint.md): Docker, CoreADI registration and
  authentication
- [Firmware setup](docs/firmware.md): key generation and ESP32/nRF5x devices
- [Frontend setup](docs/frontend.md): Android and web applications
- [FAQ](FAQ.md): troubleshooting and advanced topics

## Problems / Issues / Questions

Please check the [FAQ](FAQ.md) first. If it does not help, [open an issue][issues].

## Support the project

If you like this project and want to support its development, you can
[buy me a coffee](https://www.buymeacoffee.com/dchristl).

## Included projects

This project combines and adapts [OpenHaystack](https://github.com/seemoo-lab/openhaystack),
[FindMy](https://github.com/biemster/FindMy), [os-findmy-e](https://github.com/sacca97/os-findmy-e),
[Find you](https://github.com/positive-security/find-you), the
[OpenHaystack firmware alternative](https://github.com/acalatrava/openhaystack-firmware)
and [nrf5x-base](https://github.com/lab11/nrf5x-base).

## Screenshots

<details><summary>Android app</summary>

![History (Android)](images/history_mobile.png)
![Accessories](images/accessories_mobile.png)
![Settings](images/settings_mobile.png)

</details>

<details><summary>Website</summary>

![History (dark theme)](images/history_web.png)
![History (light theme)](images/history_web_light.png)
![Accessories](images/accessories_web.png)
![Settings](images/settings_web.png)

</details>

## Contributing

Pull requests are welcome. Please fork from `dev`. For major changes, open an
issue first to discuss the change.

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

## Disclaimer

This repository is for research purposes only. Use of this code is your
responsibility and at your own risk.

[releases]: https://github.com/dchristl/macless-haystack/releases/latest
[issues]: https://github.com/dchristl/macless-haystack/issues/new/choose
