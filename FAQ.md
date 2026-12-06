# Frequently asked questions

#### Where and what data is stored on the host?

During the installation, a Docker volume (_mh_data_) is created, which is located in the default folder. This is
normally under `/var/lib/docker/volumes/mh_data/_data`, but you can check, if your location is different, with:

```bash
docker inspect macless-haystack | grep mh_data
```

Check out the _Source_-key. The folder is typically protected and can only be accessed and modified by the root user.

In the folder you'll find the configuration (config.ini), the authentication (auth.json), if it has already been
executed. Additionally, the self-signed certificate used for SSL is also located here.

#### How can I see the logs?

You can check out the logs with:

```bash
docker logs -f macless-haystack
```

or restart docker in interactive mode:

```bash
docker stop macless-haystack
docker start -ai macless-haystack
```

#### What is `config.ini` used for?

This file is stored in the `mh_data` volume and controls the endpoint. The
most commonly used settings are:

- `anisette_url`: Anisette server URL (`http://anisette:6969` on the Docker
  network, or `http://127.0.0.1:6969` for a local endpoint)
- `port`: endpoint port, normally `6176`
- `binding_address`: listening address, normally `0.0.0.0`
- `endpoint_user` and `endpoint_pass`: optional HTTP Basic Authentication
- `cert` and `priv_key`: optional TLS certificate and private-key filenames

Do not commit Apple credentials, authentication tokens or private keys.

#### Error during registration/ problems with registration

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

If you have problems with not receiving an SMS code, you can log in to
your [Apple account](https://account.apple.com/account/manage/section/devices) and remove all unnecessary devices (a new
device is created each time you try to log in). If there are too many devices here, the login will no longer work.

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
docker run -d --restart unless-stopped --name macless-haystack -p 6176:6176 --volume mh_data:/app/endpoint/data --network mh-network christld/macless-haystack
```

A new registration is usually not necessary, as the data is retained.

#### Restart the registration/change account

If, for example, your activation was successful, and you still don't have access or simply want to switch your account,
you can repeat the registration by deleting the auth.json and restarting the container:

```bash
docker stop macless-haystack
sudo rm /var/lib/docker/volumes/mh_data/_data/auth.json #adjust folder, if needed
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

### I get an error "Account limit reached" or "A server problem is blocking Apple ID sign in"

If you created a brand new Apple ID specifically for this project, the setup will fail during the iCloud initialization step. Apple's security policies require a new account to be initialized on a physical Apple device equipped with a Secure Enclave (Mac, iPhone, or iPad) before it can be used.

To resolve this:

1. Log into a physical Apple device with your new Apple ID.
2. Open the "Find My" application.
3. Accept the Terms and Conditions to properly initialize the iCloud storage.
4. Log out of the physical device.
5. Restart the macless-haystack setup.

Note: Activating the account via the Apple ID website or iTunes on Windows is not sufficient to bypass this restriction.
