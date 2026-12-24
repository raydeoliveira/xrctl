# xrctl

xrctl checks which 3D display and sensor commands are implemented for XREAL, VITURE, Rokid and RayNeo glasses on Apple Silicon Macs and x86_64 Linux, including SteamOS.

[如何测试 3D 眼镜](docs/start.md#zh-cn) · [Cómo probar tus gafas 3D](docs/start.md#es) · [Como testar seus óculos 3D](docs/start.md#pt-br) · [Comment tester vos lunettes 3D](docs/start.md#fr) · [3D グラスのテスト方法](docs/start.md#ja) · [So testest du deine 3D-Brille](docs/start.md#de) · [Как проверить 3D-очки](docs/start.md#ru) · [3D 안경 테스트 방법](docs/start.md#ko) · [كيفية اختبار نظارات العرض ثلاثي الأبعاد](docs/start.md#ar)

**No model has been verified on physical glasses.** To see what a switch would do, try it with a simulated XREAL Air 2 Pro. You won’t need glasses or a license key.

```sh
brew install raydeoliveira/tap/xrctl
xrctl probe --fixture xreal-air --json
xrctl mode 3d-sbs --fixture xreal-air --dry-run --json
```

Look for `wrote: false`. The XREAL fixture (`3318:0432`) reports two 1920 × 1080 views in a **3840 × 1080** full-SBS frame under `target_surface`. Change `3d-sbs` to `3d-half-sbs` in the same dry run and you’ll see 960 pixels per eye across a 1920 × 1080 frame. The simulated refresh rate comes from the profile. Check the actual timing on your host.

If you see a picture twice or the people in it look too thin, check the format first. [Open the stereo test](https://raydeoliveira.github.io/glassweave/) or [download the offline copy](https://github.com/raydeoliveira/glassweave/releases/download/v0.2.3/stereo-check.html). Choose the same format on the glasses. Cover one eye at a time. You should see L with your left eye and R with your right. The page cannot switch the glasses.

To check an attached model, use `xrctl probe --json`. Look for the device’s `commands` list before planning a switch. The Rokid Max and Max 2 entries implement IMU and wear reads. RayNeo Air 2 and Air 2s implement IMU reads only. For a manual 3D mode, use the controls on the glasses.

Check your model in the table below before you buy. [xrctl Pro ($19 once)](https://buy.polar.sh/polar_cl_xBuVDUMFZ51noqtr3hX44WD57cnL7LkElA3lL2Hy2Dc?utm_source=github&utm_medium=listing&utm_campaign=xrctl&utm_content=readme&utm_term=en) enables live controls and IMU streaming where supported. Rokid and RayNeo have sensor support only.

[Mac head tracker](#xrctl-head-tracker-mac-app) · [Product page](https://www.raymonddeoliveira.com/software#xrctl) · [Downloads](https://github.com/raydeoliveira/xrctl/releases) · [Agent setup](SKILL.md) · [MCP Registry](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fxrctl/versions/latest)

[![raydeoliveira/xrctl MCP server](https://glama.ai/mcp/servers/raydeoliveira/xrctl/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/xrctl)

## xrctl Head Tracker (Mac app)

![A drawn head turned to its right, beside the app's level with the pointer on the right and a yaw of plus 40.5 degrees](docs/head-tracker/reading.webp)

Head Tracker follows your head and sends its angles to X-Plane's HeadTrack plugin, [OpenTrack](https://github.com/opentrack/opentrack/wiki/UDP-Protocol) or other software that reads OpenTrack's UDP format on the same Mac. Tracking with the Mac's camera is free, and the camera frames stay on the Mac. Reading the motion sensor in supported XREAL, Rokid or RayNeo glasses needs [xrctl Pro ($19 once)](https://buy.polar.sh/polar_cl_xBuVDUMFZ51noqtr3hX44WD57cnL7LkElA3lL2Hy2Dc?utm_source=github&utm_medium=listing&utm_campaign=xrctl&utm_content=readme&utm_term=en).

[Download Head Tracker 0.2.4](https://github.com/raydeoliveira/xrctl/releases/download/v0.2.3/xrctl-Head-Tracker-0.2.4-macos-arm64.zip) (0.9 MB). It needs an Apple Silicon Mac with macOS 14 or later. A demo mode moves the horizon without a camera or glasses. The app sends rotation only.

**In X-Plane** you don't need OpenTrack. The free [HeadTrack plugin](https://github.com/amyinorbit/headtrack) listens on port 4242, which is also Head Tracker's default. Put the plugin in X-Plane's `Resources/plugins` folder. In Head Tracker, choose **Camera**, turn on **Send to OpenTrack**, look straight ahead and press **Start**.

**In OpenTrack**, choose "UDP over network" as the input and use the same port.

The picture shows the app's own reading of a drawn head. That's how we check the directions, and we compared the packets with the plugin's source code. We haven't tried the app in X-Plane or on physical glasses. If an axis turns the wrong way, use **Invert axes**.

Homebrew users can run `brew install --cask raydeoliveira/tap/xrctl-head-tracker` instead.

macOS blocks the first launch because the app is not notarized by Apple. Compare the ZIP with the `.sha256` file on the [release page](https://github.com/raydeoliveira/xrctl/releases/tag/v0.2.3), open the app once, then choose **Open Anyway** under **System Settings → Privacy & Security**.

## What It Does / What It Does Not Do

| Capability | Status | Notes / Limits |
|---|---|---|
| Discovery (`probe`, `profiles`) | All four vendors | XREAL `0x3318`, VITURE `0x35ca`, Rokid `0x04d2`, RayNeo `0x1bbb`/`0x3941` over IOKit HID / `hidraw`, plus XREAL One TCP (`169.254.2.1:52999`). |
| `mode`, `restore` | XREAL, VITURE | Rokid (USB control transfers) and RayNeo (no state replies) are not implemented: exit `3` before any byte is sent. |
| `tint` | XREAL Air 2 Pro (`0432`), XREAL One, VITURE One / Pro XR | `0..3`, `4..100`, `0%..100%`, `clear|mid|dark|opaque`; other models exit `3`. |
| `refresh`, `brightness` | XREAL, VITURE | `60|90|120` Hz (other values exit `2`; a rate the model lacks, such as 120 Hz on the XREAL Light, exits `3`); brightness `0..100`. |
| `imu` | XREAL (HID, One TCP), Rokid, RayNeo | Rate per profile (RayNeo 500 Hz, others 1000 Hz); orientation is integrated from device timestamps. VITURE IMU is not implemented (exit `3`). |
| `wear` | XREAL, VITURE, Rokid | IR proximity or IMU-derived worn state. |
| Unknown PID of a known vendor | Read-only | XREAL / VITURE: `probe` and `status`; Rokid / RayNeo: `probe-only`. Every other command exits `3` before anything is written. |
| Linux / SteamOS | CLI/MCP/TCP/sim tested; physical hidraw unverified | Tested on Linux x86_64 (`debian:bookworm-slim`, ASan+UBSan C & E2E suites) and smoke-tested on `debian:trixie-slim`; physical `/dev/hidraw*` glasses unverified. |
| Physical-device testing, kexts, vendor SDKs, Windows | No | No kernel extensions or vendor libraries are used or needed. |

Per-PID support, as printed by `xrctl profiles` (also in `profiles --json`, `--describe` and MCP `list_xr_profiles`):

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

## Editions and Licence

- `--fixture <name>` and `--sim` never touch hardware and never need a licence: every command can be tried before buying.
- Have a key? Use the [current GitHub release](https://github.com/raydeoliveira/xrctl/releases/latest) and supply the key privately through `XRCTL_LICENSE_KEY`. Keep it out of prompts and shared configuration files.
- If you need all four tools, the [$49 Spatial bundle](https://buy.polar.sh/polar_cl_KTtCY3iQC4bzjqp93aC6LCog8UZqzZzuDgkAs3BvF74?utm_source=github&utm_medium=listing&utm_campaign=spatial-bundle&utm_content=readme&utm_term=en) includes EdidSmith, xrctl, DepthPipe and GlassWeave. The four individual keys cost $106. StereoWeave is sold separately.
- Live hardware writes (`mode`, `tint`, `refresh`, `brightness`) and live `imu` need a Pro licence (`xrctl license activate --key <KEY>`, exit `5` without one). `probe`, `profiles`, `status`, `wear`, `restore`, `confirm` and `--dry-run` are free.

## Install & Uninstall

Homebrew (macOS arm64 / Linux x86_64):

```sh
brew install raydeoliveira/tap/xrctl
xrctl profiles --vendor xreal --json
brew uninstall xrctl
```

Release archives and SHA-256 checksums: [version 0.2.3](https://github.com/raydeoliveira/xrctl/releases/tag/v0.2.3).

## Quick Start (Human & `--json` Agent Usage)

With xrctl installed, add the [agent instructions](SKILL.md) to your project for AR glasses profiles and display mode previews.

```sh
npx skills add raydeoliveira/xrctl
```

```console
$ xrctl --version --json
{"schema_version":1,"ok":true,"data":{"name":"xrctl","version":"0.2.3","edition":"commercial","arch":"arm64","platform":"macos-arm64"},"error":null}

$ xrctl probe --fixture xreal-air --json
{"schema_version":1,"ok":true,"data":{"count":1,"first_vendor":"xreal","first_model":"XREAL Air 2 Pro","display_identity":{"vendor_id_hex":"3318","product_id_hex":"0432","manufacturer_code":"NRL","monitor_name":"XREAL Air 2 Pro","quirk_id":"xreal-air"},"devices":[{"vendor":"xreal","model":"XREAL Air 2 Pro","vendor_id_hex":"3318","product_id_hex":"0432","transport":"usb-hid","support":"unverified","commands":["status","mode","tint","refresh","brightness","imu","wear"],"imu_hz":1000}]},"error":null}

$ xrctl mode 3d-sbs --json        # no TTY, no --yes, no --confirm-timeout: refused, nothing sent (exit 2)
{"schema_version":1,"ok":false,"data":null,"error":{"code":"NON_TTY_CONFIRM_REQUIRED","message":"Interactive TTY confirmation required for a 3D switch without --yes or --confirm-timeout.","hint":"Pass --confirm-timeout <s> for a detached auto-revert (keep it with `xrctl confirm`), --yes for no auto-revert, or --dry-run."}}
```

Agents and scripts without a TTY switch with a detached auto-revert, then keep the mode:

```sh
xrctl mode 3d-sbs --confirm-timeout 15 --json   # ..."current_mode":"3d-sbs",...,"auto_revert":"pending",... (2d again after 15 s)
xrctl confirm --json                            # {"schema_version":1,"ok":true,"data":{"cancelled":true,"state_dir":"..."},"error":null}
xrctl restore --json                            # ..."current_mode":"2d","snapshot_found":true,"snapshot_consumed":true,... (free)
```

Pipe `edidsmith` link-budget output into `xrctl` (`ok:false` or `fits:false` exits `2`):

```sh
edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p-120 --dry-run --json \
  | xrctl mode 3d-sbs --fixture xreal-air --from-json - --confirm-timeout 15 --dry-run --json
```

## Safety & Rollback

1. **Snapshot, keep-first**: before the first change `xrctl` writes the device state (mode, tint, refresh, brightness) to `xrctl_snapshot.json` in `--snapshot-dir`, else `$TMPDIR`, else `/private/tmp` (macOS) or `/tmp`. Later writes keep that first snapshot; `restore` consumes it. Writing through a symlinked path is refused (exit `4`).
2. **Auto-revert**:
   - TTY: once the switch is read back, pending input is discarded, the prompt goes to stderr, and `xrctl` waits 15 s (or `--confirm-timeout N`, 1..300). Only `y`, `yes` or `confirm` + Enter keeps the mode; anything else or the timeout reverts to 2d (exit `1`).
   - No TTY (agents, MCP, scripts): `--confirm-timeout N` starts a detached watchdog, a `fork` + `setsid` child of the same binary (no LaunchAgent or other persistent item), that reverts to 2d after N s unless `xrctl confirm` (MCP `confirm_xr_mode`) cancels it. It still reverts if the parent is killed with SIGKILL. Without `--confirm-timeout` or `--yes` a 3D switch exits `2`.
   - `--yes` switches with **no** auto-revert. `mode 2d` never asks for confirmation.
3. **Signals**: SIGINT, SIGTERM, SIGHUP and SIGQUIT are caught from before the mode command is sent until any rollback has returned; the display is reverted to 2d and `xrctl` exits `130`, also after a second Ctrl-C during the rollback.
4. **Any apply error** (timeout, missing, truncated or oversized reply) triggers a 2d write plus readback; the envelope reports `rolled_back:true|false`.
5. **Readback**: `mode`, `tint`, `refresh` and `brightness` read the state back and exit `1` with `READBACK_MISMATCH` (requested and actual values) when it differs.
6. **`restore`** always ends in 2d, whatever the snapshot says, and reads 2d back (exit `1` if not); it then puts back tint, refresh and brightness from the snapshot. A symlinked, unreadable, oversized (> 1 MiB) or corrupt snapshot is reported in `snapshot_warning` and never stops the 2d command. No licence is needed.
7. **Permissions**: macOS Input Monitoring denial exits `4` with a remediation hint; the XREAL One TCP path is still tried and both outcomes are reported. The Linux adapter maps `/dev/hidraw*` `EACCES` / `EPERM` to the same exit (unverified on physical hardware).

## Environment

| Variable | Meaning |
|---|---|
| `XRCTL_TCP_ENDPOINT=<ipv4>:<port>` | XREAL One control address (default `169.254.2.1:52999`). A host name or missing port exits `2`. |
| `XRCTL_TCP_IMU_ENDPOINT=<ipv4>:<port>` | XREAL One IMU stream (default: control host, port `52998`, only when the control port is `52999`). |
| `XRCTL_CONFIG_DIR=<dir>` | Licence cache directory (default `~/.config/xrctl`); `--config-dir` overrides it. |
| `XRCTL_LICENSE_KEY=<key>` | Activates this key on first use (the machine limit applies). |

## Exit Codes & CLI Reference

`xrctl --help` for humans, `xrctl --describe` for the JSON capability manifest.

- `0`: success
- `1`: runtime failure, readback mismatch, protocol error, confirmation timeout or failed stdout write
- `2`: invalid usage, non-TTY 3D switch without `--yes` / `--confirm-timeout`, unsupported refresh value, malformed endpoint, or upstream `--from-json` failure
- `3`: hardware absent or capability unsupported on this PID (nothing was sent)
- `4`: OS HID permission denied or symlink guard
- `5`: Pro licence required or invalid
- `130`: signal received; the display was reverted to 2d

## MCP

`xrctl mcp` serves JSON-RPC 2.0 over stdio (`protocolVersion` `2025-03-26`) with 11 tools, each carrying `title` / `readOnlyHint` / `destructiveHint` / `idempotentHint` / `openWorldHint` annotations, parameter descriptions, and a closed input schema: `list_xr_profiles`, `probe_xr_glasses`, `get_xr_status`, `read_wear_sensor`, `set_xr_mode`, `confirm_xr_mode`, `set_xr_tint`, `set_xr_refresh`, `set_xr_brightness`, `restore_xr_2d`, `sample_xr_imu`. Write tools default to `dry_run: true`. A live `set_xr_mode` to 3D arms the detached auto-revert (`confirm_timeout_s`, default 15) unless `yes: true`.

## License & Security

- License: proprietary Free Core + Polar.sh Pro. The commercial licence is `COMMERCIAL_LICENSE.md` in the public GitHub repository, where `LICENSE` is the MIT licence for the documentation, manifests and skill files.
- Security policy: [SECURITY.md](SECURITY.md)
