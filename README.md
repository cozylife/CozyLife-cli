# CLI Binaries

[中文说明](./README.zh-CN.md)

This directory contains the compiled CLI binaries. Use the binary for your OS and architecture directly from this directory.

[Connection setup](#agents-and-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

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
~/.config/cli/config.json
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
~/.config/cli/config.json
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
~/.config/cli/config.json
```

## Agents and Home Assistant

Run `init` with your CozyLife identity verification code. Set `CL_MCP_AUTH_TOKEN` to a separate secret shared with the client. Start the server and leave it running. On Linux x86-64, use `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` for cloud device access or replace `mcp serve` with `mcp localnet serve` for local discovery.

- **Same host and network namespace** — Use `http://127.0.0.1:8787/mcp`.
- **Another host or container** — Listen on a private address the client can reach and use `http://<server-private-address>:8787/mcp`. Inside a container, `127.0.0.1` usually points to the container itself.
- **Cloud deployment** — For cloud-only device access, you can run the server and agent on the same cloud host. For local discovery, keep `mcp localnet serve` on the device network and connect over a private network or an encrypted reverse proxy. Keep port `8787` off the public internet.

For the first connection test, ask the agent to call `cozylife_dpid_lookup` with `{"pid":"0GaoKo"}`. A successful call returns the matching `pid` and `dpids` without changing device state.

**Share the token only with trusted clients.** Client filters do not restrict what the token authorizes on the server.

- To query devices, add `cozylife_device_list` or `cozylife_device_get` only if you trust the agent and its model provider with device keys (`device_key`) and network addresses. Both tools can return these fields.
- To control devices, add `cozylife_device_set` or `cozylife_device_set_alias` as needed and confirm the target and action before execution.

### Hermes Agent

Set `CL_MCP_AUTH_TOKEN` to the same value as on the server in the Hermes Agent environment or in `~/.hermes/.env`. Merge the following into [`~/.hermes/config.yaml`](https://hermesagent.com/docs/user-guide/features/mcp), adjusting `url` for your deployment.

```yaml
mcp_servers:
  cozylife:
    url: "http://127.0.0.1:8787/mcp"
    headers:
      Authorization: "Bearer ${CL_MCP_AUTH_TOKEN}"
    tools:
      include: [cozylife_dpid_lookup]
      resources: false
```

Run `hermes mcp test cozylife` to check connectivity. This command can list every tool the server offers. Start a new session or run `/reload mcp` before testing which tools the agent can use.

### OpenClaw

Set the same `CL_MCP_AUTH_TOKEN` in the OpenClaw Gateway process environment. Merge the following into [`~/.openclaw/openclaw.json`](https://docs.openclaw.ai/gateway/config-extensions#mcp), using a `url` reachable from the Gateway.

```json
{
  "mcp": {
    "servers": {
      "cozylife": {
        "url": "http://127.0.0.1:8787/mcp",
        "transport": "streamable-http",
        "headers": { "Authorization": "Bearer ${CL_MCP_AUTH_TOKEN}" },
        "toolFilter": {
          "include": ["cozylife_dpid_lookup"]
        }
      }
    }
  }
}
```

Run `openclaw mcp doctor cozylife` to check the configuration. If the Gateway is running, test the model lookup in a new session. If it is stopped, run [`openclaw mcp probe cozylife --json`](https://docs.openclaw.ai/cli/mcp/registry) in a terminal with the same environment variable. With the configuration above, the `tools` list should contain only `cozylife__cozylife_dpid_lookup`.

### n8n

Both nodes were tested with self-hosted n8n 2.50.16. Set **Server Transport** to **HTTP Streamable** and **Authentication** to **Bearer Auth**. In the credential's **Bearer Token** field, enter the value of `CL_MCP_AUTH_TOKEN` without the `Bearer ` prefix.

- **Workflow** — Add [MCP Client](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-langchain.mcpclient/) after a trigger. Set **MCP Endpoint URL** to `http://127.0.0.1:8787/mcp`. Choose `cozylife_dpid_lookup` under **Tool**, set **Input Mode** to **JSON**, and enter `{"pid":"0GaoKo"}`. Execute the node and check `structuredContent.pid` and `structuredContent.dpids` in the output.
- **Agent** — Connect [MCP Client Tool](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.toolmcp/) to the **Tool** port of **AI Agent**. Enter the same address in **Endpoint**. Set **Tools to Include** to **Selected** and explicitly select `cozylife_dpid_lookup`. Ask the agent to look up model `0GaoKo` and check the tool result in the execution log.

For n8n in Docker, use an address reachable from the container. For n8n Cloud, use an endpoint such as `https://<domain>/mcp` reachable from the cloud.

### Claude Code

Set `CL_MCP_AUTH_TOKEN` in the terminal that launches Claude Code to the same value as on the server. Merge the following into [`.mcp.json`](https://code.claude.com/docs/en/mcp) at the project root, keeping the environment variable placeholder.

```json
{
  "mcpServers": {
    "cozylife": {
      "type": "http",
      "url": "http://127.0.0.1:8787/mcp",
      "headers": { "Authorization": "Bearer ${CL_MCP_AUTH_TOKEN}" }
    }
  }
}
```

Run `claude` in the project directory, review the `cozylife` server, and approve it. Check the connection and tools with `/mcp`, or run `claude mcp list` in a terminal. This configuration discovers all tools the server offers. Approve only the model lookup for the first test. Use [Claude Code permissions](https://code.claude.com/docs/en/permissions) to restrict other tools.

### Codex

**Connect to the server.** Set `CL_MCP_AUTH_TOKEN` in the environment that launches Codex and merge the following into [`~/.codex/config.toml`](https://developers.openai.com/codex/mcp/).

```toml
[mcp_servers.cozylife]
url = "http://127.0.0.1:8787/mcp"
bearer_token_env_var = "CL_MCP_AUTH_TOKEN"
enabled_tools = ["cozylife_dpid_lookup"]
```

Run `codex mcp get cozylife` to check the configuration. Start a new Codex session, inspect the tools with `/mcp`, then run the model lookup. The `enabled_tools` list applies only to this connection.

**Run local commands directly.** If you ran `init` with the installed executable, you can also start Codex in this repository and invoke the [device-operation skill](./.agents/skills/cozylife-device-cli-binary/SKILL.md) with `$cozylife-device-cli-binary`. It reads `bin` from `~/.config/cli/config.json` and runs device commands without a server. To use it in other projects, copy the entire `.agents/skills/cozylife-device-cli-binary` directory into `~/.agents/skills/` as described in the [Codex skills guide](https://developers.openai.com/codex/skills/).

### Hosted agents

Check that the platform can reach your endpoint and supports Streamable Hypertext Transfer Protocol and Bearer authentication. An encrypted reverse proxy must preserve the `/mcp` path and forward the `Authorization` header.

#### OpenAI Responses API

For the [OpenAI Responses API](https://developers.openai.com/api/docs/guides/tools-connectors-mcp/) (Application Programming Interface), set `CL_MCP_URL` to a reachable `https://<domain>/mcp` endpoint and `CL_MCP_AUTH_TOKEN` to the raw token in your application environment. Add this Python object to the request's `tools` list.

```python
import os

cozylife_tool = {
    "type": "mcp",
    "server_label": "cozylife",
    "server_url": os.environ["CL_MCP_URL"],
    "authorization": os.environ["CL_MCP_AUTH_TOKEN"],
    "allowed_tools": ["cozylife_dpid_lookup"],
    "require_approval": "always",
}
```

When the application receives an `mcp_approval_request`, show the user the tool and arguments for review and send their decision in an `mcp_approval_response`. Supply the token on each request.

#### Claude Messages API

The [Claude Messages API connector for Model Context Protocol](https://platform.claude.com/docs/en/agents-and-tools/mcp-connector) requires Anthropic to reach `CL_MCP_URL` over the public internet. Use an encrypted reverse proxy at `https://<domain>/mcp`. Set `CL_MCP_AUTH_TOKEN` to the raw server token, `ANTHROPIC_API_KEY` to your Anthropic key, and `ANTHROPIC_MODEL` to a model available to your account that supports the connector.

This example uses Anthropic's Python package (`anthropic`). Send `mcp_servers` and the matching `mcp_toolset` on every request. The example enables only model lookup.

```python
import os
from anthropic import Anthropic

response = Anthropic().beta.messages.create(
    model=os.environ["ANTHROPIC_MODEL"],
    max_tokens=512,
    betas=["mcp-client-2025-11-20"],
    messages=[{"role": "user", "content": "Call cozylife_dpid_lookup with pid 0GaoKo."}],
    mcp_servers=[{
        "type": "url",
        "name": "cozylife",
        "url": os.environ["CL_MCP_URL"],
        "authorization_token": os.environ["CL_MCP_AUTH_TOKEN"],
    }],
    tools=[{
        "type": "mcp_toolset",
        "mcp_server_name": "cozylife",
        "default_config": {"enabled": False},
        "configs": {"cozylife_dpid_lookup": {"enabled": True}},
    }],
)
for block in response.content:
    if block.type == "mcp_tool_result":
        print(block.is_error, block.content)
```

Check the `mcp_tool_result` block. A successful lookup has `is_error` set to `False` and returns model `0GaoKo`. If there is no result block, check whether the model called the tool.

### Home Assistant

1. Copy the `cozylife` directory from the [CozyLife custom integration](https://github.com/doit-open-org/hass_cozylife_with_cli). Check that the manifest is at `<home-assistant-config>/custom_components/cozylife/manifest.json`, then restart Home Assistant.
2. Go to **Settings → Devices & services → Add integration** and search for **CozyLife**. Enter the `/mcp` address reachable from Home Assistant and the value of `CL_MCP_AUTH_TOKEN` without the `Bearer ` prefix. The scan interval defaults to 30 seconds with a minimum of 5 seconds.
3. Check the devices and entities on the integration page. Both server modes use the same settings. The integration requires Model Context Protocol version `2026-07-28`. Home Assistant does not start or supervise the server.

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
