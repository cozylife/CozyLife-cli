---
name: cozylife-device-cli-binary
description: Operate Cozylife devices through the installed CLI binary recorded in ~/.config/cli/config.json. Use when Codex needs to initialize or refresh a local CLI token, list or query devices, read device status or logs, or control a device with device set, without a source checkout. Trigger on device-control intent such as turning a switch, light, plug, or outlet on or off, setting a DPID or device property, querying device status or logs, or initializing the local CLI token. Chinese triggers include 控制设备、开灯、关灯、开关设备、设置设备属性、查询设备、查看设备状态、设备日志、初始化 token.
---

# Cozylife Device CLI Binary

## Overview

Use only the installed CLI executable recorded in `~/.config/cli/config.json`. Do not search for a source repository, use a wrapper script, resolve `cli` from `PATH`, run source code, or build a replacement binary.

## Resolve The CLI Binary First

Do this before every CLI operation, including `init`, `doctor`, and `version`:

1. Resolve `~/.config/cli/config.json` against the current user's home directory.
2. Read the file as JSON with a structured JSON parser or the agent's structured file-reading capability. Read only the top-level `bin` key; never print or expose the whole config because it can contain a token.
3. Require `bin` to be a non-empty string. Expand a leading `~` against the current user's home directory when present.
4. Require the resolved path to be a regular executable file.
5. Invoke that exact path, quoted as one shell argument. In the examples below, `<cli-bin>` means this resolved path; do not run the literal placeholder.

If any check fails, stop and report the exact config path or binary path that failed validation. Do not fall back to another executable.

## Workflow

1. Resolve and validate `<cli-bin>` using the procedure above.
2. Use the default config for persistent login and normal device operations. Pass `--config <path>` only when the user explicitly requests another runtime config.
3. Handle authentication before device commands.
   - `init` requires `CL_AUTH_CODE`.
   - Never invent an authentication code or claim initialization succeeded without running the command.
   - If a command reports that no token exists, run `init` only when the user supplied the authentication code; otherwise report what is required.
4. Map the user's intent to the smallest command:
   - Initialize token: `<cli-bin> init`
   - List devices and groups: `<cli-bin> device ls`
   - Read one device: `<cli-bin> device get <device-id>`
   - Control a device: `<cli-bin> device set <device-id> '{"1":1}'`
   - Read DPID logs: `<cli-bin> device log <device-id> --dpid 1`
5. For product-language control requests, read `references/common-dpid-quickref.md` before constructing a payload. Confirm the device family, DPID, write direction, data type, and allowed value. If the mapping is absent or ambiguous, do not guess; ask for the DPID specification or a supported payload.
6. Use default text output for direct reading. Add `--output json` for structured parsing. In JSON mode, parse `result` first, then inspect `data`; failures use `{"result":0,"data":{"error":"..."}}`.

## Command Rules

- `device ls` accepts `--page`, `--count`, `--platform`, and `--version`.
- `device get` accepts one `<device-id>` plus optional `--timestamp`, `--platform`, and `--version`.
- `device set` requires `<device-id>` and a JSON object payload. Keys must be numeric DPID strings such as `{"1":1,"2":0}`.
- `device log` requires at least one `--dpid`; it also accepts `--page`, `--page-count`, `--start-timestamp`, and `--end-timestamp`.
- All `device` subcommands require a saved token.
- Quote the resolved binary path and JSON payload separately.

## Safety Rules

- Before `device set`, identify the target device unambiguously and read its current state when identity or DPID support is uncertain.
- Never write a DPID marked read-only or report-only.
- The same DPID can mean different things for different product families; do not reuse a mapping solely because the number matches.
- Do not disclose tokens, authentication codes, or the complete runtime config.
- For complex string payloads or an absent product family, stop instead of improvising.

## Troubleshooting

- Run `<cli-bin> doctor` for config, token-presence, API-domain, or connectivity problems.
- Run `<cli-bin> <command> --help` when exact flags are unclear.
- Read `references/cli-usage.md` for direct-binary examples and common errors.
- Read `references/control-examples.md` for common writable payloads.
