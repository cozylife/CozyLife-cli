# Windows 安装脚本参考资料

以下资料用于 `install.ps1` 的系统架构识别，核对日期为 2026-10-12。

- [Microsoft：How emulation works on Arm](https://learn.microsoft.com/en-us/windows/arm/apps-on-arm-x86-emulation)：仿真中的程序可能读取到仿真处理器的信息。因此安装脚本不能仅依赖 PowerShell 进程的处理器环境变量选择原生程序。
- [Microsoft：Win32_Processor](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-processor)：`Architecture` 表示平台处理器架构，`9` 对应 x64，`12` 对应 Arm64；`AddressWidth` 在 32 位操作系统上为 `32`，在 64 位操作系统上为 `64`。
- [Microsoft：Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance)：未指定远程计算机或会话时，通过本机 Windows Management Instrumentation（Windows 管理规范）查询系统信息。

脚本查询本机 `Win32_Processor`，先判断操作系统位数，再选择对应文件。它使用 Windows 内置命令，不安装额外模块；系统查询失败时终止安装，不猜测架构。

审查中的复现场景：准备只有 `windows-arm64_cli.exe` 的安装目录，将模拟进程环境设置为 `PROCESSOR_ARCHITECTURE=AMD64`，且不提供 `PROCESSOR_ARCHITEW6432`。旧实现会寻找不存在的 `windows-amd64_cli.exe`。修正后的模拟检查让系统查询返回 `Architecture=12`、`AddressWidth=64`，并确认脚本选择 Arm64 程序。此检查验证选择逻辑，不代表已经在 Windows on Arm 硬件上运行。
