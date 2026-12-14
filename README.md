# Macless-Haystack

![last commit](https://img.shields.io/github/last-commit/dchristl/macless-haystack)
[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-Info-blue)](https://hub.docker.com/r/christld/macless-haystack)
[![Docker Pulls](https://img.shields.io/docker/pulls/christld/macless-haystack)](https://hub.docker.com/r/christld/macless-haystack)


This project tries to unify several projects for an easy-to-use and easy-to-setup custom Find My network. The goal is to run a Find My network without owning a real or virtual Mac. You also do not need to install the mail plug-in or OpenHaystack itself.

<img src="images/dashboard_web.png" width="500" />

## Table of Contents

- [Setup](#setup)
  - [Prerequisites](#prerequisites)
  - [Hardware setup](#hardware-setup)
  - [Server setup](#server-setup)
  - [Frontend setup](#frontend-setup)
- [Problems / Issues / Questions](#problems--issues--questions)
- [Support the project](#support-the-project)
- [Included projects and changes](#included-projects-and-changes)
- [Screenshots](#screenshots)

## Setup

In this section, you will find a step-by-step guide on how to set up your own Macless-Haystack network.

<details><summary>1. Prerequisites</summary>

## Prerequisites

### Endpoint

- [Docker Engine](https://docs.docker.com/engine/install/) for the
  container-based endpoint
- The x86_64 `CoreADI` library extracted from iTunes; installation steps are
  documented in the [FAQ](FAQ.md#how-do-i-install-coreadi)
- An Apple ID with two-factor authentication enabled
- Access to either SMS or a trusted Apple device for the first registration
- If no Apple device is available, [OSX-KVM](https://github.com/kholia/OSX-KVM)
  is an alternative for the registration

### Key generation

- [Python 3](https://www.python.org/) and [pip](https://pypi.org/project/pip/)
- The `cryptography` package:

  ```bash
  python3 -m pip install cryptography
  ```

---

</details>

<details><summary>2. Hardware setup</summary>

## Hardware setup

1. Head over to the [latest release](https://github.com/dchristl/macless-haystack/releases/latest) and download `generate_keys.py` and the firmware for your device (ESP32 or nRF5x).

2. Execute `python3 generate_keys.py` to generate the key material. Install
   its dependency first with `pip install cryptography`. Files are written to
   the `output/` directory; use `--prefix` to choose their prefix.

3. Keep `output/PREFIX_devices.json` for importing into the Android or web
   application. Copy `output/PREFIX_keyfile` next to the firmware and flash
   the device (see [ESP32 firmware instructions](firmware/ESP32/README.md) or
   [nRF5x firmware instructions](firmware/nrf5x/README.md)).

---

</details>

<details><summary>3. Server setup</summary>

## Server setup

1. Download and extract the proprietary `CoreADI.x86_64` library as described
   in the [FAQ](FAQ.md#how-do-i-install-coreadi). The persistent `mh_data`
   volume stores the configuration, CoreADI state and authentication files.

The container includes the os-findmy-e and FindMy runtime. No separate
Anisette container or real Mac is required for the integrated CoreADI
registration. During a new registration, the endpoint asks for the
second-factor method. Use a trusted Apple device or SMS. If no Apple device
is available, [OSX-KVM](https://github.com/kholia/OSX-KVM) is an alternative
for the registration.
Press Enter for `trusteddevice` (the default), or enter `sms` to try an SMS
code. SMS delivery often does not work reliably, but can still be tried
first if preferred. Existing legacy `auth.json` files additionally require
the optional Anisette setup described in the
[FAQ](FAQ.md#how-do-i-use-a-legacy-authjson).

Copy the extracted CoreADI library into the host directory of `mh_data`:

```bash
docker volume create mh_data
docker volume inspect mh_data
sudo cp /path/to/CoreADI.x86_64 \
  /var/lib/docker/volumes/mh_data/_data/CoreADI.x86_64
```

Start the Docker Hub container with:

```bash
docker run -it --restart unless-stopped --name macless-haystack \
  -p 6176:6176 \
  --volume mh_data:/app/endpoint/data \
  christld/macless-haystack
```

For a new volume, Docker initializes the default `config.ini` from the image.
The endpoint then asks for the Apple ID, password, second-factor method
(`trusteddevice` by default or `sms`) and initial 2FA code. SMS delivery
often does not work reliably, but can still be tried.
After successful registration, `auth_adi.json` is stored in the `mh_data`
volume.

To attach to an existing container interactively again, for example after
choosing the wrong second factor, stop it and start it with attached stdin:

```bash
docker stop macless-haystack
docker start -ai macless-haystack
```

If `auth_adi.json` was already created, remove it from the `mh_data` volume
before restarting to force a new registration:

```bash
sudo rm /var/lib/docker/volumes/mh_data/_data/auth_adi.json
docker start -ai macless-haystack
```

---

</details>

<details><summary>4. Frontend setup</summary>

## Frontend setup

You can use the frontend provided by GitHub or the Android application. A web
build is published as a release artifact for testing or custom deployments.
Self-hosting is not a supported deployment path; if you serve the web build
below a sub-path, configure Flutter's base path as described in the
[FAQ](FAQ.md#how-can-i-host-my-own-web-frontend).

- **Web:** Open the [GitHub Pages frontend](https://dchristl.github.io/macless-haystack/).
- **Android:** Install the APK from the latest release and import `PREFIX_devices.json`.
- **Remote endpoint:** Set the endpoint URL in the application settings. Use
  HTTPS and configure endpoint authentication when the endpoint is reachable
  from an untrusted network; see the [FAQ](FAQ.md).

The application stores only the most recent seven days of location history.

---

</details>

### Problems / Issues / Questions

If you have any problems, issues or questions, please check the [FAQ](FAQ.md) first. If this doesn't help you, create a new issue.

## Support the project

If you like this project and want to support its development, you can
[buy me a coffee](https://www.buymeacoffee.com/dchristl).

## Included projects and changes

This project combines and adapts the following projects (thanks to their
authors and contributors):

- The original [Openhaystack](https://github.com/seemoo-lab/openhaystack)
  - Stripped down to the mobile application (Android) and ESP32 firmware. ESP32 firmware combined with FindYou project and optimizations in power usage.
  - Android application
  - ESP32 firmware
- [Biemster's FindMy](https://github.com/biemster/FindMy)
  - Find My cryptography, report handling and key generation
  - Key export for ESP32 firmware and JSON import into the Android application
- [os-findmy-e](https://github.com/sacca97/os-findmy-e)
  - Linux-compatible CoreADI emulation used for the integrated endpoint
    registration flow
- [Positive security's Find you](https://github.com/positive-security/find-you)
  - ESP32 firmware customization for battery optimization
- [acalatrava's OpenHaystack-Fimware alternative](https://github.com/acalatrava/openhaystack-firmware)
  - NRF5x firmware customization for battery optimization
- [lab11's nrf5x-base](https://github.com/lab11/nrf5x-base)
  - NRF5x firmware build system and hardware support base

## Screenshots

<details><summary>Android App</summary>

### Android

![Dashboard](images/history_mobile.png)
![Dashboard](images/history_mobile_2.png)
![Dashboard](images/accessories_mobile.png)
![Dashboard](images/settings_mobile.png)

</details>

<details><summary>Website</summary>

### Web

![Dashboard](images/history_web.png)
![Dashboard](images/history_web_light.png)
![Dashboard](images/accessories_web.png)

</details>

## Contributing

Pull requests are welcome. Please fork from dev-branch. For major changes, please open an issue first to discuss what you would like to change.

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

## Disclaimer

This repository is for research purposes only, the use of this code is your responsibility.

I take NO responsibility and/or liability for how you choose to use any of the source code available here. By using any of the files available in this repository, you understand that you are AGREEING TO USE AT YOUR OWN RISK. Once again, ALL files available here are for EDUCATION and/or RESEARCH purposes ONLY.
