# Changelog — xrctl

## Head Tracker 0.2.4 (Mac app)

This version still includes xrctl 0.2.3.

- The view now follows your head. In 0.2.3 all three axes were reversed unless you used Invert axes.
- When the camera loses your face, the view stays where it is and continues from there when you turn back. Before, it jumped to the center, and "straight ahead" moved to wherever your head was found again.
- Camera tracking runs until you press Stop. Before, it ended after 20 seconds without a face.
- macOS no longer slows the app down while another app covers its window.
- The app remembers the settings of your last session.

## 0.2.3

- A licence key in `XRCTL_LICENSE_KEY` that Polar once refused is checked again. Before, a key that Polar had restored kept being rejected without another request to Polar.
- **xrctl Head Tracker**, the first public build of the Mac app. It sends head angles in OpenTrack's UDP format, from the Mac's camera or from supported glasses, to software on the same Mac.

## 0.2.2

- `xrctl license activate` checks that a Polar key belongs to xrctl before it requests a device seat.
- `--help` shows the price and the checkout link.
- If a reader paused while the pipe was full, Ctrl+C could leave `xrctl imu --stream` waiting for output and eventually report `OUTPUT_FAILED`. With the XREAL Air simulator, SIGINT and SIGTERM now stop the stream with complete JSON lines before the reader resumes. A closed pipe still returns exit code 1.

## 0.2.1

- **MCP `2025-03-26` Tool Metadata & Schema Cleanup**: Upgraded `xrctl mcp` to `protocolVersion: "2025-03-26"`, added `annotations.title` across all 11 tools, removed top-level `oneOf` from `set_xr_tint` (keeping runtime mutual-exclusion between `level` and `percent`), documented every tool parameter (including `fixture`/`sim`), and expanded tool descriptions with return-shape, Pro-licence, and auto-revert details.
- **macOS Deployment Target Fix**: Rebuilt and shipped with `-mmacosx-version-min=14.0` (`minos 14.0`).

## 0.2.0

Nothing in this release has been verified on physical glasses. Unless noted, each change below was tested against fixtures, the simulator, a loopback XREAL One TCP mock, interposed HID seams or a loopback licence fake.

### Display safety
- `restore` always targets 2d, whatever the snapshot holds, reads 2d back (exit 1 `READBACK_MISMATCH` when it is not), needs no licence, and then puts back tint, refresh and brightness from the snapshot. A symlinked, unreadable, oversized (> 1 MiB) or corrupt snapshot is reported in `snapshot_warning` and no longer stops the command. MCP `restore_xr_2d` does the same.
- The first pre-change snapshot is kept: later `mode`, `tint`, `refresh` and `brightness` writes no longer overwrite it with the already-changed state (`snapshot_kept` in `mode` output); `restore` consumes it.
- Any error after `set_mode` is sent (timeout, missing, truncated or oversized reply) now takes the rollback path (2d write plus readback) and the envelope reports `rolled_back`. XREAL TCP replies are read into a buffer sized from the frame length (4..65536 bytes) instead of a fixed 256 bytes.
- SIGINT, SIGTERM, SIGHUP and SIGQUIT are caught from before `set_mode` is sent until the rollback has returned, including while the reply or the readback is in flight; `xrctl` exits 130 after the 2d readback, also after a second Ctrl-C during the rollback.
- New detached auto-revert for callers without a TTY: `mode <3d> --confirm-timeout N` starts a `fork` + `setsid` child of the same binary (token files in the state directory, nothing persistent) that reverts to 2d after N s unless `xrctl confirm` or MCP `confirm_xr_mode` cancels it. It still reverts when the parent is killed with SIGKILL. `confirm` reports `WATCHDOG_EXPIRED` when the revert already fired. `--yes` still means no auto-revert; `--yes` together with `--confirm-timeout` is a usage error.
- TTY confirmation discards type-ahead (`tcflush`) once the switch is read back and only then prints the prompt on stderr; `mode 2d` never waits for confirmation.
- `tint`, `refresh` and `brightness` compare the readback and exit 1 `READBACK_MISMATCH` with the requested and actual values; `refresh` now takes its snapshot before writing.

### Device support
- One PID-keyed device table drives the fixtures, the simulator and the live HID and TCP adapters. `profiles`, `--describe`, `probe` and MCP `list_xr_profiles` carry the per-PID matrix (`support`, `commands`); every row is `unverified`.
- An unknown PID is read-only: `probe` and `status` for XREAL and VITURE, `probe-only` for Rokid and RayNeo. Every capability refusal exits 3 `CAPABILITY_UNSUPPORTED` before any byte is written (some exited 2 before). Rokid mode, tint, refresh and brightness (USB control transfers), RayNeo state and mode, and VITURE IMU are refused instead of sending a frame first, including for `status` and `mode --dry-run`.
- XREAL HID replies must echo the request id and the command id, so an unsolicited report is never taken as the answer; VITURE replies zero-padded to a 64-byte report are accepted.
- HID frames are built by a core codec (`codec_hid.c`) shared by the macOS and Linux adapters and tested byte for byte.

### Licence (commercial edition)
- `--fixture` and `--sim` runs never need a licence; live hardware writes and live `imu` still do.
- A cache older than the 14-day grace is re-validated online with the stored activation id and `validated_at` is refreshed. The licence becomes inactive only on a non-granted answer or when offline past the grace. A cache without both key and activation id is inactive; a `validated_at` more than 5 minutes in the future is not trusted for offline use, so the licence is validated online again.
- Activating the key that is already cached on this machine validates the stored activation instead of taking another seat; `validate` never overwrites the activation id.
- `XRCTL_LICENSE_KEY` now activates the key, so the machine limit applies.
- `license deactivate` accepts HTTP 204; `--force` never deletes a cache reached through a symlink.
- `XRCTL_POLAR_API_URL` and `XRCTL_POLAR_ORG_ID` are read only by test builds. The cache file is written with mode 0600.

### IMU
- `--stream` runs until `--count`, `--duration-ms` (wall-clock) or SIGINT / SIGTERM, without the hidden 5000-sample cap; `--stream` alone streams until interrupted (it stopped after 10 samples). With `--json`, a `--count` above 1024 is a usage error that names the maximum instead of silently dropping samples.
- Orientation integrates dt from the sample timestamps instead of a fixed 1 ms; the simulator paces samples at the profile rate.
- The XREAL One TCP IMU stream uses one connection per stream and keeps frames that arrive split across reads; `dropped` is reported on each stream line and in the summary. The macOS HID adapter decodes every input report queued in one run-loop pass, not only the last (a code change that the tests cannot exercise without a device).

### I/O, JSON and transports
- SIGPIPE is ignored and device and licence sockets set `SO_NOSIGPIPE` / `MSG_NOSIGNAL`; a failed stdout write exits 1 `OUTPUT_FAILED`.
- The JSON lexer rejects `\u0000` and invalid UTF-8; output escaping turns invalid bytes into U+FFFD; truncated messages end on a code-point boundary; output that would exceed 1 MiB is replaced by a short valid error envelope.
- XREAL TCP `get_state`: a missing `mode` or an out-of-range field is `PROTOCOL_ERROR`; fields the device does not report are `null`, never defaults; values are range-checked before narrowing.
- When HID access is denied the XREAL One TCP path is still tried and both outcomes are reported. A malformed `XRCTL_TCP_ENDPOINT` or `XRCTL_TCP_IMU_ENDPOINT` exits 2 `INVALID_ENDPOINT` and says what is expected; both variables are documented in `--help`.

### MCP
- 11 tools (new: `confirm_xr_mode`), each with `annotations` (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`), `additionalProperties: false` and min / max / enum limits.
- An unknown tool is -32602. A NUL byte or invalid UTF-8 in a line is -32700 and does not affect the next line; a line over 1 MiB gets exactly one -32600 error; string ids over 1024 bytes, boolean and object ids are -32600.
- `set_xr_tint` takes `level` 0..3 or `percent` 0..100, the same units as the CLI; `set_xr_mode` gains `yes` and `confirm_timeout_s` and arms the detached auto-revert for a live 3D switch.

### CLI
- Over-long `--snapshot-dir` (over 511 bytes) and `--key` (over 127 bytes) are usage errors instead of being cut. Unknown flags, including `--transport`, `--width`, `--height` and `--list`, exit 2 and name the flag. `--confirm-timeout 0` is rejected. Snapshot warnings name the actual problem (permission, size, missing vendor field).

### Tests
- New C suites: display safety, device table and byte-for-byte HID frames, licence (loopback fake with different activate and validate answers), MCP edges. The e2e suite runs in a hermetic sandbox (allowlisted environment, temporary HOME, TMPDIR and config, loopback XREAL mock), waits for readiness markers instead of sleeping, and no longer writes `/private/tmp/xrctl_snapshot.json`.
- Test builds (`-DXRCTL_TEST_HOOKS`) no longer create the OS HID adapter, so no test opens a HID device, whatever the host's Input Monitoring setting; `XRCTL_TEST_HID=denied` fakes the permission denial. Live-path checks that accepted exit 3 or 4 now expect exactly 3, or exactly 4 with the fake.

## 0.1.0 (Milestone M2)
- Implemented 4-vendor USB-HID discovery (`IOKit/hid` + `IOHIDCheckAccess` on macOS, `hidraw` on Linux) and XREAL One link-local TCP (`169.254.2.1:52999`/`52998`, `XRCTL_TCP_ENDPOINT`).
- Implemented clean-room wire codecs (XREAL `0xFD` CRC32 & BE TCP framing, VITURE `0xFF 0xFE` CRC16-CCITT, Rokid `0x11`, RayNeo `99 65 40 00`) with checked-in binary trace fixtures and loopback TCP mock tests.
- Implemented `mode` 2D/3D SBS switching with non-TTY `--yes` guard, `lstat` symlink-guarded atomic snapshots, readback verify, `sigaction(sa_flags=0)` 15s auto-revert to `2d`, `restore`, `tint`, `refresh`, `brightness`, `wear`, and 1000Hz `imu` Mahony quaternion fusion in a 1024-slot O(1) ring buffer.
- Added strict RFC 8259 JSON parser, dynamic `--describe` manifest, `--from-json -` composability, `profiles`, stdio JSON-RPC 2.0 `mcp` server, Polar.sh licensing (`-DOSS_EDITION` offline seam), and Trinity packaging (`SKILL.md`, `server.json`, Homebrew, Polar listing, `package_release.sh`).
