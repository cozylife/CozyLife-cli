# CozyLife Command Line Interface 使用说明

[English](./README.md)

本仓库提供编译好的 CozyLife Command Line Interface（命令行工具），支持 Linux、macOS 和 Windows。下载适合系统的文件后即可运行，无需安装 Go 或编译源码。

[接入前准备](#接入智能体和-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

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
