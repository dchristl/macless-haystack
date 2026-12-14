# Frontend setup

You can use the web frontend or the Android application. Both connect to the
endpoint and use the generated device file.

## Web

Open the [GitHub Pages frontend](https://dchristl.github.io/macless-haystack/).
A web build is also published as a release artifact for testing or custom
deployments.

Self-hosting is not a supported deployment path. If you serve the web build
below a sub-path, see the [FAQ](../FAQ.md#how-can-i-host-my-own-web-frontend).

## Android

Install the APK from the [latest release](https://github.com/dchristl/macless-haystack/releases/latest).
Import the generated `PREFIX_devices.json` file and configure the endpoint URL
in the application settings.

## Endpoint connection

Use HTTPS and configure endpoint authentication when the endpoint is reachable
from an untrusted network. The application stores only the most recent seven
days of location history.
