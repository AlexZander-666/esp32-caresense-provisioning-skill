---
name: esp32-caresense-provisioning-skill
description: Use when preparing, flashing, provisioning, or staging CareSense ESP32-S3 sensing nodes for demo, lab, or field use, especially for single-node bring-up, 4-node TDM numbering, and the 2+2 USB workflow on a Windows host.
---

# ESP32 CareSense Provisioning Skill

## Overview

Use this skill to turn the current CareSense ESP32-S3 flashing flow into repeatable operator steps. Keep CareSense as the source of truth and use this repository to print or run the exact commands safely.

## Workflow

1. Read [references/caresense-current-machine.md](references/caresense-current-machine.md) for the current host assumptions.
2. Read [references/esp32-flashing-flow.md](references/esp32-flashing-flow.md) before flashing.
3. Use `scripts/flash-node.ps1` to derive the `esptool` command from `firmware/esp32-csi-node/build/flash_args`.
4. Use `scripts/provision-node.ps1` for a single node or `scripts/provision-four-nodes.ps1` for a four-node rollout.
5. Use `scripts/print-checklist.ps1` before the live four-node session.

## Rules

- Treat `D:/BaiduNetdiskDownload/Git/CareSense` as the source of truth unless the operator provides another `-CareSenseRoot`.
- Do not hard-code stale flash offsets. Read `build/flash_args` first.
- Do not assume four boards must stay on USB. Provision in `2 + 2` batches, then switch provisioned boards to external power.
- Do not store Wi-Fi passwords in tracked files. Pass them at runtime.
- Prefer dry-run output first. Only use `-Execute` when the printed command has been reviewed.

## Primary Commands

### Flash one node

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash-node.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Port COM6 `
  -DryRun
```

### Provision one node

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\provision-node.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Port COM6 `
  -Ssid "Xiaomi 14" `
  -Password "<HOTSPOT_PASSWORD>" `
  -TargetIp 127.0.0.1 `
  -TargetPort 5005 `
  -NodeId 1 `
  -TdmSlot 0 `
  -TdmTotal 4 `
  -DryRun
```

### Print four-node commands

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\provision-four-nodes.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Ports COM6,COM7,COM8,COM9 `
  -Ssid "Xiaomi 14" `
  -Password "<HOTSPOT_PASSWORD>" `
  -TargetIp 127.0.0.1 `
  -TargetPort 5005 `
  -DryRun
```

## References

- [references/caresense-current-machine.md](references/caresense-current-machine.md)
- [references/esp32-flashing-flow.md](references/esp32-flashing-flow.md)
- [references/node-numbering-and-tdm.md](references/node-numbering-and-tdm.md)
- [references/four-node-deployment-draft-zh.md](references/four-node-deployment-draft-zh.md)
