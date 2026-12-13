## Macless Haystack Firmware for NRF51 and NRF52

This project contains a battery-optimized firmware for Nordic nRF5x chips,
based on [acalatrava's OpenHaystack firmware](https://github.com/acalatrava/openhaystack-firmware).
After flashing our firmware, the device sends out Bluetooth Low Energy advertisements such that it can be found by [Apple's Find My network](https://developer.apple.com/find-my/).
This firmware consumes more power when more than 1 key is used. The controller wakes up every 30 minutes and switches the key.

> [!WARNING]  
> Currently, only the nRF51 build has been tested. The nRF52 build is
> produced by CI but has not been tested as thoroughly. The firmware is not a
> generic binary for every nRF51/nRF52 board; verify the board, programmer and
> pinout before flashing.

### Deploy the firmware

- Download firmware for your device
- Copy your previously generated PREFIX_keyfile in the same folder 
- Patch the firmware with your keyfile (Change the path if necessary!)

The firmware uses the raw 28-byte advertisement key. Do not patch it with the
base64-encoded key or with the hashed advertisement key. If you edit
`main.c` instead of patching a binary, the equivalent representation is a
28-byte C array containing the raw key bytes, for example
`{0xce, 0x3f, 0x60, ...}`.
`PREFIX_keyfile` is the binary file produced by `generate_keys.py`; it starts
with the number of keys followed by the raw 28-byte keys. The `skip=1` in the
commands below omits that count byte when patching the firmware.

Note that, in the commands below, you only have to change the `PREFIX_keyfile` part, the `OFFLINEFINDINGPUBLICKEYHERE` should stay as it is, as that's a marker for the binary.

```bash
# For the nrf51
export LC_CTYPE=C
xxd -p -c 100000 PREFIX_keyfile | xxd -r -p | dd of=nrf51_firmware.bin skip=1 bs=1 seek=$(grep -oba OFFLINEFINDINGPUBLICKEYHERE! nrf51_firmware.bin | cut -d ':' -f 1) conv=notrunc
```

or

```bash
# For the nrf52
export LC_CTYPE=C
xxd -p -c 100000 PREFIX_keyfile | xxd -r -p | dd of=nrf52_firmware.bin skip=1 bs=1 seek=$(grep -oba OFFLINEFINDINGPUBLICKEYHERE! nrf52_firmware.bin | cut -d ':' -f 1) conv=notrunc
```

The output should be something like this, depending on the count of your keys (in this example 3 keys => 3*28=84 Bytes):

```bash
84+0 records in
84+0 records out
84 bytes copied, 0.00024581 s, 346 kB/s
```

- Flash the patched firmware, for example with OpenOCD:

```bash
openocd -f openocd.cfg -c "init; halt; nrf51 mass_erase; program nrf51_firmware.bin; reset; exit"
```
(Hint: If needed, the file openocd.cfg is in the root of this folder)

> [!NOTE]  
> You might need to reset your device after running the script before it starts sending advertisements.

### Misc

If you want to compile the firmware for yourself or need further informations have a look at [project documentation](https://github.com/acalatrava/openhaystack-firmware/blob/main/apps/openhaystack-alternative/README.md)

A detailed step-by-step for beginners can be found [here](https://github.com/acalatrava/openhaystack-firmware/blob/main/apps/openhaystack-alternative/iBeacon%20StepByStep.md)
