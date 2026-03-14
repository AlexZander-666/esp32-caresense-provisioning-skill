# ESP32 CareSense Provisioning Skill

Reusable skill repository for flashing and provisioning CareSense ESP32-S3 sensing nodes.

This repository does not replace the main CareSense firmware or `provision.py`. It wraps the existing workflow from [CareSense](../CareSense) into:

- a reusable `SKILL.md`
- field references grounded in the current project
- PowerShell wrappers that print or execute the real commands
- a draft four-node deployment guide for the `2 + 2` USB workflow

## What this repository assumes

- Windows host with PowerShell
- Python available as `python` and `py`
- A local CareSense checkout, defaulting to `D:/BaiduNetdiskDownload/Git/CareSense`
- Existing firmware build artifacts under `firmware/esp32-csi-node/build/`

## Repository layout

```text
.
├── SKILL.md
├── agents/openai.yaml
├── references/
├── scripts/
└── tests/
```

## Quick start

Print the current flash command from CareSense build output:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash-node.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Port COM6 `
  -DryRun
```

Print a single-node provisioning command:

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

Print the four-node sequence:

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

Print the现场 checklist:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\print-checklist.ps1
```

## Safety model

- Default behavior is to print commands.
- Use `-Execute` explicitly to run flashing or provisioning.
- Passwords are passed at runtime and are not written into tracked files.

## Validation

Run the local dry-run tests:

```powershell
node --test tests/provision-scripts.node.test.cjs
```
