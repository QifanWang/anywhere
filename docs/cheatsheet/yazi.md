# yazi

配置源文件：`../../config/yazi/{yazi,keymap,theme}.toml`、`../../config/yazi/init.lua`、`../../config/yazi/plugins/`。

基础：

| 命令 | 作用 |
| --- | --- |
| `yazi` | 从当前目录启动 |
| `yazi /path/to/dir` | 从指定目录启动 |
| `yazi file.txt` | 启动并定位到文件 |

## 导航（默认键位）

| 按键 | 作用 |
| --- | --- |
| `j` / `k`、`↓` / `↑` | 下 / 上移动 |
| `l` / `→`、`Enter` | 进入目录或打开文件 |
| `h` / `←` | 返回上级目录 |
| `H` / `L` | 历史后退 / 前进 |
| `1`..`9` | 切换标签页 |
| `[` / `]` | 上一个 / 下一个标签页 |
| `{` / `}` | 交换标签页位置 |
| `~` / `F1` | 帮助 |
| `q` | 退出 |

## 选择与文件操作

| 按键 | 作用 |
| --- | --- |
| `Space` | 切换选中并下移 |
| `Ctrl+A` | 全选 |
| `Ctrl+R` | 反选 |
| `v` / `V` | 进入 / 退出可视模式 |
| `y` | 复制（yank） |
| `x` | 剪切 |
| `p` | 粘贴 |
| `P` | 强制粘贴（覆盖） |
| `Y` / `X` | 清空复制/剪切状态 |
| `d` | 移到回收站 |
| `D` | 永久删除 |
| `r` | 重命名 |
| `a` | 新建文件 |
| `A` | 批量新建 |
| `Esc` | 取消当前操作 |

## 查找与视图

| 按键 | 作用 |
| --- | --- |
| `s` | 用 `fd` 搜索文件 |
| `S` | 用 `rg` 搜索内容 |
| `f` | 过滤当前列表（智能大小写） |
| `/` | 逐字查找并跳转 |
| `?` | 反向逐字查找 |
| `n` / `N` | 跳到下一个 / 上一个匹配 |
| `.` | 显示/隐藏隐藏文件 |
| `o` | 使用 opener 打开 |
| `O` | 选择 opener 后打开 |
| `;` | 交互执行 shell 命令 |
| `:` | 阻塞式执行 shell 命令 |

本仓库 `keymap.toml` 额外添加（以 `g` 开头的前缀键）：

| 按键 | 作用 | 平台 |
| --- | --- | --- |
| `g h` | 跳转到家目录 | 全平台 |
| `g d` | 跳转到下载目录（Windows 为 `%USERPROFILE%\Downloads`，Unix 为 `~/Downloads`） | 全平台 |
| `g c` | 跳转到配置目录（Windows 为 `%USERPROFILE%\anywhere`，Unix 为 `~/.config`） | 全平台 |
| `g f` | 平铺展开视图（fd 引擎，最多 3 层；依赖 fd） | 仅 Unix（`for = "unix"`） |
| `g i` | 拉起 lazygit（暂存 / 提交 / diff / stash；依赖 lazygit） | 仅 Unix（`for = "unix"`） |
| `g v` | 列出 Git 变更文件（`vcs-files.yazi` 插件的 `vcs://` 虚拟视图） | 仅 Unix（`for = "unix"`） |
| `z` | 模糊搜索（内置 fzf 插件，候选源为 fd；依赖 fzf 二进制） | 全平台（需 fzf） |
| `c` | 复制路径到**系统**剪贴板（`osc52.yazi` 插件；多选时全部路径按行连接，无选中取悬停项） | 仅 Unix（`for = "unix"`） |

> markdown 文件预览由 glow 插件渲染（目录由 eza 插件树状预览）；`o` 用 glow 精读，`O` 交互选择 glow / hx / edit。win11 下 glow 的 opener 与预览共用 `../../config/yazi/scripts/glow.ps1`，不依赖 sh/sed/less；`o` 走脚本的 `-Pager` 全屏分页模式（对应 Unix 的 `less -R`），`space/f` 下一页、`b` 上一页、`j/k` 单行、`q` 退出回到 yazi；hx opener 为全平台。shell 侧另有 `y`（退出 yazi 后 cd 到浏览目录）、`yg`（选文件后 glow 精读）、`gw`（按 pane 宽度渲染）三个 wrapper：Unix 见 `../../config/shell/env.sh`，win11 见 `../../config/shell/profile.ps1`（用法见 `powershell.md`）。`g f` / `g i` / `g v` 在 `keymap.toml` 中声明为 `for = "unix"`，win11 不会生效；`z` 依赖 fzf 二进制，win11 已由 `install.ps1` 安装。`c` 同样为 `for = "unix"`：OSC 52 需支持它的外层终端（VSCode 终端 / Windows Terminal / iTerm2 / kitty，见 [tmux.md](tmux.md)）；tmux 内自动绕过 tmux 直写 client tty。焦点机制：OSC 52 只在终端获得焦点时生效，复制后直接去目标 app 粘贴。

---

## 原始速查（andy-tui-helper 档案，逐字收录外层 cheat-sheet.md 的 yazi 段）

> 本节按外层权威来源原文保留；与上文平台标签等记录可能有差异，两套说法并存，不重写上文任何行。

| 键 | 作用 |
|---|---|
| `j` / `k`、`gg` / `G` | 下 / 上、首 / 尾 |
| `h` / `l` | 父目录 / 进入子目录 |
| `Enter` / `o` | open；`O` 交互式选打开方式（glow / hx） |
| `q` / `Q` | 退出 / 退出但不写 cwd-file |
| `y` / `x` / `p` | yank / cut / paste；`Y` 取消 yank |
| `c c` / `c d` / `c f` | 复制路径 / 目录路径 / 文件名 |
| `/` / `?` | 向后 / 向前查找文件；`f` 智能过滤（smart） |
| `s` / `S` | 按文件名搜（fd，精确）/ 按内容搜（rg） |
| `z` | **fzf 模糊跳转**：全目录模糊搜索，回车跳转/进入；`Tab` 多选 |
| `g i` | **lazygit**：暂存区 / 提交 / diff / stash（`q` 退出回 yazi） |
| `g v` | **列出 Git 变更文件**（diff HEAD + 未跟踪，vcs:// 虚拟视图） |
| `;` / `:` | 交互式 shell / 阻塞式 shell |
| `g h` / `g c` / `g Space` | 跳到 `~` / `~/.config` / 交互式跳转 |
| `g f` | **平铺展开**：当前目录最多 3 层文件全部平铺进列表（fd 引擎；`Esc` 离开） |
| `r`（文档预览页） | 重载 |

> 列表 **git 角标**已启用（git.yazi 插件）：文件名右侧 ASCII 角标
> `M` 改（橙=未暂存/紫=已暂存）`A` 增 `D` 删 `?` 未跟踪 `!` 冲突，零字体依赖
> （默认 Nerd Font 字形在部分终端是豆腐块，已在 `theme.toml [git]` 的 `*_sign` 改掉）。
> 仅在 git 仓库内显示。
> `S`（rg 内容搜索）依赖 ripgrep，本机未装该键不可用；模糊搜索用 `z`。

> 中栏图标已启用（`~/.config/yazi/theme.toml`）：**本地终端需 Nerd Font 字体**，
> 否则豆腐块；测试：`printf '\uf07b \ue73e\n'` 应显示文件夹/markdown 图标。

> yazi 无 `--help`（非 TTY 会报 `Not a tty`）；`ya --help` 可用。
> 右侧预览**已插件化**：`.md` → glow 渲染、目录 → eza 树（`~/.config/yazi/plugins/` 下）；
> 预览异常时删掉 `yazi.toml` 里 `prepend_previewers` 对应段即回退内置预览。
> agent 布局的右 pane 与全局共用同一份配置（`~/.config/yazi/`，三栏 `[1,4,3]`）。
