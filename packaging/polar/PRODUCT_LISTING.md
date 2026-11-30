# Polar.sh Product Listing — xrctl Pro (macOS & Linux/SteamOS)

> Enable Polar's built-in **License Keys** benefit (prefix: `XRCTL`, activation limit: `3` machines per buyer, expiration: never / perpetual).

---

## Product Title
**xrctl Pro — AR Glasses Display Control and IMU CLI (macOS / Linux)**

## Price & Billing Model
- **$19 USD** — One-time purchase (Perpetual License, v0.x updates included, up to 3 personal machines).
- **Free tier** in the same binary: every command against `--fixture` or `--sim` (no hardware is touched, so everything can be tried before buying), plus live `probe`, `profiles`, `status`, `wear`, `restore`, `confirm`, `--dry-run` and the read-only MCP tools.

## Summary
One zero-dependency C17 CLI and stdio MCP server for XREAL, VITURE, Rokid and RayNeo AR glasses: 2D/3D SBS switching that reads the mode back and reverts to 2D on timeout, signal or apply error (TTY prompt, or a detached `--confirm-timeout` watchdog for agents and scripts), electrochromic tint, 60/90/120 Hz refresh, brightness, wear sensor and IMU telemetry. **Nothing has been verified on physical glasses**; see the support matrix below.

## Per-PID Support Matrix (from `xrctl profiles`)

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

`verified` would mean tested on that model; no row is. An unknown XREAL or VITURE PID gets `status` only; an unknown Rokid or RayNeo PID is `probe-only`. Any command outside a row's list exits `3` before a byte is sent.

## Free vs. Pro

| Feature | Free | Pro ($19 one-time) |
|---|---|---|
| Every command with `--fixture <name>` or `--sim` | Included | Included |
| `probe`, `status`, `profiles`, `wear` on live glasses | Included | Included |
| `restore` (always ends in 2D) and `confirm` (keep a pending 3D switch) | Included | Included |
| `--dry-run` for every write; MCP read-only tools and `dry_run: true` | Included | Included |
| Live `mode` 2D/3D SBS with readback and auto-revert | — | Included |
| Live `tint`, `refresh` (`60`/`90`/`120` Hz), `brightness` (`0..100`) with readback | — | Included |
| Live `imu` (JSONL stream at the profile rate) | — | Included |
| MCP live write tools (`dry_run: false`) | — | Included |

## Requirements & Honest Limits
- **OS & Architecture**: macOS arm64 (IOKit HID + POSIX TCP). The Linux/SteamOS `hidraw` adapter compiles with the same checks but this release was only run on macOS.
- **Permissions**: macOS HID access needs the Input Monitoring permission when TCC denies it (exit `4`); Linux `hidraw` needs `udev` user access (`MODE="0660", TAG+="uaccess"`). No kernel extensions or vendor SDKs.
- **Hardware verification**: no physical glasses were attached to the build host. Wire codecs, the safety state machine, the detached watchdog and the licence flow are tested against binary fixtures, a simulator, a loopback XREAL One TCP mock, interposed HID seams and a loopback licence server under ASan/UBSan. Preview with `--dry-run` or `--fixture` first; the 14-day refund policy applies if a model or firmware revision behaves unexpectedly.
