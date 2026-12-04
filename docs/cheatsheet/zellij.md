# Zellij 速查（Windows 试点）

> 基线：v0.46.1（2026-11-24 最新稳定版，winget `Zellij.Zellij`）。
> 试点范围：仅 Windows 11，RMUX 保留；Linux 仍用 tmux。键位为 zellij `default` preset，
> 不模拟 tmux 的 `C-b` 前缀。完整默认键位用 `zellij setup --dump-keybinds default` 核对。

## 会话

| 命令 / 键 | 作用 |
| --- | --- |
| `zellij` | 新建会话 |
| `zellij --session dev` | 新建命名会话 |
| `zellij list-sessions` | 列出会话 |
| `zellij attach dev` | 接入会话 |
| `zellij detach` / `Ctrl+d` | 脱离会话，进程继续运行 |
| `Ctrl+s` → `n` / `d` | 会话管理器：新建 / 脱离 |

## 面板与标签

| 键 | 作用 |
| --- | --- |
| `Ctrl+p` → `n` | 新建 pane |
| `Ctrl+p` → `d` / `r` | 在下方 / 右侧新建 pane |
| `Ctrl+p` → `h/j/k/l` | 焦点移动到左/下/上/右 pane |
| `Ctrl+p` → `x` | 关闭当前 pane |
| `Ctrl+p` → `f` | 当前 pane 全屏切换 |
| `Ctrl+t` → `n` | 新建 tab |
| `Ctrl+t` → `1`~`9` | 切换到第 N 个 tab |
| `Ctrl+t` → `x` | 关闭当前 tab |
| `Ctrl+r` → `h/j/k/l` | 调整 pane 大小 |

## 滚动、搜索与复制

| 键 | 作用 |
| --- | --- |
| `Ctrl+o` | 进入 scroll 模式 |
| `Ctrl+o` → `s` | 在滚动历史里搜索；`n` / `N` 跳转结果 |
| `Ctrl+o` → `v` → `y` | 选择文本并复制 |
| `Esc` | 退出 scroll / 当前模式 |
| 鼠标拖动选择 | 由 `copy_on_select true` 自动复制（本机配置） |

剪贴板默认走 OSC 52（`copy_on_select true`，无 `copy_command`）。试点期重点验证
Windows Terminal 下 yazi `c` 与 helix `y`/`p` 是否能写入本机剪贴板；若不通，
再在 `config/zellij/config.kdl` 里增加平台专用 `copy_command`。

## CLI 与 tmux / RMUX 对照

| tmux / RMUX | Zellij |
| --- | --- |
| `new-window -n name` | `zellij action new-tab --name name` |
| `split-window -h` | `zellij action new-pane --direction right` |
| `send-keys` | `zellij action send-keys` / `write-chars` |
| `capture-pane` | `zellij action dump-screen --full` |
| `select-pane` | `zellij action focus-pane-id` / `move-focus` |
| `select-window` | `zellij action go-to-tab-by-id` |
| `resize-pane` | `zellij action resize` |
| `list-panes` | `zellij action list-panes` |

创建 pane / tab 的 action 会返回 ID，可用于后续精确定位，避免索引漂移。

## 一键 agent 布局

在 zellij 会话内运行：

```powershell
.\scripts\win11\start-zellij.ps1
.\scripts\win11\start-zellij.ps1 -Name work -Directory D:\proj
.\scripts\win11\start-zellij.ps1 -Name demo -NewTerminalWindow
```

脚本新建命名 tab，左侧保留 shell，右侧运行 yazi，并切到该 tab。
会话检测依赖 zellij 注入的 `ZELLIJ` / `ZELLIJ_SESSION_NAME` 环境变量。

## 试点边界

- helix / yazi 的剪贴板代码仍是为 tmux 2.7 写的绕行分支，本次不改。
- `config/rmux/`、`scripts/win11/start-rmux.ps1` 与相关验证项全部保留，可随时回退。
- Linux 侧 `config/tmux/`、`agent-layout.sh` 未动。
