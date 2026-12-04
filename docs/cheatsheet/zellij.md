# Zellij 速查（Windows 试点）

> 基线：v0.46.1（2026-11-24 最新稳定版，winget `Zellij.Zellij`）。
> 试点范围：仅 Windows 11，RMUX 保留；Linux 仍用 tmux。
> 键位：自定义第三预设 `tmux-style`（`config/zellij/keybinds/tmux-style.kdl`）——
> 默认 `locked` 模式透传按键，`Ctrl b` 进 Tmux 模式，`Ctrl g` 进 Normal 后可用单字母模式键。

## 模式入口

| 键 | 作用 |
| --- | --- |
| `Ctrl b` | 从 locked / normal 进入 **Tmux 模式**（操作后大多回 locked） |
| `Ctrl g` | 解锁：locked → normal；在 normal 中再按回 locked |
| `Ctrl g` → `p` / `t` / `r` / `s` / `o` / `m` | Pane / Tab / Resize / Scroll / Session / Move 模式 |
| `Esc` / `Enter` | 退出当前模式回 locked |
| `Ctrl q` | 退出 zellij |

## Tmux 模式（`Ctrl b` 起手）

| 键 | 作用 |
| --- | --- |
| `Ctrl b` → `%` | 右侧新建 pane |
| `Ctrl b` → `"` | 下方新建 pane |
| `Ctrl b` → `h/j/k/l` 或方向键 | 移动 pane 焦点 |
| `Ctrl b` → `o` | 下一个 pane |
| `Ctrl b` → `x` | 关闭当前 pane |
| `Ctrl b` → `z` | 当前 pane 全屏切换 |
| `Ctrl b` → `c` | 新建 tab |
| `Ctrl b` → `p` / `n` | 上一个 / 下一个 tab |
| `Ctrl b` → `,` | 重命名 tab |
| `Ctrl b` → `1`~`9`（Normal 下 `Ctrl g` → `t` → 数字） | 切到第 N 个 tab |
| `Ctrl b` → `[` | 进入 Scroll 模式 |
| `Ctrl b` → `d` | detach |
| `Ctrl b` → `Space` | 切换布局 |
| `Ctrl b` 连按两次 | 向 pane 发送字面量 `Ctrl-b`（等同 tmux `send-prefix`） |

## 会话

| 命令 | 作用 |
| --- | --- |
| `zellij` | 新建会话 |
| `zellij --session dev` | 新建命名会话 |
| `zellij list-sessions` | 列出会话 |
| `zellij attach dev` | 接入会话 |
| `zellij detach` | 脱离会话，进程继续运行 |

## 滚动、搜索与复制

`Ctrl b` → `[` 进入 Scroll 后：

| 键 | 作用 |
| --- | --- |
| `j/k` 或方向键 | 上下滚动 |
| `Ctrl f` / `Ctrl b` | 翻页下 / 上 |
| `f` → 输入关键词 → `Enter` | 搜索（搜索模式用 `n` / `p` 跳结果） |
| `c` | 复制上一条命令输出 |
| `Esc` | 回 locked |

鼠标拖动选择由 `copy_on_select true` 自动写入剪贴板。剪贴板默认走 OSC 52，
试点期重点验证 Windows Terminal 下 yazi `c` 与 helix `y`/`p` 是否写入本机剪贴板；
若不通，再考虑平台专用 `copy_command`。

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

## 预设维护

- `tmux-style.kdl` 以官方 v0.46.1 的 `unlock-first` 为底稿，并入同版本 `default` 的 `tmux {}` 块；动作后统一回 `locked`。
- 升级 zellij 后，用 `zellij setup --dump-keybinds default` / `unlock-first` 与该文件 diff，同步上游新增绑定。
- 想临时试官方预设：`zellij options --keybinds-preset default` 或 `unlock-first`。

## 试点边界

- helix / yazi 的剪贴板代码仍是为 tmux 2.7 写的绕行分支，本次不改。
- `config/rmux/`、`scripts/win11/start-rmux.ps1` 与相关验证项全部保留，可随时回退。
- Linux 侧 `config/tmux/`、`agent-layout.sh` 未动。
