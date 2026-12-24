# Security Policy — xrctl

## Reporting a Vulnerability
Report security vulnerabilities privately via GitHub Security Advisories on `https://github.com/raydeoliveira/xrctl`.

## Security & Hardware Safety Model
- **C17 memory safety**: Compiled with `-Wall -Wextra -Werror -Wpedantic -Wshadow -Wconversion` and tested under AddressSanitizer and UndefinedBehaviorSanitizer (`make test`).
- **Bounded buffers**: HID reports and IMU ring buffers have fixed capacity; link-local TCP replies (`169.254.2.1:52999`) are read into a buffer sized from the frame header and limited to 4..65536 bytes; JSON input and output are limited to 1 MiB and must be valid UTF-8.
- **Rollback safety**: 2D/3D SBS mode transitions keep the first pre-change snapshot, read the mode back, hold INT/TERM/HUP/QUIT until any rollback has returned, and auto-revert to `2d` (TTY prompt, or a detached `fork` + `setsid` watchdog for callers without a TTY). Nothing persistent is installed: no LaunchAgent, LaunchDaemon or login item.
- **License activation**: activating a key sends the key and this computer's name to Polar.sh, which shows the name next to the device seat. A key in `XRCTL_LICENSE_KEY` activates on first use. After that, Pro works offline for 14 days between checks. The answer is stored in `~/.config/xrctl/license.json`, which only your user account can read.
- **Hardware status**: nothing has been verified on physical glasses; see the per-PID matrix in `README.md`.
