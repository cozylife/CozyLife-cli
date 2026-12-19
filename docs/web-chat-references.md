# 网页聊天产品接入 CozyLife 的参考资料

核对日期为 2026-12-19。以下结论来自产品官方文档，未登录网页账号实测。

[CozyLife 的 Model Context Protocol（模型上下文协议）服务](../README.zh-CN.md#model-context-protocol-服务)使用 Streamable Hypertext Transfer Protocol（可流式传输的超文本传输协议）。客户端需要向 `/mcp` 发送 `Authorization: Bearer <令牌>`，令牌取自 `CL_MCP_AUTH_TOKEN`。托管平台需要能访问服务，可使用平台支持的私有隧道或 Hypertext Transfer Protocol Secure（安全超文本传输协议，HTTPS）地址。

## ChatGPT 通过私有隧道连接

- [OpenAI 工作区权限说明](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)和[插件连接指南](https://developers.openai.com/plugins/deploy/connect-chatgpt)说明了谁可以创建连接、如何安装和测试插件。当前 [Add custom MCP server 表单](https://developers.openai.com/api/docs/guides/custom-mcp-server)列出 OAuth（委托授权）、免认证和两者混用，未列出填写固定 Bearer 令牌的选项。
- [Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels) 需要关联目标工作区。OpenAI 运行密钥用于访问隧道服务。[隧道客户端的静态请求头配置](https://github.com/openai/tunnel-client/blob/v0.0.23/docs/configuration.md?plain=1#L867-L894)让本机客户端向 CozyLife 发送独立的固定令牌。ChatGPT 端选择免认证时，所有能使用隧道的调用者都能使用该令牌对应的权限。仅在能限制调用者的私有环境中使用。
- 面向多用户的方案还需实现[授权服务发现、OAuth 2.1 授权码流程和令牌校验](https://developers.openai.com/plugins/build/auth)。[Laravel Passport](https://laravel.com/php/docs/passport) 提供 OAuth 2.0 授权服务器，可作为实现基础。公开发布插件需要[稳定的公网 HTTPS 地址和符合要求的认证方式](https://developers.openai.com/plugins/build/plugins)，不能直接提交使用固定令牌的私有隧道配置。

本地验证使用本仓库的 `linux-amd64_cli` 和 OpenAI [`tunnel-client` 0.0.23](https://github.com/openai/tunnel-client/releases/tag/v0.0.23)。直接用 `curl` 调用 `/mcp` 的 `tools/list`，不带令牌和令牌错误均返回 `401`，正确令牌返回 `200` 和 8 个工具。使用 [`tunnel-client dev proxy`](https://github.com/openai/tunnel-client/blob/v0.0.23/docs/development.md) 在本机模拟隧道服务，通过客户端添加认证请求头后，初始化、列出工具和调用 `cozylife_dpid_lookup` 均成功。型号 `0GaoKo` 返回 `dpids` 为 `[1, 2, 3, 31]`。该检查不涉及真实 ChatGPT 工作区、账号设备查询或设备控制。

## 网页端明确支持固定 Bearer 令牌

- **Claude.ai** 的[自定义远程连接器](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)通常需要 Anthropic 云端通过 HTTPS 443 端口访问服务。Free、Pro、Max、Ultra、Team 和 Enterprise 均支持[固定请求头](https://claude.com/docs/connectors/custom/add-unlisted#authenticate-with-request-headers)，Free 限一个自定义连接器。选择 `API key`（Application Programming Interface key，应用程序编程接口密钥）并把 `Send as` 设为 `Authorization: Bearer` 时，只填令牌原值。没有 `API key` 选项时，选择 `No sign-in`，在 `Request headers` 中将 `Authorization` 设为 `Bearer <令牌>`。Team 和 Enterprise 的连接器使用者共享固定凭据的权限。写操作可[设置为每次调用前询问](https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities)。
- **Mistral Vibe Work** 的[网页端](https://docs.mistral.ai/getting-started/quickstarts/vibe-work/first-task)由管理员添加[自定义连接器](https://docs.mistral.ai/vibe/work/web/connectors/mcp-connectors)。Free 和 Pro 的账号所有者默认是管理员。服务需提供有效的 HTTPS 证书。连接器自动识别 Bearer 令牌、Basic Authentication（基本认证）、OAuth 2.1（委托授权）或免认证。读写工具均可逐项设置为每次询问或始终允许。
- **Open WebUI（自托管）** 的[远程服务器配置](https://docs.openwebui.com/features/tools/mcp/)由管理员添加。选择 `Bearer` 后，所有获准使用该连接的用户共享同一令牌。服务地址只需后端可达，可通过 `Function Name Filter List` 限制可用工具。[工具调用默认直接执行](https://docs.openwebui.com/features/tools/)。如需逐次确认，管理员先启用实验功能 `Tool Permissions`，再在对话中选择 `Ask for approval`。

## 网页端可添加服务器，固定 Bearer 令牌仍需核实

- **Perplexity** 的[发布说明](https://www.perplexity.ai/changelog/what-we-shipped---march-13-2026)列出 Pro、Max 和 Enterprise，支持在对话和 Perplexity Computer 中调用工具。[远程连接器指南](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors)仅在命令行参数 `--auth api-key` 的说明中明确写出 Perplexity Computer 将密钥作为 Bearer 令牌发送。网页表单支持静态 `API Key`，未说明是否发送 `Authorization: Bearer <令牌>`。除 Cloudflare Access 专用字段外，表单不提供自定义请求头。
  - 个人账号在侧栏选择 `Plugins → Add custom → Add MCP connector → Remote`，填写名称和以 `/mcp` 结尾的 HTTPS 地址。在 `Advanced` 中选择 `Streamable HTTP` 和 `API Key`，填写密钥，勾选风险确认后点击 `Add as plugin`。如插件页显示 `Connect`，点击完成连接。
  - 在 `Plugins → Installed` 打开插件，确认连接器[显示 `Connected`](https://www.perplexity.ai/help-center/en/articles/2026100701-what-are-plugins)。[普通对话通过 `+ → Use a plugin` 选择插件](https://www.perplexity.ai/help-center/en/articles/2026091802-troubleshooting-connectors)，Perplexity Computer 可输入 `/` 后从 `Plugins` 选择。
  - [远程连接器可执行写操作](https://www.perplexity.ai/help-center/en/articles/11502712-local-and-remote-mcps-for-perplexity)。如需逐次确认，在[连接器详情页](https://www.perplexity.ai/help-center/en/articles/2026100703-where-did-connectors-and-skills-go)将对应工具设为 [`Always ask`](https://www.perplexity.ai/changelog/computer-in-email-gpt-5-6-terra-luna-and-grok-4-6)，审批时只允许本次操作。
- **Google Gemini 个人账号**可在 [gemini.google.com 的 Connected Apps 中添加自定义应用](https://support.google.com/gemini/answer/17209137?hl=en)。用户须在美国、年满 18 岁、使用英语并开启历史记录。工作和学校账号无法使用此入口。写操作均需手动确认。[Gemini Apps Developer Mode](https://developers.google.com/connected-apps/mcp/dev-mode/usage) 说明可自动注册 OAuth 客户端或手填客户端标识和密钥，未列出固定 Bearer 令牌配置。
- **Google 组织产品**另有管理员入口。[Gemini Team 的 Standard 和 Premium 套餐](https://docs.cloud.google.com/gemini-enterprise/client/team/admin/custom-mcp-server)允许管理员添加服务器，并[按工具设置允许、询问或禁止](https://docs.cloud.google.com/gemini-enterprise/client/team/admin/manage-connectors)。[Gemini Enterprise 的自定义服务器数据存储](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/custom-mcp-server/set-up-custom-mcp-server)默认关闭所有工具，启用后默认需要用户确认。两处均列出 OAuth 2.0 授权码流程和免认证。Gemini Enterprise 发送的 Bearer 令牌由授权服务器签发，文档未列出直接填写固定令牌的选项。
