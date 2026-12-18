# CLI 二进制说明

[English README](./README.md)

该目录存放编译后的 CLI 二进制文件。按操作系统和 CPU 架构选择对应产物后，可直接在该目录下运行。

[接入前准备](#接入智能体和-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

## 文件命名

产物统一使用以下格式：

```text
<goos>-<goarch>_<binary>
<goos>-<goarch>_<binary>.exe
```

示例：

- `linux-amd64_cli`
- `linux-arm64_cli`
- `darwin-amd64_cli`
- `darwin-arm64_cli`
- `windows-amd64_cli.exe`
- `windows-arm64_cli.exe`

请根据操作系统和 CPU 架构选择对应的二进制。下面示例默认使用 `amd64`。

## 开始前

获取 `CL_AUTH_CODE` 的方式：

- 打开 CozyLife App
- 进入账号信息页面
- 复制“身份验证码”
- 该身份验证码 12 小时内有效

常用环境变量：

- `CL_AUTH_CODE`，供 `init` 使用
- `CL_OUTPUT`，可选 `text` 或 `json`
- `CL_LOCALE`，可选 `zh` 或 `en`
- `CL_HTTP_TIMEOUT_SECONDS`
- `CL_DEFAULT_PLATFORM`
- `CL_DEFAULT_VERSION`
- `CL_MCP_LISTEN`，供 `mcp serve` 使用
- `CL_MCP_AUTH_TOKEN`，供 `mcp serve` 使用

## Linux

进入 `dist/` 目录后运行：

```bash
./linux-amd64_cli version
./linux-amd64_cli doctor
```

设置环境变量：

```bash
export CL_AUTH_CODE=your_auth_code
export CL_OUTPUT=json
export CL_LOCALE=zh
```

初始化 token：

```bash
./linux-amd64_cli init
```

常用命令：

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

默认配置路径：

```text
~/.config/cli/config.json
```

## macOS

进入 `dist/` 目录后运行：

```bash
./darwin-amd64_cli version
./darwin-amd64_cli doctor
```

如果是 Apple Silicon，请改用 `./darwin-arm64_cli`。

设置环境变量：

```bash
export CL_AUTH_CODE=your_auth_code
export CL_OUTPUT=json
export CL_LOCALE=zh
```

初始化 token：

```bash
./darwin-amd64_cli init
```

常用命令：

```bash
./darwin-amd64_cli device ls
./darwin-amd64_cli device get 685771977cb94c4e4093
./darwin-amd64_cli device set-alias 685771977cb94c4e4093 switch_on_all
./darwin-amd64_cli doctor
./darwin-amd64_cli mcp serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
```

默认配置路径：

```text
~/.config/cli/config.json
```

## Windows

进入 `dist\` 目录后运行。

PowerShell：

```powershell
.\windows-amd64_cli.exe version
.\windows-amd64_cli.exe doctor
```

在 PowerShell 中设置环境变量：

```powershell
$env:CL_AUTH_CODE = "your_auth_code"
$env:CL_OUTPUT = "json"
$env:CL_LOCALE = "zh"
```

在命令提示符中设置环境变量：

```bat
set CL_AUTH_CODE=your_auth_code
set CL_OUTPUT=json
set CL_LOCALE=zh
```

初始化 token：

```powershell
.\windows-amd64_cli.exe init
```

常用命令：

```powershell
.\windows-amd64_cli.exe device ls
.\windows-amd64_cli.exe device get 685771977cb94c4e4093
.\windows-amd64_cli.exe device set-alias 685771977cb94c4e4093 switch_on_all
.\windows-amd64_cli.exe doctor --output json
.\windows-amd64_cli.exe mcp serve --listen 0.0.0.0:8787 --auth-token your_bearer_token
```

默认配置路径：

```text
~/.config/cli/config.json
```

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

## 命令速览

顶层命令：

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

常用全局参数：

- `--config <path>`
- `--debug info|debug|trace`
- `--output text|json`
- `--verbose`
