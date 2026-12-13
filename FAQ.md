# Frequently asked questions

#### Where and what data is stored on the host?

During the installation, the endpoint data is stored in the mounted data
directory (or in a Docker volume if one is used). For a named `mh_data`
volume, the default location is normally
`/var/lib/docker/volumes/mh_data/_data`; you can check the actual location
with:

```bash
docker inspect macless-haystack | grep mh_data
```

Check out the *Source*-key. The folder is typically protected and can only be accessed and modified by the root user.

In the folder you'll find the configuration (`config.ini`), the CoreADI
library (`CoreADI.x86_64`), the persistent CoreADI state and, after
registration, `auth_adi.json`. An existing `auth.json` is retained for legacy
compatibility. The self-signed certificate used for SSL is also located here.

#### How can I see the logs?

You can check out the logs with:

```bash
docker logs -f macless-haystack
```

To restart the container in interactive mode, for example to repeat a failed
registration or choose a different second factor:

```bash
docker stop macless-haystack
docker start -ai macless-haystack
```

If `auth_adi.json` already exists, remove it first to force a new
registration:

```bash
sudo rm /var/lib/docker/volumes/mh_data/_data/auth_adi.json
docker start -ai macless-haystack
```

#### How do I install CoreADI?

Download the iTunes 12.8.3 for macOS installer from
[Apple](https://support.apple.com/kb/DL1977). On Linux, install 7-Zip and
`cpio`, then extract the installer:

```bash
sudo apt-get install p7zip-full cpio
mkdir -p /tmp/itunes
7z x /path/to/iTunes12.8.3.dmg -o/tmp/itunes
```

The CoreADI library is inside `Install iTunes.pkg`. Extract its payload and
then the cpio archive:

```bash
mkdir -p /tmp/coreadi-pkg /tmp/coreadi-payload
7z e '/tmp/itunes/iTunes/Install iTunes.pkg' \
  'CoreADI.pkg/Payload' -o/tmp/coreadi-pkg
7z e /tmp/coreadi-pkg/Payload -o/tmp/coreadi-payload
mkdir -p /tmp/coreadi
(cd /tmp/coreadi && cpio -idmu < /tmp/coreadi-payload/Payload~)
```

The extracted library is located at:

```text
/tmp/coreadi/System/Library/PrivateFrameworks/CoreADI.framework/Versions/A/CoreADI
```

Verify that it is a `Mach-O 64-bit x86_64` shared library. Copy it into the
`mh_data` volume as `CoreADI.x86_64` before the first start. The os-findmy-e
and FindMy runtimes are already included in the Docker image.

#### How do I use a legacy `auth.json`?

The legacy authentication path is optional and is only needed when an existing
`auth.json` should be reused. Start the Windows-backed Anisette server on the
same Docker network:

```bash
docker run -d --restart unless-stopped --name anisette \
  -p 6969:6969 \
  --mount source=anisette-rs-data,target=/data \
  --network mh-network \
  ghcr.io/fdkevin0/anisette-server-rs:latest \
  --backend windows
```

Set `anisette_url=http://anisette:6969` in `config.ini`. New CoreADI
registrations do not use Anisette.

#### What is `config.ini` used for?

This file is stored in the `mh_data` volume and controls the endpoint. The
most commonly used settings are:

- `anisette_url`: only used for existing legacy `auth.json` files
- The second-factor method is selected interactively during new CoreADI
  registrations: `sms` is the default, and `trusteddevice` uses a trusted
  device
- `port`: endpoint port, normally `6176`
- `binding_address`: listening address, normally `0.0.0.0`
- `endpoint_user` and `endpoint_pass`: optional HTTP Basic Authentication
- `cert` and `priv_key`: optional TLS certificate and private-key filenames

Do not commit Apple credentials, authentication tokens or private keys.

#### Can I use a fixed Bluetooth MAC address?

No, not with the standard Macless-Haystack firmware. The Bluetooth address is
derived from the advertisement key, and the firmware changes the advertised
key over time. This is intentional: it avoids tying a permanently visible
Bluetooth address to the device.

Generating a key for an arbitrary fixed MAC address is not supported. If an
existing application requires a stable address for direct Bluetooth
connections, it needs a separate firmware implementation and may no longer be
compatible with the privacy behavior or payload format expected by Find My.

#### How do I flash and debug a device?

Use the firmware instructions for the target board:
[ESP32](firmware/ESP32/README.md) or
[nRF5x](firmware/nrf5x/README.md). The nRF5x instructions cover patching the
binary and flashing it with OpenOCD; the ESP32 instructions cover flashing all
three required images with esptool.

After flashing, serial output such as `advertising has started` confirms that
the firmware is running. A BLE scanner can confirm that the device is
advertising, but it cannot confirm that Apple has received a report. Apple
devices do not report every advertisement immediately; test in an area with
other iPhones and import the `PREFIX_devices.json` generated together with
the keyfile.

#### Why are no reports returned after flashing?

An empty result with HTTP 200 means that Apple did not return a report for the
requested key and time range. It is not necessarily a firmware failure.
Confirm that the imported accessory came from the same key-generation run,
that the device is advertising, and that the request is refreshed after the
device has been near other Apple devices.

The ESP32 firmware advertises for a short period every 60 seconds and rotates
to the next key after 30 minutes. This gives Apple changing advertisements,
but it cannot force a nearby iPhone to upload a report. Location and detection
times therefore update only when Apple receives and returns a report; keeping
the tag beside one specific iPhone does not guarantee regular updates. There is
no firmware setting that can force consistent positioning through that same
phone; moving the tag through areas with more participating Apple devices is
the only practical way to improve coverage.

#### Why does the map still show no points after fetching reports?

The map displays only active accessories with at least one successfully
decrypted and valid location. Reports with invalid coordinates, reports that
are still encrypted, and inactive accessories are not rendered as markers.
The fetched count also includes reports that may later be filtered or
deduplicated. Select the accessory in the list to center the map on its last
known location.

#### Why is the number of fetched reports different from the history?

The fetched count is the number of reports returned by Apple. History stores
only newly decrypted, valid reports, removes duplicate hashes, rejects
coordinates outside the valid range, and retains only the configured history
window. These filters mean that the two numbers are not expected to match.

#### Why is battery information missing?

Battery information is available only when the firmware encodes a supported
battery-status flag in the report. The app cannot derive a battery level from
an advertisement that does not contain that status. In particular, firmware
variants for some nRF5x boards may advertise correctly without reporting
battery data.

#### Error during registration/ problems with registration

If the Anisette check fails with `HTTP 500`, verify the Anisette endpoint
before troubleshooting the Apple account:

```bash
curl -fsS http://127.0.0.1:6969/
```

It must return JSON and HTTP 200. Recreate older Android-backed Anisette
containers with the recommended Windows-backed server:

```bash
docker stop anisette
docker rename anisette anisette-v3-old
docker run -d --restart unless-stopped --name anisette \
  -p 6969:6969 \
  --mount source=anisette-rs-data,target=/data \
  --network mh-network \
  ghcr.io/fdkevin0/anisette-server-rs:latest \
  --backend windows
```

The old container and its volume are not needed after the new server returns
HTTP 200 and can be removed once the setup has been verified.

`auth_adi.json` is written only after the Apple login and device registration
complete successfully. If Apple rejects the CoreADI registration, no
`auth_adi.json` is created.

Apple may also accept the login but return only an `mmeAuthToken` instead of
the `searchPartyToken` required by Find My. In that case the credentials and
2FA succeeded, but the current Anisette identity cannot obtain a Find My
token. The integrated CoreADI path runs Apple's macOS CoreADI under Unicorn on
Linux and does not require a real Mac or OSX-KVM. It includes the pinned
[os-findmy-e](https://github.com/sacca97/os-findmy-e) component under
`endpoint/external/os-findmy-e`, as well as the pinned
[FindMy](https://github.com/biemster/FindMy) library. It still requires the
proprietary CoreADI library and a persistent state directory. Using
`mmeAuthToken` as a replacement does not work. The README contains the
[download and extraction steps](FAQ.md#how-do-i-install-coreadi).

An HTTP 401 from Apple's fetch endpoint means that the endpoint's current
Apple authentication session is not authorized. Check the container logs and
the persisted authentication files, then repeat registration if the session
has expired. This is different from a browser-to-container connection error.

During the registration, an error occurs, for example:

```text
It seems your account score is not high enough. Log in to https://appleid.apple.com/ and add your credit card (nothing will be charged) or additional data to increase it.
```

This can happen with new accounts that have not provided any data and/or devices. A solution might be to add a payment
method (i.e. credit card), register your account with a real Apple device and/or add some more data to the account
at [Apple](https://appleid.apple.com/).

There are indications that accounts newly registered
through [Apple Music](https://play.google.com/store/apps/details?id=com.apple.android.music) do not have this issue.

Unfortunately, there is no general solution as Apple changes the mechanism. After the data has been added, the
registration can be restarted:

```bash
docker stop macless-haystack
docker start -ai macless-haystack
```

If you have problems receiving the trusted-device code, you can log in to
your [Apple account](https://account.apple.com/account/manage/section/devices) and remove all unnecessary devices (a new
device is created each time you try to log in). If there are too many devices here, the login will no longer work.

The endpoint asks for the second-factor method during a new CoreADI
registration. Press Enter to request an SMS (the default), or enter
`trusteddevice` to use trusted-device 2FA. Apple may not offer SMS for every
account.
For `trusteddevice`, access to an Apple device already trusted by the account
is required to receive or approve the verification code. A Mac or
[OSX-KVM](https://github.com/kholia/OSX-KVM) is not required by the integrated
CoreADI path; it runs directly in the Linux container. This device is only
needed for the initial registration and 2FA verification. After
`auth_adi.json` has been created successfully, it is normally no longer
needed for regular endpoint operation, so a trusted device can be temporarily
borrowed for the initial login. A new registration or an expired session may
require 2FA again.

As a further alternative to logging in via macless haystack, you can also try logging in via [FindMy](https://github.com/biemster/FindMy). This also generates
an auth.json that is compatible with macless-haystack. You can then place this in the `mh_data` volume described above and restart
macless-haystack. If everything has worked, the registration will be skipped.

#### How can I secure the endpoint?

The endpoint can and should be secured, especially if it is exposed to the internet. This authentication can be
configured in the config.ini file (using the keys `endpoint_user` and `endpoint_pass`). After restarting the container,
the log output should indicate a successful authentication.

The data must, of course, also be entered into the configuration of the frontend.

#### How can I host my own web frontend?

The recommended option is the web frontend on
[GitHub Pages](https://dchristl.github.io/macless-haystack/). It contains the
application shell; location data, keys and endpoint requests are sent between
your browser and your configured endpoint.

The frontend can be downloaded from the
[build artifacts](https://github.com/dchristl/macless-haystack/actions/workflows/build.yaml).
When serving it below a sub-path, build it with Flutter's `--base-href
"/your/path/"` option. You must also configure HTTPS and CORS so the browser
can reach the endpoint. Self-hosted frontend deployments are not supported.

If the GitHub Pages app only shows the splash image or reports
`OperationError`, first try a private browser window with extensions disabled.
If that works, clear the site's local storage and cache storage in the
browser's developer tools, then reload the page. Content blockers and stale
Flutter web assets can prevent the application from starting even when the
endpoint and Docker container are working correctly.

#### How do I update the Docker endpoint?

An update of the container should generally not be necessary, as it automatically updates when restarted. This can be
achieved by using

```bash
docker restart macless-haystack
```

Upon startup, the container automatically fetches the latest state from this repository. If, however, an update of the
container is necessary (for example, if it is mentioned in the release notes), the old one can be deleted and a new one
pulled with:

```bash
docker rm -f macless-haystack
docker rmi christld/macless-haystack
docker run -d --restart unless-stopped --name macless-haystack -p 6176:6176 --volume mh_data:/app/endpoint/data christld/macless-haystack
```

A new registration is usually not necessary, as the data is retained.

#### Restart the registration/change account

If, for example, your activation was successful, and you still don't have access or simply want to switch your account,
you can repeat the registration by deleting `auth_adi.json` and restarting the container:

```bash
docker stop macless-haystack
sudo rm /var/lib/docker/volumes/mh_data/_data/auth_adi.json #adjust folder, if needed
docker start macless-haystack
```

#### How can I reset everything and start over?

The following removes the Macless Haystack container and its data. It also
removes the Anisette container and its persistent state. Back up `mh_data` and
`anisette-rs-data` first if you may need them later:

```bash
docker rm -f macless-haystack
docker rmi christld/macless-haystack
docker volume rm mh_data
docker rm -f anisette
docker rmi ghcr.io/fdkevin0/anisette-server-rs:latest
docker volume rm anisette-rs-data
docker network rm mh-network
```

If a container, image, volume or network does not exist, Docker reports an
error for that individual command. Avoid `docker volume prune` and
`docker network prune`, because they can remove unrelated resources.

#### How can I access a running container with a shell

You can always access the shell of the container with:

```bash
docker exec -it  macless-haystack /bin/bash -c "export TERM=xterm; exec bash"
```

#### How can I use SSL if the endpoint runs on another machine than the UI?

If you want to use Macless Haystack from another machine, use HTTPS. You need
either a trusted certificate or the bundled self-signed certificate. The
certificate files are read from the `mh_data` volume. To use the bundled
certificate:

```bash
sudo su
cd /var/lib/docker/volumes/mh_data/_data
mv rename_me.pem certificate.pem
docker restart macless-haystack
```

If you use a self-signed certificate, open your endpoint (for example
<https://myserver:6176>) on the client and explicitly trust the certificate.
The browser may show a certificate warning:
![Certificate error](images/firefox_cert.png)

After accepting it, set the HTTPS endpoint URL in the application settings.

#### How can I use my own certificate with private and public key (i.e. [Let's Encrypt](https://letsencrypt.org/) )

The certificate is created according to the current instructions from Let's Encrypt and then symbolically linked in the
container. If there is a file alongside certificate.pem (public key) called privkey.pem (private key), they will be
used. The two files will be linked like that (Check out the folder and file-names)

```bash
sudo ln -s <path_to_private_key> /var/lib/docker/volumes/mh_data/_data/privkey.pem 
sudo ln -s <path_to_public_key> /var/lib/docker/volumes/mh_data/_data/certificate.pem
```
