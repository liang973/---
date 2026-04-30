# 申请表内容

## 04 具体成果描述

我目前主要在做面向 AI 编程工具的本地代理与账号配置自动化，核心目标是让 Codex、Claude Code、Gemini CLI 等 Agent 工具可以通过统一入口调用不同底层模型，并降低重复登录、手动改配置、账号额度切换和协议不兼容带来的使用成本。当前成果是一个围绕 CLIProxyAPI 方向制作的小工具 Codex CPA Connector：它可以把 Codex Desktop 的 `openai_base_url` 安全地指向本地 CLIProxyAPI 服务，修改前自动备份原配置，并提供本地测试来验证“替换已有地址、插入缺失地址、保留其他配置、生成备份”等关键行为。AI Agent 在这个过程中主要参与项目方向梳理、脚本行为拆解、测试设计、PowerShell 实现、README 与申请材料生成；我负责确认本地使用场景、配置路径和最终用途。这个成果解决的核心痛点是：多 Agent 编程工具在本地接入代理服务时配置分散、容易出错、恢复成本高。后续我计划继续扩展端口探测、配置恢复、连接诊断和多工具配置检查，让它成为一个更完整的 AI 编程环境自检与修复工具。

## 05 证明材料建议

优先填写 GitHub 项目地址：

```text
https://github.com/liang973/---
```

可上传或截图的材料：

- GitHub 仓库首页 README；
- `docs/application-evidence.md`；
- 运行 `powershell -ExecutionPolicy Bypass -File .\tests\run-tests.ps1` 后显示 `All tests passed.` 的终端截图；
- Codex / Claude Code / CLIProxyAPI 本地工作流截图。
