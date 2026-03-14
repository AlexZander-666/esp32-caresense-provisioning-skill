# CareSense ESP32 Flashing Flow

Use this sequence when bringing up a board from scratch.

## 1. Confirm the build artifacts exist

Required files:

- `firmware/esp32-csi-node/build/flash_args`
- `firmware/esp32-csi-node/build/bootloader/bootloader.bin`
- `firmware/esp32-csi-node/build/partition_table/partition-table.bin`
- `firmware/esp32-csi-node/build/ota_data_initial.bin`
- `firmware/esp32-csi-node/build/esp32-csi-node.bin`

## 2. Derive the real flash command

Do not copy a stale `0x10000` example. The current machine uses the OTA layout from `flash_args`:

```text
--flash_mode dio --flash_freq 80m --flash_size 8MB
0x0 bootloader/bootloader.bin
0x20000 esp32-csi-node.bin
0x8000 partition_table/partition-table.bin
0xf000 ota_data_initial.bin
```

Use `scripts/flash-node.ps1` to print the exact `py -m esptool` command.

## 3. Provision runtime configuration

Use `scripts/provision-node.ps1` or `scripts/provision-four-nodes.ps1` to wrap:

```text
firmware/esp32-csi-node/provision.py
```

The runtime values that matter most are:

- `ssid`
- `password`
- `target-ip`
- `target-port`
- `node-id`
- `tdm-slot`
- `tdm-total`
- `edge-tier`

## 4. Verify after provisioning

- Board boots cleanly.
- Serial log reaches `Got IP`.
- Sensing server receives UDP on `127.0.0.1:5005`.
- UI remains connected to `ws://127.0.0.1:3000/ws/sensing`.
