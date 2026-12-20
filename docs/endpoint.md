# Endpoint setup

The endpoint runs the Find My network backend in Docker. It stores
configuration, authentication state and CoreADI data in the persistent
`mh_data` volume.

## Requirements

- [Docker Engine](https://docs.docker.com/engine/install/)
- An Apple ID with two-factor authentication enabled
- Access to SMS or a trusted Apple device for the first registration

If you do not have an Apple device for registration, [OSX-KVM](https://github.com/kholia/OSX-KVM)
is an alternative.

## Install CoreADI

CoreADI is Apple's proprietary software and is not included in this repository.
When the container starts, it automatically downloads the configured iTunes
installer, extracts CoreADI and stores it in the persistent `mh_data` volume.
The download and extraction happen only when `CoreADI.x86_64` is missing.
The required download URL is configured as `coreadi_download_url` in
`endpoint/data/config.ini`, so it can be updated through Git. The
`COREADI_DOWNLOAD_URL` environment variable can override it for a single
container run.

## Start the endpoint

```bash
docker run -it --restart unless-stopped --name macless-haystack \
  -p 6176:6176 \
  --volume mh_data:/app/endpoint/data \
  christld/macless-haystack
```

On the first start, the container waits for you to press Enter before
downloading the iTunes installer. Continuing automatically accepts Apple's
license agreement for it; use `Ctrl+C` to cancel.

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
