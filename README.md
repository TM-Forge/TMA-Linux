# TMA-Linux — Time Mini App

Shared Chromium display shell for TMOS Linux applications.

## Overview

TMA is the single Wayland shell binary used by TMG-Linux, TML-Linux and TMS-Linux. One build is produced on GitHub Actions and published as a release; the other apps fetch that release instead of building Chromium themselves.

## Features

- Chromium `content_shell` + Views shell, Wayland only.
- Runtime URL selection: `tma URL`, `tma --open-url URL`, `tma --open-url=URL`.
- Per-app identity: `--app-id ID` for Wayland `app_id`, instance lock and activation socket.
- Runtime window floor: `--size WxH`.
- Duplicate-launch activation: `tma --activate`.
- Shared network allowlist, Spotify login filter, Widevine/CDM support and TMS KMS preview/overlay bridge.
- Reproducible Chromium pin in `CHROMIUM_VERSION`.

## Requirements

- Linux x86_64 with a Wayland session.
- GitHub Actions runner for builds (`ubuntu-24.04`).
- Node.js 18+ only for packaging metadata scripts.
- Chromium build dependencies installed by the workflow.

## Run

```bash
./tma --version
./tma --open-url https://example.com
./tma --app-id TMG --size 1280x720 --open-url http://127.0.0.1:8652/
```

## Build on GitHub

All release builds run in GitHub Actions; no local Chromium build is required for dependent apps.

- Repository: `https://github.com/TMOS-Ecosystem/TMA-Linux`
- Workflow: `.github/workflows/build-release.yml`
- Trigger: `workflow_dispatch` or a `v*` tag push.
- Output asset: `tma-linux-<version>.tar.gz` (+ `.sha256`).

## Release assets

`tma-linux-<version>.tar.gz` contains the staged TMA runtime at the archive root with a top-level `tma-linux-<version>/` directory:

- `tma`, `content_shell.pak`, `icudtl.dat`
- `snapshot_blob.bin`, `v8_context_snapshot.bin`
- `libvulkan.so.1`
- optional Widevine sidecar files when available

## Configuration

`tma.conf` defines the compiled default identity and startup target (`app_name`, `app_id`, `version`, `startup`, `min_width`, `min_height`). Runtime arguments can override URL, app id and window size.

| Variable | Default | Description |
|---|---|---|
| `TMA_OUT` | `$CHROMIUM_SRC/out/Default` | GN output directory used by the build workflow. |
| `CHROMIUM_SRC` | `$HOME/chromium/src` | Chromium checkout path. |
| `TMOS_APP_WORK_ROOT` | workflow temp dir | Staging root for `TMA/stage`. |

## Related repositories

- [TMB-Linux](https://github.com/TMOS-Ecosystem/TMB-Linux)
- [TMG-Linux](https://github.com/TMOS-Ecosystem/TMG-Linux)
- [TML-Linux](https://github.com/TMOS-Ecosystem/TML-Linux)
- [TMS-Linux](https://github.com/TMOS-Ecosystem/TMS-Linux)
- [TMSystem](https://github.com/TMOS-Ecosystem/TMSystem)

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
