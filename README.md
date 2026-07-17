# CLI Binaries

[中文说明](./README.zh-CN.md)

This directory contains the compiled CLI binaries. Use the binary for your OS and architecture directly from this directory.

## File Names

Artifacts use this naming pattern:

```text
<goos>-<goarch>_<binary>
<goos>-<goarch>_<binary>.exe
```

Examples:

- `linux-amd64_cli`
- `linux-arm64_cli`
- `darwin-amd64_cli`
- `darwin-arm64_cli`
- `windows-amd64_cli.exe`
- `windows-arm64_cli.exe`

Choose the binary that matches your OS and CPU architecture. The examples below use `amd64`.

## Before You Start

How to get `CL_AUTH_CODE`:

- Open the CozyLife App
- Go to account information
- Copy `Identity Verification Code`
- This code is valid for 12 hours

Common environment variables:

- `CL_AUTH_CODE` for `init`
- `CL_OUTPUT` for `text` or `json`
- `CL_LOCALE` for `en` or `zh`
- `CL_HTTP_TIMEOUT_SECONDS`
- `CL_DEFAULT_PLATFORM`
- `CL_DEFAULT_VERSION`
- `CL_MCP_LISTEN` for `mcp serve`
- `CL_MCP_AUTH_TOKEN` for `mcp serve`

## Linux

Run from inside `dist/`:

```bash
./linux-amd64_cli version
./linux-amd64_cli doctor
```

Set environment variables:

```bash
export CL_AUTH_CODE=your_auth_code
export CL_OUTPUT=json
export CL_LOCALE=en
```

Initialize token:

```bash
./linux-amd64_cli init
```

Common commands:

```bash
./linux-amd64_cli device ls
./linux-amd64_cli device get 685771977cb94c4e4093
./linux-amd64_cli device set 685771977cb94c4e4093 '{"1":1}'
./linux-amd64_cli device set-alias 685771977cb94c4e4093 switch_on_all
./linux-amd64_cli device log 685771977cb94c4e4093 --dpid 1 --dpid 2
./linux-amd64_cli doctor --output json
./linux-amd64_cli mcp serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
./linux-amd64_cli mcp localnet serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
```

Default config path:

```text
${XDG_CONFIG_HOME:-~/.config}/cli/config.json
```

## macOS

Run from inside `dist/`:

```bash
./darwin-amd64_cli version
./darwin-amd64_cli doctor
```

If you use Apple Silicon, replace it with `./darwin-arm64_cli`.

Set environment variables:

```bash
export CL_AUTH_CODE=your_auth_code
export CL_OUTPUT=json
export CL_LOCALE=en
```

Initialize token:

```bash
./darwin-amd64_cli init
```

Common commands:

```bash
./darwin-amd64_cli device ls
./darwin-amd64_cli device get 685771977cb94c4e4093
./darwin-amd64_cli device set-alias 685771977cb94c4e4093 switch_on_all
./darwin-amd64_cli doctor
./darwin-amd64_cli mcp serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
```

Default config path:

```text
~/Library/Application Support/cli/config.json
```

## Windows

Use the binary from inside `dist\`.

PowerShell:

```powershell
.\windows-amd64_cli.exe version
.\windows-amd64_cli.exe doctor
```

Set environment variables in PowerShell:

```powershell
$env:CL_AUTH_CODE = "your_auth_code"
$env:CL_OUTPUT = "json"
$env:CL_LOCALE = "en"
```

Set environment variables in Command Prompt:

```bat
set CL_AUTH_CODE=your_auth_code
set CL_OUTPUT=json
set CL_LOCALE=en
```

Initialize token:

```powershell
.\windows-amd64_cli.exe init
```

Common commands:

```powershell
.\windows-amd64_cli.exe device ls
.\windows-amd64_cli.exe device get 685771977cb94c4e4093
.\windows-amd64_cli.exe device set-alias 685771977cb94c4e4093 switch_on_all
.\windows-amd64_cli.exe doctor --output json
.\windows-amd64_cli.exe mcp serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
```

Default config path:

```text
%AppData%\cli\config.json
```

## Command Summary

Top-level commands:

- `init`
- `doctor`
- `version`
- `device ls`
- `device get <device-id>`
- `device set <device-id> <json-payload>`
- `device set-alias <device-id> <alias-key>`
- `device log <device-id> --dpid <id>`
- `mcp serve`
- `mcp localnet serve`

Useful global flags:

- `--config <path>`
- `--debug info|debug|trace`
- `--output text|json`
- `--verbose`
