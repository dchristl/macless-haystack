# Firmware setup

Macless-Haystack supports ESP32 and nRF5x-based trackers.

## Generate device keys

Install Python and the `cryptography` package:

```bash
python3 -m pip install cryptography
```

Download `generate_keys.py` from the [latest release](https://github.com/dchristl/macless-haystack/releases/latest)
and run:

```bash
python3 generate_keys.py
```

The files are written to `output/`. Keep
`output/PREFIX_devices.json` for importing into the Android or web application.
Copy `output/PREFIX_keyfile` next to the firmware before flashing the device.
Use `--prefix` if you need a custom file prefix.

## ESP32

Follow the [ESP32 firmware instructions](../firmware/ESP32/README.md) to build
and flash the firmware.

## nRF5x

Follow the [nRF5x firmware instructions](../firmware/nrf5x/README.md) to build
and flash the firmware.
