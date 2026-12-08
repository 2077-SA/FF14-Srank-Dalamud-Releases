# Fusion 卫月远程更新发布规则

## 固定玩家订阅入口（不得迁移或遗漏）

https://raw.githubusercontent.com/2077-SA/FF14-Srank-Desktop-Releases/main/dalamud/pluginmaster.json

这是现有玩家安装来源 URL。即使安装包存放在独立卫月 Releases 仓库，也不得要求玩家更换此 URL。

同时维护兼容入口：https://raw.githubusercontent.com/2077-SA/FF14-Srank-Dalamud-Releases/main/pluginmaster.json

## 每次发布必须完成

1. 检查实际 CN SDK 编译、回归测试、包内版本和 API、SHA-256；真实游戏验证未完成时明确标注。
2. 将版本化 ZIP 发布到独立卫月 Releases，重新下载校验；不覆盖旧版本，不修改桌面端 latest。
3. 保留 InternalName=AetherGameBridge 及原有订阅 URL；两个索引的该条目 AssemblyVersion、API、兼容性、三个下载 URL、Changelog 同步。其他插件条目不得修改。
4. 重新读取上述两个原始 URL，确认新版和三个下载链接一致；任一失败均不得报告远程推送完成。
5. 界面版本应使用程序集版本，不得用硬编码文字当作实际安装版本。

2026-12-08：1.8.7.0 是 1.8.6.0 的增量修复并包含其功能。两个历史 Release 均保留；从 1.8.5 直接更新至 1.8.7，不需要安装两个版本。
