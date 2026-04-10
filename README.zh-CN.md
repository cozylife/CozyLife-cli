# CLI 二进制说明

[English README](./README.md)

该目录存放编译后的 CLI 二进制文件。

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

## Linux

进入 `dist/` 目录后运行：

```bash
./linux-amd64_cli version
./linux-amd64_cli doctor
```

获取 `CL_AUTH_CODE` 的方式：

- 打开 CozyLife App
- 进入账号信息页面
- 复制“身份验证码”
- 该身份验证码 12 小时内有效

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
./linux-amd64_cli device log 685771977cb94c4e4093 --dpid 1 --dpid 2
./linux-amd64_cli doctor --output json
```

默认配置路径：

```text
${XDG_CONFIG_HOME:-~/.config}/cli/config.json
```

## macOS

进入 `dist/` 目录后运行：

```bash
./darwin-amd64_cli version
./darwin-amd64_cli doctor
```

如果是 Apple Silicon，请改用 `./darwin-arm64_cli`。

获取 `CL_AUTH_CODE` 的方式：

- 打开 CozyLife App
- 进入账号信息页面
- 复制“身份验证码”
- 该身份验证码 12 小时内有效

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
./darwin-amd64_cli doctor
```

默认配置路径：

```text
~/Library/Application Support/cli/config.json
```

## Windows

进入 `dist\` 目录后运行。

PowerShell：

```powershell
.\windows-amd64_cli.exe version
.\windows-amd64_cli.exe doctor
```

获取 `CL_AUTH_CODE` 的方式：

- 打开 CozyLife App
- 进入账号信息页面
- 复制“身份验证码”
- 该身份验证码 12 小时内有效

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
.\windows-amd64_cli.exe doctor --output json
```

默认配置路径：

```text
%AppData%\cli\config.json
```

## 常用环境变量

- `CL_AUTH_CODE`
- `CL_OUTPUT`
- `CL_HTTP_TIMEOUT_SECONDS`
- `CL_DEFAULT_PLATFORM`
- `CL_DEFAULT_VERSION`
- `CL_LOCALE`
