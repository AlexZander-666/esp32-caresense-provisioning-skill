# Node Numbering and TDM

Use fixed numbering from day one.

| Label | Node ID | TDM Slot | Role |
|---|---:|---:|---|
| `N1-left-front` | 1 | 0 | Main reference |
| `N2-right-front` | 2 | 1 | Front-side coverage |
| `N3-left-rear` | 3 | 2 | Rear-side coverage |
| `N4-right-rear` | 4 | 3 | Diagonal coverage |

## Rules

- `tdm_total` must stay `4` for the four-node rollout.
- All nodes share the same `target-ip`.
- All nodes share the same `target-port`.
- All nodes join the same `2.4 GHz` SSID.
- `node-id` values must be unique.
- `tdm-slot` values must be unique.

## Provisioning pattern

Node 1:

```text
--node-id 1 --tdm-slot 0 --tdm-total 4
```

Node 2:

```text
--node-id 2 --tdm-slot 1 --tdm-total 4
```

Node 3:

```text
--node-id 3 --tdm-slot 2 --tdm-total 4
```

Node 4:

```text
--node-id 4 --tdm-slot 3 --tdm-total 4
```
