---
name: MT-notify
description: Windows Toast 通知：在需要用户确认、或任务完成时弹出右下角系统级 Toast 通知提醒用户（不打断工作、不弹置顶对话框）。用户提到弹通知/提醒我/弹窗提示时使用；且每次"需要用户确认"或"任务完成/结束"时必须主动使用本技能。
---

# MT-notify — Windows Toast 通知

## 用途

在以下时机**必须主动**弹 Toast 通知：

1. **需要用户确认时** — 弹「⚠️ 需要你的确认」，内容写清要确认的具体问题
2. **任务完成/结束时** — 弹「✅ 任务完成」，内容写结果摘要

Toast 是右下角系统级气泡，不打断、不遮挡、不弹置顶对话框。

## 调用方式（已实测，必须严格遵守）

脚本为**纯 ASCII**（PowerShell 5.1 会把无 BOM 的 UTF-8 脚本按 ANSI 读，中文乱码且可能吞换行破坏代码，所以脚本内不写中文）。中文文案全部走 `msg.txt`（UTF-8）。

分两步，在 pwsh 工具里执行（`<安装目录>` 换成实际安装路径，如 `E:\AI\dsh\home\skills\MT-notify`）：

```powershell
# 第 1 步：写消息文件（第1行=标题，其余=正文；必须 UTF-8 无 BOM）
$lines = @('⚠️ 需要你的确认','预算表第3步参数如何填？请在对话中回复')
[System.IO.File]::WriteAllLines('<安装目录>\msg.txt', $lines, (New-Object System.Text.UTF8Encoding $false))
# 第 2 步：通过开始菜单快捷方式触发（AppID 注册在快捷方式上）
Start-Process "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\DSH Notify.lnk"
```

⚠️ **禁止**直接 `-File` 跑 `dsh_toast.ps1`：Toast 进程需要 AppUserModelID（注册在快捷方式上），直接跑报 "The process has no package identity"，Toast 弹不出。
⚠️ msg.txt 必须写在**安装目录**下（脚本从自身目录读取并删除它），不要写 `$env:TEMP`：沙箱子进程 TEMP 不稳定。

## 使用规则

- 调用后**必须**在对话里同时给出完整内容，通知只是提醒"来看一眼"。
- 正文不要塞大段文字，Toast 显示空间有限，一句话即可。
- 每次会话只需弹一次，不要连环刷屏。
- 依赖说明：Toast 的 AppUserModelID `DSH Notify` 注册在开始菜单快捷方式 `%APPDATA%\Microsoft\Windows\Start Menu\Programs\DSH Notify.lnk` 上（install.ps1 自动创建，指向 `wscript.exe` + `<安装目录>\launch_toast.vbs`，VBS 以完全隐藏窗口启动 ps1，避免命令行闪现）。如果通知不弹了，先检查该 .lnk 是否还在、目标是否如上；丢了就重跑 install.ps1。
- 不要改用气泡通知（notify.py 旧方案）或置顶 MessageBox —— 前者会被 Windows 吞掉，后者打断工作，均已实测被否决。
