# FF14 SrankFlag · 魔法水桶 · 公开发行仓库

本仓库仅提供卫月（Dalamud）订阅索引、Release 插件包与 SHA-256 校验文件；插件源码保存在单独的私有仓库 `2077-SA/FF14-Srank-Dalamud`。

## 订阅索引

- `pluginmaster.json`：卫月插件订阅与远程更新索引。
- `icon.png`：插件图标。
- `Releases/v1.2.14.6/`：发行包与校验文件的仓库内留档；实际下载以 GitHub Release 附件为准。

## 当前版本

- v1.2.14.6 · Dalamud API Level 15
- Release：https://github.com/2077-SA/FF14-Srank-Dalamud-Releases/releases/tag/v1.2.14.6
- 插件包：`SrankFlag.zip`（47 只 S 怪候选点位图共 94 张）
- 校验：`SHA256SUMS.txt`，ZIP 的 SHA-256 以该文件为准。

## 安全说明

- 本仓库不含插件源码、私有配置或凭据。
- Release 中的 SHA-256 仅用于校验 ZIP 完整性，不等于 Windows 代码签名。
- 不要在 Issue、提交记录或附件中上传密码、令牌或私有配置。

## v1.2.14.6 启用失败：找不到 SrankFlag.dll

若日志显示 `installedPlugins/SrankFlag/1.2.14.6/SrankFlag.dll did not exist`，先在卫月卸载并重新安装该版本，确认使用本仓库的订阅地址，不同时加载开发版。如果仍缺失，关闭游戏与启动器，下载 [`tools/Repair-SrankFlag-1.2.14.6.ps1`](tools/Repair-SrankFlag-1.2.14.6.ps1) 并在 PowerShell 中手动运行：

```powershell
.\Repair-SrankFlag-1.2.14.6.ps1
# 已下载官方发行 ZIP 时：
.\Repair-SrankFlag-1.2.14.6.ps1 -ZipPath 'C:\Downloads\SrankFlag.zip'
```

脚本限定 v1.2.14.6，校验发行 ZIP 的固定 SHA-256、插件标识和资源数量，仅恢复缺失的安装文件，保留现有本地 manifest、配置与数据，不关闭安全防护。如果本地 manifest 缺失或其他程序集与官方发行包不一致，应通过卫月重新安装。若修复后 DLL 再次消失，请查看安全软件隔离记录和卫月日志，不要直接禁用安全软件。此修复处理安装文件缺失，不保证解决其他运行时异常。
