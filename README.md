# CozyLife Command Line Interface

[简体中文](./README.zh-CN.md)

This repository contains prebuilt CozyLife Command Line Interface executables for Linux, macOS, and Windows. Download the file for your system and run it directly. You do not need to install Go or build from source.

[Connection setup](#agents-and-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

**Web apps** · [ChatGPT on the web](#chatgpt-on-the-web) · [Google Gemini](#google-gemini) · [Claude.ai](#claudeai) · [Perplexity](#perplexity) · [Mistral Vibe Work](#mistral-vibe-work) · [Open WebUI](#open-webui)

## Features

- Exchange an identity verification code from the CozyLife app for an account token saved locally.
- List your devices and device groups, check device information and state, and read property history.
- Control devices with a JavaScript Object Notation (JSON) object or a predefined action alias.
- Check configuration and cloud connectivity with `doctor`, and inspect build information with `version`.
- Read results as text or use structured output in scripts.
- Run a Model Context Protocol server to make these operations available to compatible clients. The optional `localnet` mode adds local network discovery and device state updates.

The `device` commands use the CozyLife cloud service and require a saved account token. For local network discovery, run `mcp localnet serve`. Separate `device` commands continue to use the cloud while the server is running.

## Choose an executable

Run the commands from the directory containing the executables: `dist/` in a source checkout, or the root of this distribution repository.

- Linux, x86-64: `linux-amd64_cli`
- Linux, ARM64: `linux-arm64_cli`
- Linux, 32-bit x86: `linux-386_cli`
- Linux, 32-bit ARM: `linux-arm_cli`
- macOS, Intel: `darwin-amd64_cli`
- macOS, Apple Silicon: `darwin-arm64_cli`
- Windows, x86-64: `windows-amd64_cli.exe`
- Windows, ARM64: `windows-arm64_cli.exe`
- Windows, 32-bit x86: `windows-386_cli.exe`

Choose the file for your operating system and processor architecture. Filenames use `<goos>-<goarch>_cli`, with an `.exe` suffix on Windows.

## Install with a script

### One-line download and install

Install Git first, then run the command from a directory that does not already contain a `CozyLife-cli` folder. It downloads the distribution repository and runs the installer for your system.

**Publication prerequisite:** `install.sh` and `install.ps1` must be published to this repository's `main` branch before the online commands below will work. At the time of this documentation update, both scripts are local additions and their download addresses return `404`. Until they are published, use the local installation commands below with these files.

Linux and macOS (Bash):

```bash
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli && bash ./CozyLife-cli/install.sh
```

Windows (Windows PowerShell 5.1 or PowerShell 7):

```powershell
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli; if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File .\CozyLife-cli\install.ps1 }
```

After installation, follow the printed instructions to add the installation directory to `PATH`. Account initialization is described below.

### Install from a local download

Download [install.sh](./install.sh) (Linux/macOS) or [install.ps1](./install.ps1) (Windows) and the executable for your system into the same directory, or clone this repository. The scripts select the bundled executable automatically and run `version` before replacing an existing installation. They do not download files, initialize an account, start a service, or edit `PATH` or shell startup files.

Linux and macOS (Bash):

```bash
bash ./install.sh && export PATH="$HOME/.local/bin:$PATH" && cozylife version
```

The default executable path is `~/.local/bin/cozylife`. To keep the command available in new terminals, add the printed `export PATH=...` line to `~/.bashrc` (Bash), `~/.bash_profile` (Bash login shells), or `~/.zshrc` (Zsh). For a custom directory, use `bash ./install.sh --install-dir "$HOME/tools/cozylife/bin"` and add that directory to `PATH`. Run without `sudo` for a user installation.

Windows (Windows PowerShell 5.1 or PowerShell 7):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1; if ($LASTEXITCODE -eq 0) { $env:Path = "$env:LOCALAPPDATA\CozyLife\bin;$env:Path"; cozylife version }
```

The default executable path is `%LOCALAPPDATA%\CozyLife\bin\cozylife.exe`. Add its directory to your user `Path` in Windows Environment Variables for new terminals. For a custom directory, use `.\install.ps1 -InstallDir "$HOME\tools\cozylife\bin"`. If local execution policy blocks the script, review it and run `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`; this applies to that process only, and organization policy may still prevent execution. Administrator access is not needed for the default directory.

Use `bash ./install.sh --help` or `.\install.ps1 -Help` for options. Run the script again with the same installation directory to update the executable; on Windows, stop any running copy first. Account configuration stays at the paths documented below. After installation, replace the platform-specific executable in the following examples with `cozylife` (or its full installed path). Use that installed executable for `init` so the saved `bin` path points to the installation. Existing accounts only need `init` again if they need to update that saved path.

## Initialize your account

Open account information in the CozyLife app and copy the identity verification code into `CL_AUTH_CODE`. If the code has expired, get a new one. Replace `your_auth_code` before running `init`.

### Linux

For x86-64, run the commands below. For another architecture, replace the executable filename.

```bash
chmod +x ./linux-amd64_cli
./linux-amd64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=en
./linux-amd64_cli init
unset CL_AUTH_CODE
./linux-amd64_cli doctor
./linux-amd64_cli device ls
```

### macOS

For Apple Silicon, run the commands below. On an Intel Mac, use `./darwin-amd64_cli`.

```bash
chmod +x ./darwin-arm64_cli
./darwin-arm64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=en
./darwin-arm64_cli init
unset CL_AUTH_CODE
./darwin-arm64_cli doctor
./darwin-arm64_cli device ls
```

### Windows PowerShell

For x86-64, run the commands below. For another architecture, replace the executable filename.

```powershell
.\windows-amd64_cli.exe version
$env:CL_AUTH_CODE = "your_auth_code"
$env:CL_LOCALE = "en"
.\windows-amd64_cli.exe init
Remove-Item Env:CL_AUTH_CODE
.\windows-amd64_cli.exe doctor
.\windows-amd64_cli.exe device ls
```

In Command Prompt, set the variables with `set CL_AUTH_CODE=your_auth_code` and `set CL_LOCALE=en`. After initialization, clear the verification code with `set CL_AUTH_CODE=`.

After a successful `init`, the configuration contains your account token and the current executable's absolute path in the `bin` field. Later commands reuse the token. You can run `version` and `doctor` before initialization too; `doctor` will report the missing token.

## Device commands

These examples use the Linux x86-64 executable. On macOS or Windows, replace it with the file for your system. Replace `DEVICE_ID` with a device identifier from `device ls`.

List devices and groups, inspect one device, and read property history:

```bash
./linux-amd64_cli device ls --page 1 --count 50 --output json
./linux-amd64_cli device get DEVICE_ID --output json
./linux-amd64_cli device log DEVICE_ID --dpid 1 --dpid 2 --page 1 --page-count 20
```

Pass at least one `--dpid` to `device log`, repeating the flag to read multiple properties. You can also set `--start-timestamp` and `--end-timestamp`.

Each property has a Data Point Identifier. Its meaning, writable values, and read/write permissions vary by device type and product model. Check these before sending a control command.

The Bash commands below **change device state**. The payload `{"1":1}` illustrates the syntax; whether it turns a device on depends on the device's property definitions. Use `switch_on_all` only if the device supports its predefined payload.

```bash
./linux-amd64_cli device set DEVICE_ID '{"1":1}'
./linux-amd64_cli device set-alias DEVICE_ID switch_on_all
```

Payload keys must be numeric strings. Windows shells handle quotes differently, so the Bash object syntax above may need adjustment. In PowerShell, an alias avoids object quoting if your device supports it:

```powershell
.\windows-amd64_cli.exe device set-alias DEVICE_ID switch_on_all
```

The read commands `device ls`, `device get`, and `device log` support timeout and retry options:

```bash
./linux-amd64_cli device get DEVICE_ID --timeout 15s --retry 0
```

`--retry` sets the number of additional attempts. To allow retries for `device set`, pass `--retry-write`. These retry flags are unavailable for `device set-alias`. Check each command's `--help` for its options.

## Configuration and output

Default configuration paths:

- Linux and macOS: `~/.config/cli/config.json`
- Windows: `%USERPROFILE%\.config\cli\config.json` (PowerShell: `$HOME\.config\cli\config.json`)

To use another configuration file, pass `--config <path>`. Keep the path the same when initializing the account, running commands, or starting the server:

```bash
./linux-amd64_cli --config ./cozylife-config.json init
./linux-amd64_cli --config ./cozylife-config.json device ls
```

Set `CL_AUTH_CODE` again before initializing this configuration. Keep the file private because it contains your account token.

Supported global flags in this distribution:

- `--config <path>`: select the configuration file.
- `--output text|json`: select readable or structured output.
- `--verbose`: enable verbose logs.
- `--help`: show usage.

This release does not support `--debug`. Use `--verbose` for detailed logs.

Environment variables:

- `CL_AUTH_CODE`: identity verification code for `init`.
- `CL_OUTPUT`: `text` or `json`.
- `CL_LOCALE`: `en` or `zh`, affecting help text and request language.
- `CL_HTTP_TIMEOUT_SECONDS`: cloud request timeout in seconds.
- `CL_DEFAULT_PLATFORM`, `CL_DEFAULT_VERSION`: cloud request platform and version.
- `CL_MCP_LISTEN`: listen address for either server mode.
- `CL_MCP_AUTH_TOKEN`: client access token for either server mode.

Successful structured output contains `"result": 1` and a `data` field. On failure, the command returns `"result": 0` and `data.error`, then exits with a nonzero status. Device commands may also include `meta` with error codes and attempt information.

Check the exit status before parsing the output: argument parsing errors can be plain text.

## Model Context Protocol server

Start this optional service when a compatible client needs to call CozyLife tools. Other command line operations do not need a background service.

Both modes below use the same port, so start one at a time. Set `CL_MCP_AUTH_TOKEN` to your own access token before starting the server.

Cloud service mode:

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp serve --listen 127.0.0.1:8787
```

Local network mode:

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp localnet serve --listen 127.0.0.1:8787
```

Local network mode adds device discovery, the `cozylife_localnet_list` tool, and state updates. Run the server on the same local network as the devices. Device queries and control commands can use a local connection, with cloud fallback where available. Account device lists and history still require cloud access.

PowerShell example for cloud service mode:

```powershell
$env:CL_MCP_AUTH_TOKEN = "replace-with-your-access-token"
.\windows-amd64_cli.exe mcp serve --listen 127.0.0.1:8787
```

Client configuration:

- Transport: Streamable Hypertext Transfer Protocol.
- Address: `http://127.0.0.1:8787/mcp`.
- Request header: `Authorization: Bearer <your-access-token>`.
- Legacy Server-Sent Events endpoints: `/sse` and `/sse/message`.

The client access token is separate from `CL_AUTH_CODE` and the saved CozyLife account token. Set it when starting the server and configure clients to send the same value. Cloud device operations that require account authorization still need the credentials saved by `init`, even if the server has already started successfully.

The examples listen only on the local machine. To connect from another machine, use `--listen 0.0.0.0:8787` and the server's actual address. If neither `--listen` nor `CL_MCP_LISTEN` is set, the server listens on `0.0.0.0:8787`.

The server has no built-in Transport Layer Security. Use a reverse proxy with encryption for access over an untrusted network.

In another Bash terminal, set `CL_MCP_AUTH_TOKEN` to the same value and check the tool list:

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
curl --fail-with-body --silent --show-error \
  http://127.0.0.1:8787/mcp \
  -H "Authorization: Bearer $CL_MCP_AUTH_TOKEN" \
  -H 'Accept: application/json, text/event-stream' \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

Cloud service mode returns eight tools: `cozylife_init`, `cozylife_doctor`, `cozylife_device_list`, `cozylife_device_get`, `cozylife_device_log`, `cozylife_device_set`, `cozylife_device_set_alias`, and `cozylife_dpid_lookup`.

The server returns status `401` if credentials are missing or incorrect. Press `Ctrl+C` to stop the foreground server.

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

### ChatGPT on the web

To query or control devices in a chat, connect ChatGPT to the CozyLife Model Context Protocol server. Installing the local skill from this repository alone leaves ChatGPT without a connection to your devices.

[OpenAI lists full read and write support](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt) for Business, Enterprise, and Edu workspaces. Only admins and owners can create connections on Business. Enterprise and Edu admins can also grant this permission to selected members. The current Plugins page does not require you to enable Developer Mode first.

#### Test one account with Secure MCP Tunnel

**Keep this connection private.** The tunnel client sends a fixed Bearer token to CozyLife. Anyone who can use this connection can act on the same CozyLife account. Restrict access to both the tunnel and the plugin. Do not share or publish this plugin.

1. On a Linux x86-64 server, [initialize your account](#initialize-your-account). Follow the [server instructions](#model-context-protocol-server) to set a separate `CL_MCP_AUTH_TOKEN`. Run `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` and leave it running. Keep port `8787` off the public internet.
2. Follow the [Secure MCP Tunnel guide](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels) to install `tunnel-client`. Create a tunnel in [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) and associate it with your ChatGPT workspace. Creation requires **Tunnels Read + Manage**. Selecting and running the tunnel requires **Tunnels Read + Use**.
3. Open a second Bash terminal on the same server. Enter the tunnel identifier, your [OpenAI runtime key](https://platform.openai.com/settings/organization/api-keys), and the raw token from step 1 when prompted. Leave this terminal running.

   ```bash
   read -rp 'OpenAI tunnel_id: ' CONTROL_PLANE_TUNNEL_ID
   read -rsp 'OpenAI runtime key: ' CONTROL_PLANE_API_KEY && echo
   read -rsp 'CozyLife CL_MCP_AUTH_TOKEN: ' CL_MCP_AUTH_TOKEN && echo
   export CONTROL_PLANE_TUNNEL_ID CONTROL_PLANE_API_KEY
   export MCP_SERVER_URL='http://127.0.0.1:8787/mcp'
   export MCP_OAUTH_DISCOVERY=disabled
   export CL_MCP_AUTH_HEADER="Bearer ${CL_MCP_AUTH_TOKEN:?}"
   export MCP_EXTRA_HEADERS='Authorization: env:CL_MCP_AUTH_HEADER'
   tunnel-client doctor --explain && tunnel-client run
   ```

   Local testing used `tunnel-client` 0.0.23. The `doctor` reachability check can show `PASS` even after a `401` response. Verify the ChatGPT connection with the tool call in step 6.

4. Open [ChatGPT Plugins](https://chatgpt.com/plugins) and select **+ → Add custom MCP server**. Set **Name** to `CozyLife` and optionally enter `Manage and control CozyLife smart home devices` under **Description**. For **Connection**, choose **Tunnel** and select your tunnel or enter the same `tunnel_id`.
5. Choose **No authentication** under [**Authentication**](https://developers.openai.com/api/docs/guides/custom-mcp-server) only for this private tunnel setup. The local [`tunnel-client` adds the authorization header](https://github.com/openai/tunnel-client/blob/v0.0.23/docs/configuration.md?plain=1#L867-L894) and CozyLife still checks the token. Read and acknowledge the warning, select **Create as a plugin**, review the discovered tools, and install the plugin.
6. [Start a new chat](https://developers.openai.com/plugins/deploy/connect-chatgpt), type `@`, and select **CozyLife**. First ask it to call `cozylife_dpid_lookup` for model `0GaoKo`. Check the tool result for `pid` and `dpids`. Review the [data and permission notes](#agents-and-home-assistant) before listing devices. Confirm the device, supported properties, and target value before approving a change.

> @CozyLife List all my devices.
>
> @CozyLife Which devices are offline?
>
> @CozyLife Turn on the living room light.
>
> @CozyLife Set the bedroom light to 50% brightness.

#### Proposed multi-user deployment

For multiple users, enter your deployed Hypertext Transfer Protocol Secure endpoint under **Connection** (for example, `https://mcp.example.com/mcp`) and select **OAuth**. The current command line tool checks a fixed token. An encrypted reverse proxy alone cannot authorize individual users. The design below requires a separate implementation of [OpenAI's OAuth 2.1 flow](https://developers.openai.com/plugins/build/auth) and device permission checks for each user. [Laravel Passport](https://laravel.com/php/docs/passport) is one option for the authorization server.

```mermaid
flowchart TD
    Chat["ChatGPT"] <-->|User authorization| Auth["🔐 Laravel Passport"]
    Chat -->|User access token| Server["CozyLife Model Context Protocol Server"]
    Server -->|Authorized device command| Cloud["CozyLife Application Programming Interface"]
    Cloud --> Transport["Transmission Control Protocol Server"]
    Transport --> Device["CozyLife device"]
    classDef service fill:#e7f1ff,stroke:#24548e,color:#102a43
    class Chat,Auth,Server,Cloud,Transport,Device service
```

### Google Gemini and other web apps

[Start the CozyLife server](#model-context-protocol-server). The hosted platforms below need an encrypted endpoint they can reach, such as `https://mcp.example.com/mcp`. Replace the domain and keep the `/mcp` path. Configure your reverse proxy to forward the `Authorization` header and keep port `8787` off the public internet. Self-hosted Open WebUI can use a private network.

**Test the connection** by asking the app to use CozyLife to call only `cozylife_dpid_lookup` with `{"pid":"0GaoKo"}`. Check the tool result for `pid` and `dpids`. This lookup leaves devices unchanged and does not verify account access. Review [data and permissions](#agents-and-home-assistant) before enabling device queries or controls.

The fixed token is the value of `CL_MCP_AUTH_TOKEN`. Enter it only in trusted credential settings. Keep it out of chats and addresses. Everyone using that connection shares the account's permissions. See the [sources and local test results](./docs/web-chat-references.md).

#### Google Gemini

The [personal account option](https://support.google.com/gemini/answer/17209137?hl=en) is available in English to users aged 18 or older in the United States with History turned on. For work and school accounts, see the organization options below.

**Check authentication first.** Google does not document a fixed Bearer token field in the web app. The steps below assume an endpoint that implements OAuth. Direct access with just `mcp serve` and an encrypted reverse proxy is unconfirmed. Do not enter `CL_MCP_AUTH_TOKEN` as the **Client secret**.

1. Open [Gemini](https://gemini.google.com/) and go to **Settings → Connected Apps → Custom apps**. If **Connected Apps** is missing, look under **Personal Intelligence**.
2. Enter the endpoint under **Add a custom app**. If the server does not support automatic client registration, expand **Advanced features → Show more** and enter the [registered OAuth client identifier and secret](https://developers.google.com/connected-apps/mcp/dev-mode/usage). Select **Next** and authorize access.
3. Type `@` in a chat, select the app, and run the [model lookup](#google-gemini-and-other-web-apps). You can inspect requests and results in **Gemini Apps Developer Mode → Event Log**. Write actions require manual confirmation.

For [Gemini Team](https://docs.cloud.google.com/gemini-enterprise/client/team/admin/custom-mcp-server), admins can configure OAuth 2.0 under **Library → Connectors → Add MCP Server**, verify access, then create the connection. In [Gemini Enterprise](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/custom-mcp-server/set-up-custom-mcp-server), select **Custom MCP Server** under **Connected Data Stores → New data store** in the target app. After creation, reload tools under **Actions** and enable the model lookup.

#### Claude.ai

[Custom connectors](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp) normally connect from Anthropic's cloud over port `443` with encryption. Free accounts can add one custom connector. An owner adds connectors on Team and Enterprise. Enterprise also supports authorized custom roles.

1. Go to **Connectors → Add → Add custom connector**. If the menu shows **Custom → Web**, select that option. Enter the endpoint and the name `CozyLife`, then select **Continue**.
2. Check the [authentication options](https://claude.com/docs/connectors/custom/add-unlisted#authenticate-with-request-headers). If **API key** is available, choose **Authorization: Bearer** under **Send as** and enter only the raw `CL_MCP_AUTH_TOKEN`. If **API key** is missing, choose **No sign-in** and add `Authorization` under **Request headers** with the full value `Bearer <raw token>`, including the space.
3. Select **Add**, then **Connect** if prompted. Enable **CozyLife** in the [chat's **+ → Connectors** menu](https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities) and run the [model lookup](#google-gemini-and-other-web-apps). You can set device control tools to **Blocked** for the first test.

#### Perplexity

The [web form](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors) accepts a static **API Key**. The guide does not confirm whether the form sends `Authorization: Bearer <token>` as CozyLife requires. Use these steps to check compatibility.

1. In the sidebar, open **Plugins → Add custom → Add MCP connector → Remote**. Enter `CozyLife` and the endpoint. Organization members need permission from an admin to add custom connectors.
2. Under **Advanced**, set **Transport** to **Streamable HTTP** and **Authentication** to **API Key**. Enter the raw token. Review and acknowledge the warning, select **Add as plugin**, then **Connect** if prompted.
3. Check that the connector shows **Connected** under **Plugins → Installed**. Select **CozyLife** from [**+ → Use a plugin** in a regular chat](https://www.perplexity.ai/help-center/en/articles/2026091802-troubleshooting-connectors) or type `/` and select it under **Plugins** in Perplexity Computer. Run the [model lookup](#google-gemini-and-other-web-apps) first. If you receive `401`, check the token and the authorization header forwarded by the proxy. Keep authentication enabled.
4. Before enabling device controls, set those tools to [**Always ask**](https://www.perplexity.ai/changelog/computer-in-email-gpt-5-6-terra-luna-and-grok-4-6) on the connector details page and approve only the current action.

#### Mistral Vibe Work

[Adding a custom connector](https://docs.mistral.ai/vibe/work/web/connectors/mcp-connectors) requires an admin. The account owner is the default admin on Free and Pro.

1. Open **Connectors → + Add Connector → Custom MCP Connector**. Set **Connector name** to `CozyLife` and **Server URL** to the encrypted endpoint with a valid certificate.
2. Select **Connect**. Work detects the authentication method. Enter the raw token when prompted for **HTTP Bearer Token**.
3. Review the tools under **Connectors → My Connectors → CozyLife → Functions**. Leave **Always allow** off for device controls to review each call. In the [Vibe web app](https://docs.mistral.ai/getting-started/quickstarts/vibe-work/first-task), select **Work** in the sidebar, request the [model lookup](#google-gemini-and-other-web-apps), and check the result.

#### Open WebUI

The [Open WebUI backend](https://docs.openwebui.com/features/tools/mcp/) connects to CozyLife. Use `http://127.0.0.1:8787/mcp` when both share a network namespace. If they run in separate containers, enter an address reachable from the backend.

1. As an admin, open **Settings → Integrations → Tools**, select **+** beside **Connectors**, then choose **MCP (Streamable HTTP)**.
2. Enter the endpoint. Set **Connection ID** to `cozylife`, **Auth** to **Bearer**, and **Key** to the raw token. Restrict **Access** to trusted users. Under **Advanced → Function Name Filter List**, enter only `cozylife_dpid_lookup` without the connection prefix.
3. Select **Verify Connection → Save**. In a chat, enable the connection under **+ → Tools** and run the [model lookup](#google-gemini-and-other-web-apps).
4. Tools can run immediately by default. For manual confirmation, an admin enables the experimental [**Tool Permissions**](https://docs.openwebui.com/features/tools/) option under **Settings → Features**. In the chat, choose **+ → Tool Permissions → Ask for approval**. Then add `cozylife_device_set` or `cozylife_device_set_alias` to the filter as needed.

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

## Help and troubleshooting

```bash
./linux-amd64_cli --help
./linux-amd64_cli device get --help
./linux-amd64_cli mcp localnet serve --help
./linux-amd64_cli doctor --output json
```

- Missing account token: run `init` with a fresh verification code and the same configuration path.
- Unknown `--debug` flag: remove it; this release supports `--verbose`.
- Server refuses to start without an access token: set `CL_MCP_AUTH_TOKEN` or pass `--auth-token <value>`.
- Port already in use: stop the other instance or choose another `--listen` port.
- For shell completion, see `completion bash --help`, `completion zsh --help`, `completion fish --help`, or `completion powershell --help`.
