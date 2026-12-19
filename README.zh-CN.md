# CozyLife Command Line Interface 使用说明

[English](./README.md)

本仓库提供编译好的 CozyLife Command Line Interface（命令行工具），支持 Linux、macOS 和 Windows。下载适合系统的文件后即可运行，无需安装 Go 或编译源码。

[接入前准备](#接入智能体和-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

**网页版接入** · [ChatGPT 网页版](#chatgpt-网页版) · [Google Gemini](#google-gemini) · [Claude.ai](#claudeai) · [Perplexity](#perplexity) · [Mistral Vibe Work](#mistral-vibe-work) · [Open WebUI](#open-webui)

## 项目功能

- 用 CozyLife 应用的身份验证码换取账号 token（访问凭据），保存到本地配置。
- 列出账号下的设备和设备组，查询设备信息、当前状态及属性历史记录。
- 使用 JavaScript Object Notation（数据交换格式）对象或预定义操作别名控制设备。
- 使用 `doctor` 检查配置和云端连通性，使用 `version` 查看构建信息。
- 用文本查看结果，或通过结构化输出供脚本处理。
- 按需启动 Model Context Protocol（模型上下文协议）服务，供兼容客户端调用。`localnet` 模式还支持局域网设备发现和状态更新。

`device` 命令通过 CozyLife 云端服务运行，需要先保存账号凭据。需要局域网发现时，运行 `mcp localnet serve`。服务运行期间，单独执行的 `device` 命令仍然使用云端。

## 选择可执行文件

在可执行文件所在目录运行命令：源码仓库中是 `dist/`，当前发布仓库中是仓库根目录。

- Linux，x86-64：`linux-amd64_cli`
- Linux，ARM64：`linux-arm64_cli`
- Linux，32 位 x86：`linux-386_cli`
- Linux，32 位 ARM：`linux-arm_cli`
- macOS，Intel：`darwin-amd64_cli`
- macOS，Apple Silicon：`darwin-arm64_cli`
- Windows，x86-64：`windows-amd64_cli.exe`
- Windows，ARM64：`windows-arm64_cli.exe`
- Windows，32 位 x86：`windows-386_cli.exe`

按操作系统和处理器架构选择文件。文件名采用 `<goos>-<goarch>_cli`，Windows 文件带有 `.exe` 后缀。

## 使用脚本安装

### 一行命令下载并安装

先安装 Git，在尚无 `CozyLife-cli` 文件夹的目录中执行。命令会下载发布仓库，再运行对应系统的安装脚本。

**发布前提：**需要先将 `install.sh` 和 `install.ps1` 发布到本仓库的 `main` 分支，下面的在线命令才能使用。本次更新文档时，两个脚本仍为本地新增文件，下载地址均返回 `404`；发布前请使用下方的本地安装命令和本地文件。

Linux 和 macOS 使用 Bash：

```bash
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli && bash ./CozyLife-cli/install.sh
```

Windows 使用 Windows PowerShell 5.1 或 PowerShell 7：

```powershell
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli; if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File .\CozyLife-cli\install.ps1 }
```

安装完成后，按脚本输出将安装目录加入 `PATH`。账号初始化步骤见下文。

### 已下载文件的一行安装命令

将 [install.sh](./install.sh)（Linux/macOS）或 [install.ps1](./install.ps1)（Windows）与对应系统的可执行文件下载到同一目录，也可以克隆整个仓库。脚本自动选择随附的程序，执行 `version` 验证成功后再替换旧安装。脚本不下载文件、不初始化账号、不启动服务，也不修改 `PATH` 或 Shell（命令解释器）的启动配置。

Linux 和 macOS 使用 Bash：

```bash
bash ./install.sh && export PATH="$HOME/.local/bin:$PATH" && cozylife version
```

默认安装到 `~/.local/bin/cozylife`。要让新终端也能使用该命令，将脚本输出的 `export PATH=...` 加入 `~/.bashrc`（Bash）、`~/.bash_profile`（以登录模式启动的 Bash）或 `~/.zshrc`（Zsh）。自定义目录用 `bash ./install.sh --install-dir "$HOME/tools/cozylife/bin"`，并将该目录加入 `PATH`。安装到用户目录时无需使用 `sudo`。

Windows 使用 Windows PowerShell 5.1 或 PowerShell 7：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1; if ($LASTEXITCODE -eq 0) { $env:Path = "$env:LOCALAPPDATA\CozyLife\bin;$env:Path"; cozylife version }
```

默认安装到 `%LOCALAPPDATA%\CozyLife\bin\cozylife.exe`。要让新终端也能找到命令，在 Windows 环境变量设置中将安装目录加入用户 `Path`。自定义目录用 `.\install.ps1 -InstallDir "$HOME\tools\cozylife\bin"`。如果本机执行策略阻止脚本运行，检查脚本后可执行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`，该设置仅作用于本次进程，组织策略仍可能限制执行。默认安装目录无需管理员权限。

运行 `bash ./install.sh --help` 或 `.\install.ps1 -Help` 查看参数。更新时，在同一安装目录重新运行脚本即可；Windows 下先退出正在运行的程序。账号配置仍保存在下文列出的路径。安装完成后，将后续示例中的平台文件名替换为 `cozylife` 或安装后的完整路径。请使用安装后的程序执行 `init`，这样保存的 `bin` 路径才会指向安装位置；已有账号仅在需要更新这个路径时才需重新执行 `init`。

## 初始化账号

在 CozyLife 应用的账号信息页面复制“身份验证码”，填入 `CL_AUTH_CODE`。过期后需要重新获取。执行 `init` 前，请把示例中的 `your_auth_code` 换成实际验证码。

### Linux

以下命令适用于 x86-64，其他架构请替换可执行文件名。

```bash
chmod +x ./linux-amd64_cli
./linux-amd64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=zh
./linux-amd64_cli init
unset CL_AUTH_CODE
./linux-amd64_cli doctor
./linux-amd64_cli device ls
```

### macOS

以下命令适用于 Apple Silicon。Intel Mac 请使用 `./darwin-amd64_cli`。

```bash
chmod +x ./darwin-arm64_cli
./darwin-arm64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=zh
./darwin-arm64_cli init
unset CL_AUTH_CODE
./darwin-arm64_cli doctor
./darwin-arm64_cli device ls
```

### Windows PowerShell

以下命令适用于 x86-64，其他架构请替换可执行文件名。

```powershell
.\windows-amd64_cli.exe version
$env:CL_AUTH_CODE = "your_auth_code"
$env:CL_LOCALE = "zh"
.\windows-amd64_cli.exe init
Remove-Item Env:CL_AUTH_CODE
.\windows-amd64_cli.exe doctor
.\windows-amd64_cli.exe device ls
```

在 Command Prompt（命令提示符）中，用 `set CL_AUTH_CODE=your_auth_code` 和 `set CL_LOCALE=zh` 设置变量。初始化后，用 `set CL_AUTH_CODE=` 清除验证码。

`init` 成功后，配置中会保存账号凭据，`bin` 字段会记录当前可执行文件的绝对路径。后续命令直接使用这份凭据。初始化前也可以运行 `version` 和 `doctor`；如果缺少凭据，`doctor` 会提示。

## 设备命令

以下示例使用 Linux x86-64 文件，macOS 和 Windows 请替换为对应的可执行文件。将 `DEVICE_ID` 换成 `device ls` 返回的真实设备标识。

列出设备和设备组、查询单个设备、读取属性历史记录：

```bash
./linux-amd64_cli device ls --page 1 --count 50 --output json
./linux-amd64_cli device get DEVICE_ID --output json
./linux-amd64_cli device log DEVICE_ID --dpid 1 --dpid 2 --page 1 --page-count 20
```

`device log` 至少需要一个 `--dpid`。查询多个属性时重复传入该参数，也可以设置 `--start-timestamp` 和 `--end-timestamp`。

每个设备属性都有 Data Point Identifier（数据点标识符），含义、允许写入的值及读写权限随设备类型和产品型号而不同。执行控制命令前，请先核对这些定义。

下面的 Bash 命令**会改变设备状态**。`{"1":1}` 仅用于展示语法，能否用它打开设备取决于设备的属性定义。使用 `switch_on_all` 前，也要确认设备支持它的预定义参数。

```bash
./linux-amd64_cli device set DEVICE_ID '{"1":1}'
./linux-amd64_cli device set-alias DEVICE_ID switch_on_all
```

对象的键必须是数字字符串。Windows 命令行环境对引号的处理不同，上述 Bash 写法可能需要调整。在 PowerShell 中，如果设备支持操作别名，就可以省去对象的引号处理：

```powershell
.\windows-amd64_cli.exe device set-alias DEVICE_ID switch_on_all
```

查询命令 `device ls`、`device get` 和 `device log` 支持设置超时与重试次数：

```bash
./linux-amd64_cli device get DEVICE_ID --timeout 15s --retry 0
```

`--retry` 设置额外尝试次数。要允许 `device set` 重试，需要显式传入 `--retry-write`。`device set-alias` 不支持这些重试参数。各命令支持的选项见 `--help`。

## 配置与输出

默认配置文件路径：

- Linux 和 macOS：`~/.config/cli/config.json`
- Windows：`%USERPROFILE%\.config\cli\config.json`，PowerShell 中可写为 `$HOME\.config\cli\config.json`

如需使用其他配置文件，通过 `--config <path>` 指定。初始化、后续命令和服务都要使用同一路径：

```bash
./linux-amd64_cli --config ./cozylife-config.json init
./linux-amd64_cli --config ./cozylife-config.json device ls
```

初始化这份配置前，需要重新设置 `CL_AUTH_CODE`。文件中包含账号凭据，请妥善保管。

当前发布程序支持的全局参数：

- `--config <path>`：指定配置文件。
- `--output text|json`：选择文本或结构化输出。
- `--verbose`：启用详细日志。
- `--help`：查看用法。

当前版本不支持 `--debug`，请用 `--verbose` 查看详细日志。

环境变量：

- `CL_AUTH_CODE`：供 `init` 使用的身份验证码。
- `CL_OUTPUT`：`text` 或 `json`。
- `CL_LOCALE`：`zh` 或 `en`，影响帮助文案和请求语言。
- `CL_HTTP_TIMEOUT_SECONDS`：云端请求超时时间，单位为秒。
- `CL_DEFAULT_PLATFORM`、`CL_DEFAULT_VERSION`：云端请求的平台和版本。
- `CL_MCP_LISTEN`：两种服务模式的监听地址。
- `CL_MCP_AUTH_TOKEN`：两种服务模式的客户端访问凭据。

结构化输出成功时包含 `"result": 1` 和 `data`；失败时包含 `"result": 0` 和 `data.error`，进程以非零状态码退出。设备命令还可能返回 `meta`，记录错误码和尝试次数。

脚本应先检查退出码，再解析输出，因为参数解析错误可能直接返回文本。

## Model Context Protocol 服务

兼容客户端需要调用 CozyLife 工具时，可以启动此服务。其他命令行操作无需后台服务。

下面两种模式使用同一个端口，请选择其中一种启动。先将 `CL_MCP_AUTH_TOKEN` 设置为你自己的访问凭据。

云端服务模式：

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp serve --listen 127.0.0.1:8787
```

局域网模式：

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp localnet serve --listen 127.0.0.1:8787
```

局域网模式提供设备发现、`cozylife_localnet_list` 工具和设备状态更新。请在设备所在的局域网运行服务。查询和控制设备可以使用本地连接，并在条件允许时回退到云端。账号设备列表和历史记录仍需访问云端。

PowerShell 启动云端服务模式：

```powershell
$env:CL_MCP_AUTH_TOKEN = "replace-with-your-access-token"
.\windows-amd64_cli.exe mcp serve --listen 127.0.0.1:8787
```

客户端配置：

- 传输方式：Streamable Hypertext Transfer Protocol（可流式传输的超文本传输协议）。
- 服务地址：`http://127.0.0.1:8787/mcp`。
- 请求头：`Authorization: Bearer <your-access-token>`。
- 旧版 Server-Sent Events（服务端事件推送）入口：`/sse` 和 `/sse/message`。

客户端访问凭据与 `CL_AUTH_CODE`、本地保存的 CozyLife 账号凭据各自独立。启动服务时设置访问凭据，并让客户端发送相同的值。即使服务已启动，需要账号授权的云端设备操作仍需先执行 `init` 保存账号凭据。

示例只监听本机。需要从其他机器访问时，使用 `--listen 0.0.0.0:8787`，并让客户端连接服务器的实际地址。如果 `--listen` 和 `CL_MCP_LISTEN` 都未设置，服务默认监听 `0.0.0.0:8787`。

服务未内置 Transport Layer Security（传输层安全协议）。通过不可信网络访问时，需要使用支持加密的反向代理。

在另一个 Bash 终端中设置相同的 `CL_MCP_AUTH_TOKEN`，然后查询工具列表：

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
curl --fail-with-body --silent --show-error \
  http://127.0.0.1:8787/mcp \
  -H "Authorization: Bearer $CL_MCP_AUTH_TOKEN" \
  -H 'Accept: application/json, text/event-stream' \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

云端服务模式返回 8 个工具：`cozylife_init`、`cozylife_doctor`、`cozylife_device_list`、`cozylife_device_get`、`cozylife_device_log`、`cozylife_device_set`、`cozylife_device_set_alias` 和 `cozylife_dpid_lookup`。

未携带凭据或凭据错误时，服务返回状态码 `401`。按 `Ctrl+C` 停止前台运行的服务。

## 接入智能体和 Home Assistant

先用 CozyLife 身份验证码执行 `init`，再为服务和客户端单独设置相同的访问令牌 `CL_MCP_AUTH_TOKEN`。启动服务后保持运行。以 Linux x86-64 为例，执行 `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` 通过云端访问设备。需要局域网发现时，将 `mcp serve` 换成 `mcp localnet serve`。

- **同机运行**时，如果客户端与服务共用网络环境，使用 `http://127.0.0.1:8787/mcp`。
- **跨主机或容器**时，让服务监听客户端能访问的内网地址，客户端填写 `http://<服务主机的内网地址>:8787/mcp`。容器里的 `127.0.0.1` 通常指向容器自身。
- **云端部署**时，若只需云端设备操作，可将服务和智能体部署在同一台云主机上。需要局域网发现时，将 `mcp localnet serve` 留在设备所在网络，通过私有网络或加密反向代理连接。不要将 `8787` 端口直接开放到公网。

首次接入时，让智能体调用 `cozylife_dpid_lookup`，参数为 `{"pid":"0GaoKo"}`。返回对应型号的 `pid` 和 `dpids` 即表示调用成功。这个检查不会改变设备状态。

**只向可信客户端提供令牌。** 客户端筛选工具不会限制令牌在服务端的权限。

- 查询设备前，确认智能体及其模型服务可以接收设备密钥 `device_key` 和网络地址。`cozylife_device_list` 和 `cozylife_device_get` 的结果可能包含这些数据。请按需启用这些工具。
- 控制设备时，按需添加 `cozylife_device_set` 或 `cozylife_device_set_alias`，并在执行前确认设备和操作。

### Hermes Agent

在运行 Hermes Agent 的环境中设置与服务端相同的 `CL_MCP_AUTH_TOKEN`，也可以写入 `~/.hermes/.env`。将以下配置合并到 [`~/.hermes/config.yaml`](https://hermesagent.com/docs/user-guide/features/mcp)，按部署方式替换 `url`。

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

运行 `hermes mcp test cozylife` 检查连接。该命令可能列出服务提供的全部工具。新建会话或执行 `/reload mcp` 后，再测试智能体实际可调用的工具。

### OpenClaw

在 OpenClaw Gateway（网关）进程的环境中设置相同的 `CL_MCP_AUTH_TOKEN`。将以下配置合并到 [`~/.openclaw/openclaw.json`](https://docs.openclaw.ai/gateway/config-extensions#mcp)，按网关所在位置替换 `url`。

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

运行 `openclaw mcp doctor cozylife` 检查配置。网关运行时，在新会话中测试型号查询。网关未运行时，在设置了相同环境变量的终端执行 [`openclaw mcp probe cozylife --json`](https://docs.openclaw.ai/cli/mcp/registry) 测试连接。按上面的配置，`tools` 列表应只包含 `cozylife__cozylife_dpid_lookup`。

### n8n

以下两个节点均已在自托管的 n8n 2.50.16 中验证。将 **Server Transport** 设为 **HTTP Streamable**，将 **Authentication** 设为 **Bearer Auth**。在凭据的 **Bearer Token** 字段中填写 `CL_MCP_AUTH_TOKEN` 的值，不加 `Bearer ` 前缀。

- 在**普通工作流**的触发节点后添加 [MCP Client](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-langchain.mcpclient/)，将 **MCP Endpoint URL** 设为 `http://127.0.0.1:8787/mcp`。在 **Tool** 中选择 `cozylife_dpid_lookup`，将 **Input Mode** 设为 **JSON**，填入 `{"pid":"0GaoKo"}`。执行节点后，检查输出中的 `structuredContent.pid` 和 `structuredContent.dpids`。
- 给**智能体**添加工具时，将 [MCP Client Tool](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.toolmcp/) 连接到 **AI Agent** 的 **Tool** 接口。在 **Endpoint** 中填写同一地址，将 **Tools to Include** 设为 **Selected**，再明确选中 `cozylife_dpid_lookup`。让智能体查询型号 `0GaoKo`，在执行记录中检查工具调用结果。

如果 n8n 在 Docker 容器中运行，请改用容器能访问的服务地址。使用 n8n Cloud 时，请填写云端可访问的 `https://<域名>/mcp`。

### Claude Code

在启动 Claude Code 的终端中设置与服务端相同的 `CL_MCP_AUTH_TOKEN`。把下面的配置合并到项目根目录的 [`.mcp.json`](https://code.claude.com/docs/en/mcp)，保留环境变量占位符。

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

在项目目录运行 `claude`，核对并批准 `cozylife` 服务。用 `/mcp` 查看连接和工具，也可以在终端运行 `claude mcp list`。按此配置，Claude Code 能看到服务提供的全部工具。首次测试只批准型号查询，可通过 [Claude Code 权限规则](https://code.claude.com/docs/en/permissions) 限制其他工具。

### Codex

通过 **Model Context Protocol** 接入时，在启动 Codex 的环境中设置 `CL_MCP_AUTH_TOKEN`，将以下内容合并到 [`~/.codex/config.toml`](https://developers.openai.com/codex/mcp/)。

```toml
[mcp_servers.cozylife]
url = "http://127.0.0.1:8787/mcp"
bearer_token_env_var = "CL_MCP_AUTH_TOKEN"
enabled_tools = ["cozylife_dpid_lookup"]
```

运行 `codex mcp get cozylife` 核对配置。新建 Codex 会话，用 `/mcp` 检查工具列表，再执行型号查询。`enabled_tools` 只限制通过这条连接提供的工具。

如果要**直接运行本机命令**，先用安装后的程序执行 `init`，再在本仓库启动 Codex，通过 `$cozylife-device-cli-binary` 调用[设备操作 Skill（技能）](./.agents/skills/cozylife-device-cli-binary/SKILL.md)。它读取 `~/.config/cli/config.json` 中的 `bin`，直接执行设备命令，无需启动服务。要在其他项目中使用，按 [Codex 技能说明](https://developers.openai.com/codex/skills/) 将整个 `.agents/skills/cozylife-device-cli-binary` 目录复制到 `~/.agents/skills/`。

### ChatGPT 网页版

要在聊天中查询或控制设备，先让 ChatGPT 连上 CozyLife 的 Model Context Protocol（模型上下文协议）服务。只安装本仓库的本地技能无法建立这条连接。

[OpenAI 的权限说明](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)列出了支持完整读写功能的 Business、Enterprise 和 Edu 工作区。Business 仅管理员和所有者可创建连接，Enterprise 和 Edu 还可授权指定成员。新版 Plugins 页面无需预先开启 Developer Mode（开发者模式）。

#### 用 Secure MCP Tunnel 进行单账号测试

**仅限自己使用。** 下面的配置让隧道客户端代为发送固定的 Bearer 令牌。能调用这条连接的人都能使用同一个 CozyLife 账号的权限。请限制隧道和插件的访问范围，不要共享或发布此插件。

1. 在 Linux x86-64 服务器上[初始化账号](#初始化账号)，按[服务启动说明](#model-context-protocol-服务)设置独立的 `CL_MCP_AUTH_TOKEN`，运行 `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` 并保持运行。不要将端口 `8787` 开放到公网。
2. 按 [Secure MCP Tunnel（安全隧道）指南](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels)安装 `tunnel-client`。在 [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) 创建隧道并关联目标 ChatGPT 工作区。创建需要 **Tunnels Read + Manage**，选择和运行需要 **Tunnels Read + Use**。
3. 在同一台服务器另开 Bash 终端，依次输入隧道标识、[OpenAI 运行密钥](https://platform.openai.com/settings/organization/api-keys)和第一步设置的令牌原值。保持此终端运行。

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

   本地测试使用 `tunnel-client` 0.0.23。`doctor` 的连通性检查收到 `401` 时也可能显示 `PASS`。请以第 6 步的工具调用结果确认 ChatGPT 连接成功。

4. 打开 [ChatGPT Plugins](https://chatgpt.com/plugins)，点击 **+ → Add custom MCP server**。将 **Name** 填为 `CozyLife`，**Description** 可填 `CozyLife 智能家居设备管理与控制`。在 **Connection** 选择 **Tunnel**，选中上述隧道或输入同一个 `tunnel_id`。
5. 仅在上述私有隧道配置中，将 [**Authentication**](https://developers.openai.com/api/docs/guides/custom-mcp-server) 设为 **No authentication**。本机的 [`tunnel-client` 会添加认证请求头](https://github.com/openai/tunnel-client/blob/v0.0.23/docs/configuration.md?plain=1#L867-L894)，CozyLife 仍会校验令牌。阅读并确认风险提示，点击 **Create as a plugin**，检查发现的工具后安装插件。
6. [新建聊天](https://developers.openai.com/plugins/deploy/connect-chatgpt)，输入 `@` 并选择 **CozyLife**。先请它调用 `cozylife_dpid_lookup` 查询型号 `0GaoKo`，检查工具结果中的 `pid` 和 `dpids`。查询设备前请阅读[数据与权限说明](#接入智能体和-home-assistant)，控制前核对设备、支持的属性和目标值。

> @CozyLife 列出我的所有设备。
>
> @CozyLife 检查哪些设备离线了。
>
> @CozyLife 打开客厅灯。
>
> @CozyLife 将卧室灯亮度调整到 50%。

#### 多用户部署建议

面向多个用户时，可在 **Connection** 填写实际部署的 Hypertext Transfer Protocol Secure（安全超文本传输协议）地址，例如 `https://mcp.example.com/mcp`，并选择 **OAuth**（委托授权）。当前命令行工具只校验固定令牌。仅用反向代理加密连接，无法区分用户。下图是拟议方案，需要另行实现 [OpenAI 要求的 OAuth 2.1 授权流程](https://developers.openai.com/plugins/build/auth)，并校验每位用户的设备权限。可评估用 [Laravel Passport](https://laravel.com/php/docs/passport) 提供授权服务。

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

### Google Gemini 和其他网页版

先[启动 CozyLife 服务](#model-context-protocol-服务)。下列托管平台需要能访问你的加密服务地址，例如 `https://mcp.example.com/mcp`。请替换示例域名，保留 `/mcp` 路径。反向代理应转发 `Authorization` 请求头，端口 `8787` 不要直接对公网开放。自托管的 Open WebUI 可以走内网。

**首次验证**时，请在对话中指定 CozyLife，要求只调用 `cozylife_dpid_lookup`，参数为 `{"pid":"0GaoKo"}`。展开工具调用记录，核对返回的 `pid` 和 `dpids`。这项查询不操作设备，也无法验证账号授权。再按[数据与权限说明](#接入智能体和-home-assistant)决定是否启用设备查询和控制。

固定令牌指 `CL_MCP_AUTH_TOKEN` 的值，只填在可信的凭据设置中，不要写进聊天或服务地址。所有使用该连接的人共享同一账号的权限。详见[官方资料和验证记录](./docs/web-chat-references.md)。

#### Google Gemini

[个人账号入口](https://support.google.com/gemini/answer/17209137?hl=en)限美国境内年满 18 岁、开启 History 的用户，仅支持英语。工作和学校账号请参考下方的组织产品说明。

**先确认认证方式。** Google 未说明如何在网页端填写固定 Bearer 令牌。以下步骤适用于已部署 OAuth（委托授权）的服务。只有 `mcp serve` 和加密反向代理时，尚不能确认可以直连。不要将 `CL_MCP_AUTH_TOKEN` 当作 **Client secret**。

1. 打开 [Gemini](https://gemini.google.com/)，进入 **Settings → Connected Apps → Custom apps**。找不到 **Connected Apps** 时，从 **Personal Intelligence** 进入。
2. 在 **Add a custom app** 中填写服务地址。服务不支持自动注册客户端时，展开 **Advanced features → Show more**，填写预先注册的 [OAuth 客户端标识和密钥](https://developers.google.com/connected-apps/mcp/dev-mode/usage)。点击 **Next** 并按提示授权。
3. 在聊天中输入 `@` 选择应用，执行[型号查询](#google-gemini-和其他网页版)。可在 **Gemini Apps Developer Mode → Event Log** 检查请求和结果。写操作需要手动确认。

组织管理员可在 [Gemini Team](https://docs.cloud.google.com/gemini-enterprise/client/team/admin/custom-mcp-server) 的 **Library → Connectors → Add MCP Server** 配置 OAuth 2.0，验证后创建连接。[Gemini Enterprise](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/custom-mcp-server/set-up-custom-mcp-server) 需在目标应用的 **Connected Data Stores → New data store** 选择 **Custom MCP Server**。创建后在 **Actions** 中刷新工具并启用型号查询。

#### Claude.ai

[自定义连接器](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)默认从 Anthropic 云端访问服务，使用加密端口 `443`。Free 账号限一个自定义连接器。Team 和 Enterprise 由组织所有者添加。Enterprise 也可授权指定角色添加。

1. 在 **Connectors → Add → Add custom connector** 填写服务地址和名称 `CozyLife`，点击 **Continue**。如果菜单显示 **Custom → Web**，从这里进入。
2. 根据[认证表单](https://claude.com/docs/connectors/custom/add-unlisted#authenticate-with-request-headers)选择填法。有 **API key** 时，将 **Send as** 设为 **Authorization: Bearer**，只填 `CL_MCP_AUTH_TOKEN` 原值。没有该选项时，选择 **No sign-in**，在 **Request headers** 中添加 `Authorization`，值填 `Bearer <令牌原值>`，保留中间的空格。
3. 点击 **Add**，若显示 **Connect** 再点击连接。在[聊天的 **+ → Connectors**](https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities) 中启用 **CozyLife** 并执行[型号查询](#google-gemini-和其他网页版)。首次测试可将设备控制工具设为 **Blocked**。

#### Perplexity

[网页端](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors)支持静态 **API Key**，官方未明确网页表单是否按 CozyLife 要求发送 `Authorization: Bearer <令牌>`。以下步骤用于验证兼容性。

1. 在侧栏打开 **Plugins → Add custom → Add MCP connector → Remote**，填写名称 `CozyLife` 和服务地址。组织成员需要管理员允许添加自定义连接器。
2. 在 **Advanced** 中将 **Transport** 设为 **Streamable HTTP**，**Authentication** 设为 **API Key**，填入令牌原值。阅读并确认风险提示，点击 **Add as plugin**。如有 **Connect** 按钮，点击完成连接。
3. 在 **Plugins → Installed** 确认连接器显示 **Connected**。通过[普通聊天的 **+ → Use a plugin**](https://www.perplexity.ai/help-center/en/articles/2026091802-troubleshooting-connectors) 选择 **CozyLife**，在 Perplexity Computer 中可输入 `/` 后从 **Plugins** 选择。先执行[型号查询](#google-gemini-和其他网页版)。若返回 `401`，检查令牌和代理转发的认证请求头，不要关闭认证。
4. 启用设备控制前，在连接器详情中将控制工具设为 [**Always ask**](https://www.perplexity.ai/changelog/computer-in-email-gpt-5-6-terra-luna-and-grok-4-6)，每次只批准当前操作。

#### Mistral Vibe Work

[添加自定义连接器](https://docs.mistral.ai/vibe/work/web/connectors/mcp-connectors)需要管理员权限。Free 和 Pro 的账号所有者默认是管理员。

1. 打开 **Connectors → + Add Connector → Custom MCP Connector**。将 **Connector name** 设为 `CozyLife`，在 **Server URL** 填写带有效证书的服务地址。
2. 点击 **Connect**。平台会自动识别认证方式，提示 **HTTP Bearer Token** 时填入令牌原值。
3. 进入 **Connectors → My Connectors → CozyLife → Functions** 检查工具。设备控制工具的 **Always allow** 保持关闭，以便逐次确认。在 [Vibe 网页版](https://docs.mistral.ai/getting-started/quickstarts/vibe-work/first-task)侧栏选择 **Work**，发起[型号查询](#google-gemini-和其他网页版)并检查调用结果。

#### Open WebUI

[Open WebUI 后端](https://docs.openwebui.com/features/tools/mcp/)负责连接服务。与 CozyLife 服务共用网络环境时，可用 `http://127.0.0.1:8787/mcp`。若分属不同容器，请使用后端能访问的服务地址。

1. 管理员进入 **Settings → Integrations → Tools**，点击 **Connectors** 旁的 **+**，选择 **MCP (Streamable HTTP)**。
2. 填入服务地址，将 **Connection ID** 设为 `cozylife`，**Auth** 选 **Bearer**，**Key** 填令牌原值。限制 **Access** 的范围。在 **Advanced → Function Name Filter List** 只填 `cozylife_dpid_lookup`，无需添加连接名前缀。
3. 点击 **Verify Connection → Save**。在聊天中通过 **+ → Tools** 启用该连接并执行[型号查询](#google-gemini-和其他网页版)。
4. 默认情况下工具可直接执行。若需要逐次确认，管理员先在 **Settings → Features** 启用实验功能 [**Tool Permissions**](https://docs.openwebui.com/features/tools/)，用户再在聊天中选择 **+ → Tool Permissions → Ask for approval**。确认后按需在筛选列表中添加 `cozylife_device_set` 或 `cozylife_device_set_alias`。

### 云端智能体

使用托管平台时，先确认平台能访问服务地址，并支持 Streamable Hypertext Transfer Protocol 和 Bearer 认证。通过加密反向代理接入时，保留 `/mcp` 路径和 `Authorization` 请求头。

#### OpenAI Responses API

以 [OpenAI Responses API](https://developers.openai.com/api/docs/guides/tools-connectors-mcp/)（Application Programming Interface，应用程序编程接口）为例，在应用环境中将 `CL_MCP_URL` 设为平台可访问的 `https://<域名>/mcp`，并将 `CL_MCP_AUTH_TOKEN` 设为令牌原值。把以下 Python 对象加入请求的 `tools` 列表。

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

应用收到 `mcp_approval_request` 时，先让用户核对工具和参数，再通过 `mcp_approval_response` 返回审批结果。每次请求都要提供令牌。

#### Claude Messages API

使用 [Claude Messages API 的 Model Context Protocol 连接器](https://platform.claude.com/docs/en/agents-and-tools/mcp-connector) 时，Anthropic 必须能从公网访问 `CL_MCP_URL`。请通过加密反向代理提供 `https://<域名>/mcp`。将 `CL_MCP_AUTH_TOKEN` 设为服务令牌原值，`ANTHROPIC_API_KEY` 设为 Anthropic 密钥，`ANTHROPIC_MODEL` 设为账号可用且支持该连接器的模型名称。

以下示例使用 Anthropic 官方 Python 包 `anthropic`，只启用型号查询。每次请求都要传入 `mcp_servers` 和对应的 `mcp_toolset`。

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

检查返回的 `mcp_tool_result`。当 `is_error` 为 `False` 且结果包含型号 `0GaoKo` 时，查询成功。如果没有该结果块，请检查模型是否实际调用了工具。

### Home Assistant

1. 从 [CozyLife 自定义集成](https://github.com/doit-open-org/hass_cozylife_with_cli) 仓库复制 `cozylife` 目录，确认文件位于 `<Home Assistant 配置目录>/custom_components/cozylife/manifest.json`，然后重启 Home Assistant。
2. 打开 **设置 → 设备与服务 → 添加集成**，搜索 **CozyLife**。填写 Home Assistant 能访问的 `/mcp` 地址和 `CL_MCP_AUTH_TOKEN` 的值，令牌前不用加 `Bearer `。扫描周期默认 30 秒，最短 5 秒。
3. 在集成页面检查设备及其实体。两种服务模式的配置相同，集成要求 Model Context Protocol 版本 `2026-07-28`。Home Assistant 不会启动或管理该服务。

## 帮助与常见问题

```bash
./linux-amd64_cli --help
./linux-amd64_cli device get --help
./linux-amd64_cli mcp localnet serve --help
./linux-amd64_cli doctor --output json
```

- 缺少账号凭据：获取新的身份验证码，并使用相同配置路径执行 `init`。
- 提示未知参数 `--debug`：移除该参数，当前发布程序支持 `--verbose`。
- 服务提示缺少访问凭据：设置 `CL_MCP_AUTH_TOKEN`，或传入 `--auth-token <value>`。
- 端口已占用：关闭另一个实例，或通过 `--listen` 指定其他端口。
- 命令补全用法：查看 `completion bash --help`、`completion zsh --help`、`completion fish --help` 或 `completion powershell --help`。
