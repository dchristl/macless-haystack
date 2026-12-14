# Endpoint setup

The endpoint runs the Find My network backend in Docker. It stores
configuration, authentication state and CoreADI data in the persistent
`mh_data` volume.

## Requirements

- [Docker Engine](https://docs.docker.com/engine/install/)
- An Apple ID with two-factor authentication enabled
- Access to SMS or a trusted Apple device for the first registration
- The proprietary `CoreADI.x86_64` library

If you do not have an Apple device for registration, [OSX-KVM](https://github.com/kholia/OSX-KVM)
is an alternative.

## Install CoreADI

CoreADI is not included in this repository because it is Apple's proprietary
software. Follow the [FAQ extraction instructions](../FAQ.md#how-do-i-install-coreadi)
to obtain it from the iTunes installer.

Create the data volume and copy the extracted file into it:

```bash
docker volume create mh_data
docker volume inspect mh_data
sudo cp /path/to/CoreADI.x86_64 \
  /var/lib/docker/volumes/mh_data/_data/CoreADI.x86_64
```

## Start the endpoint

```bash
docker run -it --restart unless-stopped --name macless-haystack \
  -p 6176:6176 \
  --volume mh_data:/app/endpoint/data \
  christld/macless-haystack
```

On first start, the endpoint asks for the Apple ID, password, second-factor
method and the initial 2FA code. Press Enter to use `trusteddevice`, or enter
`sms` to try SMS. SMS delivery is not always reliable.

After registration, authentication is stored in `auth_adi.json` in the
`mh_data` volume. The container already includes the os-findmy-e and FindMy
runtime; no separate Anisette container or Mac is needed for new registrations.

## Restart or re-register

Attach to an existing container:

```bash
docker stop macless-haystack
docker start -ai macless-haystack
```

To force a new registration, remove the existing authentication file first:

```bash
sudo rm /var/lib/docker/volumes/mh_data/_data/auth_adi.json
docker start -ai macless-haystack
```

Legacy `auth.json` files require the optional Anisette setup described in the
[FAQ](../FAQ.md#how-do-i-use-a-legacy-authjson).
