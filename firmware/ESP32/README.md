## Macless Haystack Firmware for ESP32

This project contains a battery-optimized proof-of-concept firmware for
Espressif ESP32 chips with BLE support, including ESP32-WROOM, ESP32-WROVER,
ESP32-S3 and ESP32-C3. ESP32-S2 and ESP32-C6 are not targets of this build.
After flashing our firmware, the device sends out Bluetooth Low Energy advertisements such that it can be found by [Apple's Find My network](https://developer.apple.com/find-my/).
This firmware consumes slightly more power when more than 1 key is used. The controller wakes up every 30 minutes and switches the key.

### Requirements

- [Esptool](https://docs.espressif.com/projects/esptool/en/latest/esp32/installation.html) installed *or*
- [Espressif's Flash Download Tools](https://www.espressif.com/en/support/download/other-tools) installed if you prefer a graphical way

### Flash a prebuilt release

- Download and unpack the firmware ZIP for your board from the
  [latest release](https://github.com/dchristl/macless-haystack/releases/latest).
- Copy your generated `PREFIX_keyfile` into the folder with the three firmware
  binaries. The key file is flashed separately at `0x110000`.
- Connect the board and flash from that folder. Replace `PREFIX_keyfile` with
  your actual key file name:

```bash
esptool.py write_flash 0x1000 bootloader.bin \
                0x8000 partitions.bin \
                0x10000 firmware.bin \
                0x110000 PREFIX_keyfile
```

If any problem occurs, erase flash manually before flashing:

```bash
esptool.py erase_flash
```

### Build from source with PlatformIO

Install [PlatformIO Core](https://docs.platformio.org/en/latest/core/installation/index.html),
then run the command from the repository root. Choose the environment matching
your board:

```bash
pio run -d firmware/ESP32/ -e esp32dev
pio run -d firmware/ESP32/ -e esp32-s3-devkitc-1
pio run -d firmware/ESP32/ -e esp32-c3-devkitm-1
```

The build files are written under
`firmware/ESP32/.pio/build/<environment>/`. They include `bootloader.bin`,
`partitions.bin`, and `firmware.bin`; flash these together with your key file
using the command above. Supported environments are `esp32dev` (ESP32),
`esp32-s3-devkitc-1` (ESP32-S3), and `esp32-c3-devkitm-1` (ESP32-C3).

For boards outside these targets, check the board's flash size and
compatibility before flashing.

> [!NOTE]
> You might need to reset your device after flashing before it starts sending
> advertisements. This firmware is not a generic binary for every ESP32
> variant.
