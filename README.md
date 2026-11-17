# MT-notify

Windows Toast 通知插件（DSH 技能包）：让 AI 助手在**需要用户确认**或**任务完成**时，弹出右下角系统级 Toast 通知 + 提醒你看一眼。不打断工作、不弹置顶对话框。

## 为什么需要它

AI 助手长任务执行中，等你确认时你可能没盯着屏幕；任务跑完了你也不知道。MT-notify 让助手在这些时机主动弹 Toast，你及时回来。

## 特性

- 系统级 Toast（右下角气泡），无窗口闪现、无置顶弹窗
- 中文标题/正文任意写（脚本纯 ASCII，文案走 UTF-8 `msg.txt`，规避 PowerShell 5.1 编码坑）
- `wscript` 完全隐藏窗口启动 PowerShell，无黑框
- 一键安装：自动复制技能文件、创建开始菜单快捷方式并写入 AppUserModelID（Toast 弹出的关键）、弹测试通知

## 安装

```powershell
git clone https://github.com/zw8519807/MT-notify.git
powershell -NoProfile -ExecutionPolicy Bypass -File MT-notify\install.ps1 -SkillsDir "<你的 DSH home>\skills"
```

`-SkillsDir` 不传时默认取 `$env:DSH_HOME\skills`。装完右下角会弹一条测试通知。

## AI 助手调用方式

见 [SKILL.md](SKILL.md)（安装后助手按此协议调用）。核心两步：写 `msg.txt`（第 1 行标题，其余正文，UTF-8 无 BOM）→ `Start-Process` 开始菜单的 `DSH Notify.lnk`。

## 原理

1. `msg.txt` 承载中文文案（UTF-8），`dsh_toast.ps1` 读取后展示并删除
2. Toast 必须由带 AppUserModelID 的进程发出——该 ID 注册在开始菜单快捷方式 `DSH Notify.lnk` 上（`install.ps1` 通过 COM `IPropertyStore` 写入 `System.AppUserModel.ID`）
3. 快捷方式 → `wscript.exe` → `launch_toast.vbs`（隐藏窗口）→ PowerShell 脚本

直接 `-File` 运行 ps1 会报 "The process has no package identity"，务必走快捷方式。

## License

MIT
