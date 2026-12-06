---
name: xrctl
description: >-
  Switches 2D / 3D side-by-side display modes and sets tint, refresh rate and
  brightness on XREAL and VITURE AR glasses, and reads IMU and wear sensors on
  XREAL, VITURE, Rokid and RayNeo glasses, over USB-HID and XREAL One TCP. Every
  live 3D switch auto-reverts to 2D unless confirmed. Fixtures need no hardware
  and no licence. Nothing has been verified on physical glasses.
---

# Skill: xrctl (`xrctl`)

## Install

The v0.2.0 release archive and MCP bundle are for Apple Silicon Macs (tested on macOS 27.3). A release archive for x86_64 Linux is published too; it is tested in Debian containers, not with glasses attached. Device profiles and fixtures can be inspected without an attached pair of glasses.

```bash
brew install raydeoliveira/tap/xrctl
xrctl --describe          # JSON capability manifest, including the per-PID support matrix
```

## What each device supports
Printed by `xrctl profiles` (also `profiles --json` field `support_matrix`, `--describe` and MCP
`list_xr_profiles`). `support` is `unverified` for every row: nothing has been verified on physical glasses.

| Vendor | PID | Link | Model | Support | Commands |
|---|---|---|---|---|---|
| xreal | 0420 | usb-hid | XREAL Light | unverified | status, mode, refresh, brightness, imu, wear |
| xreal | 0424 | usb-hid | XREAL Air | unverified | status, mode, refresh, brightness, imu, wear |
| xreal | 0428 | usb-hid | XREAL Air 2 | unverified | status, mode, refresh, brightness, imu, wear |
| xreal | 0432 | usb-hid | XREAL Air 2 Pro | unverified | status, mode, tint, refresh, brightness, imu, wear |
| xreal | 0432 | tcp | XREAL One | unverified | status, mode, tint, refresh, brightness, imu, wear |
| viture | 1011 | usb-hid | VITURE One | unverified | status, mode, tint, refresh, brightness, wear |
| viture | 1015 | usb-hid | VITURE One Lite | unverified | status, mode, refresh, brightness, wear |
| viture | 1019 | usb-hid | VITURE Pro XR | unverified | status, mode, tint, refresh, brightness, wear |
| rokid | 162f | usb-hid | Rokid Max | unverified | imu, wear |
| rokid | 2002 | usb-hid | Rokid Max 2 | unverified | imu, wear |
| rayneo | af50 | usb-hid | RayNeo Air 2 | unverified | imu |
| rayneo | 0100 | usb-hid | RayNeo Air 2s | unverified | imu |

Any command outside a row's list exits `3` (`CAPABILITY_UNSUPPORTED`) before a byte is sent. An unknown
XREAL or VITURE PID gets `probe` and `status` only; an unknown Rokid or RayNeo PID is `probe-only`.

## Safe 2D/3D display workflow (agents have no TTY)
1. Probe hardware or a fixture (free, read-only):
   ```bash
   xrctl probe --json
   xrctl probe --fixture xreal-air --json
   ```
2. Preview the switch (works without a TTY, writes nothing):
   ```bash
   xrctl mode 3d-sbs --dry-run --json
   ```
3. Switch with a detached auto-revert, check the user can see the picture, then keep it:
   ```bash
   xrctl mode 3d-sbs --confirm-timeout 30 --json   # "auto_revert":"pending"; reverts to 2d after 30 s
   xrctl confirm --json                            # keep 3D; WATCHDOG_EXPIRED (exit 1) if it already reverted
   ```
   Pass the same `--snapshot-dir` (or `TMPDIR`) to both commands. Without `--confirm-timeout`
   a non-TTY 3D switch exits `2`; `--yes` switches with **no** auto-revert at all.
4. Return to 2D at any time (free, always ends in 2d, reads it back):
   ```bash
   xrctl restore --json
   ```

## Tint, refresh, brightness, IMU (fixtures need no licence)
```bash
xrctl tint dark --fixture xreal-air --json          # 0..3, 4..100, 0%..100%, clear|mid|dark|opaque
xrctl refresh 120 --fixture xreal-one-tcp --json    # 60|90|120, checked per model
xrctl brightness 80 --fixture xreal-air --json
xrctl imu --fixture xreal-air --count 5 --stream     # JSONL until --count, --duration-ms or SIGINT
xrctl wear --fixture rokid-max --json
```
Live hardware writes and live `imu` need a Pro licence in the commercial build
(`xrctl license activate --key <KEY>`); the OSS build has no licence gate. Each write reads the
state back and exits `1` with `READBACK_MISMATCH` when the device did not apply it.

## Environment
- `XRCTL_TCP_ENDPOINT=<ipv4>:<port>`: XREAL One control address (default `169.254.2.1:52999`); a host name or missing port exits `2`.
- `XRCTL_TCP_IMU_ENDPOINT=<ipv4>:<port>`: XREAL One IMU stream (default port `52998` on the control host when the control port is `52999`).
- `XRCTL_CONFIG_DIR=<dir>`: licence cache directory.

## UNIX composability (`--from-json -`)
```bash
edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p-120 --dry-run --json \
  | xrctl mode 3d-sbs --fixture xreal-air --from-json - --confirm-timeout 15 --dry-run --json
```
`ok:false` or `fits:false` upstream exits `2`; explicit CLI flags override piped JSON.

## MCP (`xrctl mcp`, stdio JSON-RPC 2.0, protocol `2024-11-05`)
Tools: `list_xr_profiles`, `probe_xr_glasses`, `get_xr_status`, `read_wear_sensor`, `set_xr_mode`,
`confirm_xr_mode`, `set_xr_tint`, `set_xr_refresh`, `set_xr_brightness`, `restore_xr_2d`, `sample_xr_imu`.
Write tools default to `dry_run: true`. A live `set_xr_mode` to 3D arms the same detached auto-revert
(`confirm_timeout_s`, default 15); call `confirm_xr_mode` to keep it, or pass `yes: true` for no
auto-revert. `set_xr_tint` takes `level` 0..3 or `percent` 0..100, the same units as the CLI.

## Exit codes
`0` ok | `1` runtime, readback mismatch, confirmation timeout | `2` usage, non-TTY 3D switch without
`--yes`/`--confirm-timeout`, malformed endpoint | `3` hardware absent or command unsupported on this PID
(nothing sent) | `4` permission or symlink denied | `5` Pro licence required | `130` signal received,
display reverted to 2d
