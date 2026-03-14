# CareSense Current Machine Reference

This skill is grounded in the current local CareSense setup.

## Current runtime endpoints

- HTTP/UI/API: `http://127.0.0.1:3000`
- WebSocket: `ws://127.0.0.1:3000/ws/sensing`
- ESP32 UDP target: `127.0.0.1:5005`
- UI entry: `http://127.0.0.1:3000/ui/index.html`
- Active container name: `caresense-ruview-esp32`

## Current sensing state

- Rust sensing server is running on the correct port.
- `trained-supervised-20260302_165735` has been reloaded.
- `/health/live` and `/api/v1/info` are healthy.
- `/api/v1/pose/current` reports `source=esp32`.
- Browser validation already confirmed `Backend responding` and the WebSocket connection.
- The Python compatibility proxy is not needed for the current UI.

## Current firmware source of truth

- Firmware project: `firmware/esp32-csi-node`
- Flash layout source: `firmware/esp32-csi-node/build/flash_args`
- Provisioning script: `firmware/esp32-csi-node/provision.py`

## Operator note

When ports, SSID, or host IP change, update the script arguments. Do not edit tracked files to store secrets.
