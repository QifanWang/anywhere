# 现代 TUI 工作流缺口分析

> 状态：**分析记录，未实施**。基于 2026-11 仓库现状；只记录缺口，不含改动方案。

## 结论

单点工具（终端复用 / 文件管理 / 查找 / Git / 编辑 / Markdown 阅读）已配齐。缺的不是再装一个工具，而是三层：**shell 交互层**、**Windows 侧同等体验**、**工具链生命周期管理**。

## 1. Shell 交互层：整套缺席（最大缺口）

文档已两处承认：

- `docs/win11-toolchain.md:39`：`Shell 的历史命令与智能提示**当前不配置**`
- `docs/linux-fedora-toolchain.md:43-44`：历史命令 / 智能提示均为「当前不配置」

全仓库搜索 `zoxide` / `atuin` / `starship` / `PSReadLine` / `autosuggestions` 零命中。当前 shell 侧只有 `config/shell/env.sh:21-43` 的三个 wrapper 与两个 FZF 变量：

- `y`：退出 yazi 后 `cd` 到浏览目录
- `yg`：选文件后 glow 精读
- `gw`：按 pane 宽度渲染

容易误判的是 `z`：`config/yazi/keymap.toml` 的 `z` 是 yazi **内部模糊搜文件**，不是 zoxide 那种按访问频率跳目录；两者不重叠。

所有 TUI 都会「退回 shell」（yazi 的 `;` / `:`、tmux 新 pane、helix `:!`），shell 本身是短板放大器。通常补三件：

| 类别 | 工具 | 与现状的关系 |
| --- | --- | --- |
| 目录跳转 | `zoxide` | `z proj` 直达，与 `y`（浏览式进入）互补 |
| 历史检索 | `atuin` | 跨会话检索，替掉 `history | grep` |
| 提示符与提示 | `starship` + `zsh-autosuggestions` / `zsh-syntax-highlighting`；Windows 侧 `PSReadLine` 预测/历史搜索 + `oh-my-posh` | 当前两平台均无配置 |

Windows 侧另有具体断点：`$PROFILE` 的别名加载靠手工改（`docs/win11-toolchain.md` §3.2），而 `scripts/win11/verify.ps1:72-78` 只检查 `ll` 是否存在，不检查 profile 是否被正确加载。

## 2. Windows 侧工作流残缺

`docs/toolchain.yaml:60-63` 已写明：

```yaml
- role: Shell wrapper
  win11: 未配置
  linux: y / yg / gw
```

三处断点：

1. `config/yazi/keymap.toml:56-72` 的 `g f` / `g i` / `g v` 全部 `for = "unix"` → Windows 文件管理器里没有 lazygit 入口、没有变更文件视图。
2. 共用配置里写死了 `tmux`：`config/helix/config.toml:39` 的 `yank = { command = "tmux", args = ["show-buffer"] }`，而 Windows 复用器命令是 `rmux`（`config/rmux/rmux.conf`）。在 Windows 上这条粘贴链很可能不通——这是「同一工具配置尽量共用一份」约定的隐藏漏洞。
3. yazi 的 Windows opener 落到 `code %s`（`config/yazi/yazi.toml:78`），但 `scripts/win11/install.ps1:50-59` 的安装计划只有 8 个工具、不含 VS Code，`O` 菜单里的「Edit in VS Code」可能打不开。

## 3. 查看/观测类工具缺位（按场景补，非必需）

- `btop`、`dust` / `dua`：SSH 服务器场景下看系统状态与磁盘占用，当前没有。
- `bat`、`delta`：yazi 预览只定制了 md(glow) 与目录(eza)（`config/yazi/yazi.toml:39-44`），其余文本走内置；命令行 git diff 也没有专门渲染器。
- `tldr`：速查目前是静态 md，没有交互式命令查询入口。

## 4. 工程化与生命周期

- **没有单一版本源**：`scripts/linux-fedora/install.sh:22-25` 硬编码版本，`docs/toolchain.yaml` 再写一遍，`scripts/win11/install.ps1` 交给 winget 自动升最新。升级要「改脚本 + 同步文档」，已经漂移：`docs/cheatsheet/yazi.md:75` 仍写「win11 的 `install.ps1` 未安装 fzf」，但脚本第 57 行明确装了。
- **没有 update / uninstall / doctor**：Linux 是「已装就跳过，升级要改版本号并先删旧二进制」（`install.sh:14`），Windows 只会升不会回滚，两边都没有反向操作。
- **shell 集成不幂等**：两个 `bootstrap` 都只打印「请手动加这两行」（`scripts/linux-fedora/bootstrap.sh:65-68`），不写入 rc / `$PROFILE`；装完靠 `verify` 才发现漏了。
- **没有静态校验**：TOML / Lua / YAML 语法、`toolchain.yaml` 与脚本版本一致性、链接目标存在性，全靠人工与目标机上的 `verify`。
- **macOS 只有占位 README**（`scripts/mac/README.md`），但多个 config 文件头写「macOS 可用」——声称支持而无落地脚本。

## 5. 会话层（刻意选择，可不动）

`config/tmux/tmux.conf:6-8` 开头声明「刻意保持极简」，没有 TPM / resurrect / 与 helix 联动的窗格导航。属于设计取舍而非遗漏，除非需要会话断电恢复。

## 优先级

| 优先级 | 内容 |
| --- | --- |
| P0 | shell 三件套（zoxide / atuin / 提示符与提示）；Windows 工作流对齐（wrapper / 剪贴板 / profile 自动化） |
| P1 | `btop` / `dust` 等观测工具 |
| P2 | 版本单一源、update / uninstall、bootstrap 幂等写入、静态校验、macOS 落地 |

---

## 原始速查（andy-tui-helper 档案，逐字收录外层 guide.md）

> 上文是 2026-11 的「缺口分析」记录；本节逐字收录仓库外层权威来源 `guide.md`（只读）的
> 完整工作流内容，代表当前实测结论。两套语境并存，遇到与仓库内部配置或其它文档不一致时，
> 按本节原文保留，不改写上文及 `docs/cheatsheet/**` 的既有行。

### 原始速查：§1 分工原则

**tmux 做编排，不把工具硬塞进彼此的配置。**

| 层 | 工具 | 职责 |
|---|---|---|
| 编排 | `tmux` | 会话/窗口/pane、现场保持、copy-mode 搜索 |
| 导航 | `yazi` | 浏览目录、筛选、批量操作、复制路径、跳转 |
| 精读 | `glow` | markdown 渲染阅读、配色排版 |
| 编辑 | `helix` | 模态编辑、内置 LSP，yazi `o`/`e` 与 `git commit` 默认编辑器 |
| git | `lazygit` | 暂存/提交/diff/stash，对标 VSCode Git 面板（yazi `gi` 拉起） |
| 快查 | `eza` | 目录树、git 状态、按时间排序 |
| 模糊查找 | `fzf` | yazi `z` 键全目录模糊跳转；命令行管道过滤 |
| 检索 | `rg` / `fd` | 内容搜索（yazi 的 `S` 也直接调 ripgrep，本机未装 rg 时用 `z`） |

glow / eza 均已接成 yazi 的预览器（见 §6）：markdown 右栏 glow 渲染、目录右栏 eza 树状 + git 状态。tmux pane + 路径传递的方式仍保留，适合精读长文（`C-s` 搜索、滚动翻页）或大范围浏览目录树，与预览器不冲突。

### 原始速查：§2 推荐布局

```
┌────────────────────┬──────────────────────────────┐
│ 左：yazi            │ 右：glow                      │
│ 导航 / 筛选 / 定位  │ 渲染精读 / 搜索                │
│ 约 38%             │ 约 62%（≤120 列）             │
├────────────────────┤                              │
│ 左下：shell         │                              │
│ eza / rg / git     │                              │
└────────────────────┴──────────────────────────────┘
```

手工：`C-b %`（左右）→ 左 pane `yazi` → `C-b o` 到右 pane → `glow <file>` →
`C-b o` 回左 pane → `C-b "`（上下）切出矮 pane 跑 `eza`。
已有 `~/.tmux.conf` 配了 `bind c/%/\"` 全部带 `-c "#{pane_current_path}"`，分屏自动继承目录。

一键脚本 `work-layout.sh` 已于 2026-11-18 移除（实际未使用；agent 布局脚本与 `y`/`yg`
wrapper 已覆盖其场景）。三 pane 布局仍可按上面手工步骤搭建。

**宽度是关键**：glow v3 在 `width: 0` 时最多用到 120 列。本机单 pane 178 列会有明显右侧黑区；
分屏后各 pane 实测为 70 / 82 / 95 / 107 列，全部 ≤120，黑区自然消失。
若必须在宽 pane 里看，`GLOW_WIDTH="$(tput cols)" glow doc.md` 可绕开上限（显式非 0 的 width 不进 cap 分支）。

#### agent 布局：左 shell + 右 yazi 两栏（2026-11-17 新增；11-18 加 o 键精读）

```
┌──────────────────────────────┬─────────────────────────────┐
│ 左：shell（默认 55%）          │ 右：yazi（默认 45%）         │
│ 跑各种 CLI agent              │ ┌────┬────────┬─────────┐ │
│                              │ │父栏│当前目录 │ 预览    │ │
│                              │ │    │列表     │         │ │
│                              │ └────┴────────┴─────────┘ │
└──────────────────────────────┴─────────────────────────────┘
```

一键：`bash ~/andy-tui-helper/scripts/agent-layout.sh [dir] [右%]`。

实现要点：右 pane 直接用全局配置启动（2026-11-18 起原 yazi-work 专用配置已废弃合并，
`~/.config/yazi/yazi.toml` 三栏 `ratio = [1, 4, 3]`：父目录 + 当前目录 + 预览）。
鼠标点击或方向键选中条目，右半栏即预览（目录 → eza 树，`.md` → glow 渲染）。
`q` 退出后右 pane 变回普通 shell。

选中后的动作由 `[open] prepend_rules` 接管（2026-11-18 新增）：`.md` 按 `o`/`Enter`
→ glow 渲染后进 `less -R` 分页（`q` 退回 yazi）；`O` 交互式选 glow / edit；
其他文本 → `$EDITOR` 编辑。
⚠️ opener 不能用 `PAGER='less -R' glow -p`：glow 在 TTY 下输出 OSC 8 超链接
（BEL 结尾），本机 **less 530 不支持 OSC 8（需 ≥590）**，会把序列拆坏显示成
`8:id=...;https://...^G`。`-p` 无法插过滤（pager 由 glow 内部拉起），opener 因此
改为显式管道 `glow - < %s | sed 剥 OSC 8 | less -R`，并显式 `GLOW_WIDTH="$(tput cols)"`
（stdout 非 TTY 时 glow 宽度兜底 80；显式非 0 突破 120 列上限）。
⚠️ 与 previewers 同一个坑：`.md` 的 mime 实测是 `text/plain`（`file --mime-type` 验证），
open 规则必须 `url = "*.md"` 兜底，只写 `mime = "text/markdown"` 会让 `o` 直接落到
内置 edit（nano）；最后一条 `{ mime = "text/*", use = ["edit"] }` 顺带把内置 reveal
（xdg-open）移出列表——无 GUI 服务器上它会失败并以 "N left" 挂在任务队列。
想要纯单栏（无预览栏）把 `~/.config/yazi/yazi.toml` 的 ratio 改成 `[0, 1, 0]`
（保存即热生效），`o` 键精读不受影响。

预览偏窄时调脚本第二个参数加大右 pane 占比，或改全局 ratio（如 `[1, 3, 4]`，
保存即热生效）。

#### 中栏展开文件夹与图标（2026-11-18 新增）

**展开文件夹**：yazi 26.9.1 **无原生树形展开**（keymap mgr 段没有 expand/collapse 类
命令，已查官方文档核实）。两个替代：

1. **`gf` 平铺视图**（官方 workaround，`config/yazi/keymap.toml`）：
   `search_do --via=fd --args="-d 3"` 把当前目录最多 3 层的文件全部平铺进中栏列表。
   无树形缩进线，但深层文件一眼可见；`Esc` 离开。依赖 `fd 10.2.0`（musl 静态包，
   `~/.local/bin/fd`；装它顺带修复了 yazi 内置 `s` 键的 fd 文件名搜索）。
2. **右栏 eza 树**：预览插件 `eza --tree --level=2`，深度可调
   （`~/.config/yazi/plugins/eza.yazi/main.lua` 顶部 `TREE_LEVEL`）。

**中栏图标**：yazi musl 包默认主题**不含图标规则**（实测二进制无 Nerd Font 私有区
字符），已在 `config/yazi/theme.toml` 配置约 30 条规则（目录/扩展名/conds 兜底）。
**前提：本地终端字体为 Nerd Font**，否则豆腐块；测试 `printf '\uf07b \ue73e\n'`
应显示文件夹/markdown 图标。不支持时可把 `text` 换成 emoji（📁 📄），不依赖字体。
agent 布局的右 pane 与日常使用共用该全局主题（`~/.config/yazi/theme.toml`）。

### 原始速查：§3 把 yazi 的结果传给其他工具

yazi 26.9.1 提供两个参数（二进制内已确认）：

| 参数 | 行为 |
|---|---|
| `--cwd-file=<file>` | 退出时把当前目录写入文件 |
| `--chooser-file=<file>` | open 触发时把选中文件写入文件 |

对应封装在 `config/bashrc.snippet.sh`：

| 函数 | 用途 |
|---|---|
| `y [dir]` | 退出 yazi 后 shell 自动 `cd` 到刚才的目录，接着用 `eza` / `rg` |
| `yg [dir]` | 在 yazi 里 open 一个文件后自动用 glow 精读 |
| `gw <file>` | 带 `GLOW_WIDTH="$(tput cols)"` 的 glow |
| `ll` / `lt` / `lg` | eza 常用列表 / 树 / 按修改时间排序 |

> 不想让 `y` 改目录，就按 `Q` 退出（`quit --no-cwd-file`）。
> 跨 pane 控制正在运行的 yazi 可用 `ya emit` / `ya pub`（DDS），语法见 `ya emit --help`。

### 原始速查：§4 典型工作流

#### A. 读需求文档

1. `y /data/mmtenpay/QQMail/wxpaycustomer/customer_control_workspace` 进 yazi。
2. 用 `s`（文件名）/ `S`（内容）或 `/` 定位到 `requirements/` 下的 `index.md`。
3. `yg` 或右 pane `glow -w "$(tput cols)" <file>` 精读。
4. 找业务字段：`C-b [` → `C-s` 搜索 → `n`/`N` 跳转（本机 emacs 键位）。
5. 底部 pane `eza --tree --level=2 --git-ignore requirements/` 看同需求还有哪些附件。

#### B. 查代码 / 配置

1. yazi 定位目录，`c c` 复制路径。
2. 右 pane `glow README.md`；底部 pane `rg '接口名' <path>`。
3. 长输出用 `tmux capture-pane -p -S -10000 > /tmp/pane.txt` 留档再筛。
4. `C-b z` 临时放大右侧细读，再按一次还原。

#### C. 边写边校

1. 左侧编辑器，右侧 `glow -t` 或 `glow <file>`。
2. 改完在 glow TUI 里按 `r` 重载（`e` 可打开编辑器并跳到当前行）。
3. 需要分页搜索时用 `PAGER='less -R' glow -p <file>`。

### 原始速查：§5 搜索的三种落点

| 搜什么 | 用什么 |
|---|---|
| **文件名（模糊）** | yazi `z`：fzf 弹窗全目录模糊匹配（fd 候选源，含隐藏文件、排除 .git）；`Tab` 多选、回车跳转 |
| 屏幕上的**渲染结果** | tmux copy-mode：`C-b [` → `C-s`/`C-r` → `n`/`N`；或 `tmux capture-pane -p -S -10000 \| rg` |
| **单篇文档**（带分页跳转） | `PAGER='less -R' glow -p <file>` → `/`、`n`/`N`、`&` |
| **批量 / 脚本化** | `rg 'pattern' <原始 .md>`（最准）；或 `glow -s notty x.md \| rg`、`glow x.md \| sed 's/\x1b\[[0-9;]*m//g' \| rg` |

注意：glow 默认带 ANSI 的输出里，跨样式边界的词会被转义序列打断，直接 `grep` 可能漏匹配；`-s notty` 或剥离 ANSI 后可靠。

### 原始速查：§6 已落地：yazi 预览器接入 glow（markdown）与 eza（目录）

glow 插件在 `~/.config/yazi/plugins/glow.yazi/main.lua`、eza 插件在
`~/.config/yazi/plugins/eza.yazi/main.lua`（模板副本在 `config/yazi/plugins/` 下），
并在 `~/.config/yazi/yazi.toml` 注册：

```toml
[plugin]
prepend_previewers = [
  { mime = "folder/*", run = "eza" },
  { url = "*.md", run = "glow" },
  { url = "*.markdown", run = "glow" },
  { mime = "text/markdown", run = "glow" },
]
```

> ⚠️ 目录的 mime 是 `folder/*`：yazi 26.9.1 二进制内嵌默认规则里目录匹配
> `{ mime = "folder/*", run = "folder" }`，写 `inode/directory` 不匹配、会静默走内置 folder 预览（实测踩坑）。

`prepend_` 保证优先于内置默认的 `{ mime = "text/*", run = "code" }`；`url` + `mime` 双规则兜底，
避免不同系统 mime 库对 `.md` 判定不一致。官方插件目录约定是
`~/.config/yazi/plugins/<kebab-case>.yazi/main.lua`，`run` 指向**插件名而非 shell 命令**。

插件按 yazi 26.9.1 内置 `json.lua` 的 previewer API 编写（`M:peek` / `M:seek` / `Command` /
`ui.lines` / `ya.preview_widget`）。三个实现要点均由实测确认：

1. glow v3 在 **stdout 非 TTY 且传文件参数**时输出为空（2 字节），只有 `glow -` 从 stdin 读才渲染。
   插件因此用 `sh -c "glow ... - < 'file'"`，并对路径做单引号转义（含 `'` 的文件名已验证）。
2. `-w 0` 会渲染成空串；宽度钳制为 `max(20, job.area.w - 2)`。
3. 管道下 glow 自动切 `notty` style（会保留 `#` / `**` 标记），插件用 `-s dark` 强制配色、
   `ansi = true` 解析；每行背景由 `normalize_bg` 统一成 yazi 主题底色。浅色终端改成 `-s light`。
4. glow 会输出 **OSC 8 超链接序列且以 BEL（\a）结尾**，yazi 的 ANSI 解析不认识，
   长链接折行处残留 BEL 显示为 `^G`。插件用 `sed -E 's/\e]8;[^\a]*\a//g; s/\a//g'`
   剥除整个序列（链接文字保留；预览里本就不可点击）。glow 无禁用超链接的开关。

glow 不存在或 spawn 失败时回退到内置 `code` 预览器，不会白屏；滚动复用 `require("code"):seek(job)`。

#### eza 目录预览（2026-11-17 新增）

插件框架复用 glow.yazi，区别在命令与回退目标：

```lua
eza -a --tree --level=2 --git --color=always --group-directories-first -- <path>
```

实现要点（均实测确认）：

1. eza 在 **stdout 非 TTY** 时自动关闭颜色，必须 `--color=always` 强制（插件走 `Command:spawn()` 管道）。
2. `job.file.path` 是 Url **userdata**，传给 `Command:arg()` 前必须 `tostring()`，
   否则报 `Lua error during peek: error converting Lua userdata to string`（实测踩坑，glow.yazi 在 `quote()` 内已隐式转换）。
3. 树深度由 `--level` 写死（默认 2），更深的条目**不显示、滚动也不穿透**；想看深层用 `enter` 进目录或右栏 eza 树配合左栏导航。深度可改插件顶部 `TREE_LEVEL`。
4. `--git` 每次预览都跑 `git status`，超大 repo 可能卡预览；慢就删掉 `EZA_ARGS` 里的 `--git`。
5. 图标默认**关闭**（需 Nerd Font，否则豆腐块）；终端字体支持就在 `EZA_ARGS` 追加 `--icons=always`。
6. eza 树输出首行是**目录本身**（含完整路径），与内置 folder 预览外观不同属正常现象。

eza 不存在或 spawn 失败时回退到内置 `folder` 预览器。**关闭 / 降级**：删掉 `prepend_previewers`
里 `{ mime = "folder/*", run = "eza" },` 一行即回到内置 folder 预览。

**验证**：`eza --version` v0.23.5 `[+git]`；预览命令本机实跑输出树形 + 颜色 + git 状态正常；
`luajit loadfile` 语法通过；`yazi.toml` 经 `tomllib` 解析通过。
同样**未实跑 yazi TUI**，预览效果请在 tmux 里打开 yazi 选中一个目录确认。

**验证**：`luajit loadfile` 语法通过；`glow -s dark -w 60 - < file` 实测 stderr 为空、输出为渲染文本
（标题 / 列表 / 粗体）；`yazi.toml` 经 `tomllib` 解析通过。
**本次未实跑 yazi TUI**（沿用你取消的那次冒烟），预览效果请在 tmux 里打开 yazi 选中一个 `.md` 确认。

**关闭 / 降级**：删掉 `prepend_previewers` 里 glow 的三段即回到内置 code 预览；分屏 + glow 精读（§2）仍可独立使用。

#### 其它配置段（未改动，避免误用）

- `[open] rules`：`{ mime = "text/*", use = [ "edit", "reveal" ] }` —— 是**全量替换**，改写前须复制官方默认规则集
- `[opener] edit`：`{ run = "${EDITOR:-vi} %s", block = true, for = "unix" }`
- `[plugin] previewers`（无前缀）同样是全量替换；增量一律用 `prepend_previewers` / `append_previewers`

### 原始速查：§7 坑清单

| 坑 | 表现 | 对策 |
|---|---|---|
| `~/.cargo/bin` 抢占 PATH | 交互 shell 里 `ya` 是 26.5.6，与 `yazi` 26.9.1 错配 | `config/bashrc.snippet.sh` 把 `~/.local/bin` 前置，**且必须放在 `. "$HOME/.cargo/env"` 之后** |
| glibc 2.28 | yazi gnu 包报 `GLIBC_2.39 not found` | 只用 `*-linux-musl.zip` |
| `PAGER=cat` | `glow -p` 直接刷屏、没有 `/` 搜索 | 显式 `PAGER='less -R'` |
| glow `-w 0` | 渲染结果为空（2 字节） | 别用；要自适应写配置 `width: 0`（两者语义不同） |
| glow 120 上限 | 宽 pane 右侧黑区 | 分屏 ≤120 或 `GLOW_WIDTH` / `-w N` |
| `mode-keys emacs` | copy-mode 里 `/` 无效 | `C-s` / `C-r`，或改 `mode-keys vi` |
| tmux 2.7 无 `window-size` | 多 client 时拉宽窗口不生效 | detach 掉多余 client |
| `mouse on` | 鼠标选中文字被 tmux 吃掉 | 按住 `Shift` 再选 |
| 非交互 shell 无 `~/.cargo/bin` | IDE/脚本里 `eza` 找不到 | 已软链到 `~/.local/bin`；脚本里用绝对路径或显式 PATH |

### 原始速查：§8 Git 工作流：角标 / 变更列表 / lazygit（2026-11-18 新增）

三层组合，覆盖 VSCode Git 插件的主要场景。yazi 26.9.1 **无内置 git 集成**
（二进制 strings 实测无 git status 相关内容，theme 文档也无 `[git]` 段），
全部由官方插件 + lazygit 补齐：

| 层 | 工具 | 键 | 对标 VSCode |
|---|---|---|---|
| 浏览时一眼看改动 | git.yazi 插件（列表角标） | 自动 | 资源管理器里的文件变色/角标 |
| 集中看变更文件清单 | vcs-files.yazi 插件 | `gv` | 源代码管理面板的文件列表 |
| 暂存 / 提交 / diff / 历史 | lazygit | `gi` | 源代码管理面板的全部操作 |

**列表角标**（git.yazi）：三件套缺一不可——`~/.config/yazi/init.lua` 的
`require("git"):setup`、`yazi.toml` 的两条 `prepend_fetchers`、`theme.toml [git]` 段
（不配也有插件默认色）。角标显示在文件名右侧，ASCII 字母 `M`改 `A`增 `D`删
`?`未跟踪 `!`冲突（默认的 Nerd Font 字形在部分终端是豆腐块，已在 `theme.toml
[git]` 的 `*_sign` 改为 ASCII，零字体依赖），目录显示内部最严重状态的冒泡结果。每次列表数据变化后台跑
`git status --porcelain`，非 git 目录自动跳过。

**变更文件列表**（vcs-files.yazi）：`gv` 进入 `vcs://` 虚拟视图，列出
`git diff --name-only HEAD` + 未跟踪文件，可以像普通目录一样浏览、用右栏预览
（`o` 看 diff 内容属于普通 open，不与 lazygit 冲突）。`h`/`l` 或 Esc 离开。

**lazygit**（`gi`，`shell --block lazygit`）：yazi 退到二级屏幕，lazygit 在 yazi
当前目录启动，`q` 退出回 yazi。常用：`Space` 暂存/取消暂存、`c` 提交、
`M` 合并到上一提交、`enter` 进 diff（`Tab` 切 hunk/行粒度）、`p`/`P` pull/push、
`z` 撤销、`?` 全键位。完整速查见 cheat-sheet.md。

**tmux 组合**（agent 布局下最顺手）：左 pane 跑 agent，右 pane yazi——
角标扫一眼 → `gi` 提交本轮 agent 改动 → `q` 回 yazi 继续浏览，
全程不离开键盘、不启 VSCode。

### 原始速查：§9 编辑器 helix 与模糊搜索（2026-11-18 新增）

**helix 替代 nano**：yazi 里 `o`/`e` 打开文本文件即进入 helix（`yazi.toml [opener] hx`
+ `[open] prepend_rules`，`.md` 仍是 glow 优先）。`$EDITOR` 已设为 hx，
`git commit` 等场景同步生效。配置模板 `config/helix/config.toml`
（gruvbox 主题、相对行号、状态栏定制），速查见 cheat-sheet.md。

选一段文字复制粘贴（最常用场景）：

1. `v` 进入选择模式（或直接鼠标拖选），移动光标扩大选区；
2. `y` 复制选择（进 helix 寄存器）；
3. 移动到目标位置 `p` 粘贴；`Esc` 回 normal 模式，`:wq` 保存退出回 yazi。

无 GUI 服务器上没有系统剪贴板，跨程序复制用 tmux buffer（`C-b ]`）或终端自带选择复制。

模糊搜索（`z` 键）细节：无选中文件时 fzf 以 `FZF_DEFAULT_COMMAND`（fd，
含隐藏文件、排除 .git）列候选；先选中若干文件再按 `z` 则在选中集合内过滤，
回车 `toggle_all` 批量操作。候选源与外观（40% 高度弹窗）在
`config/bashrc.snippet.sh` 的 `FZF_DEFAULT_*` 调整。

### 原始速查：§10 自检清单

```bash
# 版本与解析路径
bash -ic 'for b in yazi ya glow eza; do printf "%-6s %s\n" "$b" "$(command -v "$b")"; done; ya --version'
# 期望：ya -> ~/.local/bin/ya，26.9.1

# glow 配置
cat ~/.config/glow/glow.yml | grep width      # 期望 width: 0

# tmux 键位
tmux show-window-options -g mode-keys         # emacs（或用 vi）
tmux show-options -g history-limit            # 50000

# yazi 版本
yazi --version | head -2                      # 26.9.1
```

---

## 原始速查（andy-tui-helper 档案，逐字收录外层 cheat-sheet.md 的跨工具表）

> 适用：本机 tmux 2.7（`mode-keys emacs`、前缀 `C-b`）+ yazi 26.9.1 + glow v3 + eza 0.23.5 + lazygit 0.66.3 + fzf 0.75.0 + helix 25.07.1。
> 各工具的单页键位分别收录在 `docs/cheatsheet/` 对应文件（lazygit 见新增的 `lazygit.md`）；本节只收跨工具表。

### 原始速查：组合动作（最常用）

| 想做什么 | 命令 / 动作 |
|---|---|
| 浏览后让 shell 跟着 cd | `y <dir>`（wrapper），退出 yazi 自动 cd |
| 在 yazi 里选 md → glow 精读 | `yg <dir>`（wrapper），open 后自动 glow |
| 导航 / 精读 / 命令行三 pane | 手工：`C-b %` → 左 `yazi` → 右 `glow <f>`；矮 pane 跑 `eza` |
| agent 布局：左 shell + 右 yazi 两栏 | `scripts/agent-layout.sh [dir] [右%]`（右栏实时预览；.md 按 `o` → glow 精读） |
| 像 VSCode 一样看改了哪些文件 | yazi 列表角标一眼扫；`gv` 列出全部变更文件；`gi` 进 lazygit 操作 |
| 全目录模糊找文件 | yazi `z`（fzf 弹窗，fd 候选源）；命令行也可直接敲 `fzf` |
| 改一段文字 / 临时编辑 | yazi 里 `o` 或 `e` → helix；`v` 选中 `y` 复制 `p` 粘贴 |
| 从渲染结果里找词 | `C-b [` → `C-s` → `n`/`N` |
| 把 pane 内容存下来搜 | `tmux capture-pane -p -S -10000 > /tmp/pane.txt` |
| 版本错配自检 | `bash -ic 'command -v ya; ya --version'` 应为 `~/.local/bin/ya` / `26.9.1` |

### 原始速查：排障速查

| 现象 | 原因 / 解法 |
|---|---|
| `ya` 是 26.5.6 | `~/.cargo/bin` 抢在 PATH 前面；启用 `config/bashrc.snippet.sh` |
| `eza: command not found` | 非交互 shell 没有 `~/.cargo/bin`；已软链到 `~/.local/bin` |
| `glow -p` 直接刷屏 | `PAGER=cat`；显式设 `PAGER='less -R'` |
| glow 右侧黑区 | 单 pane >120 列；分屏或 `GLOW_WIDTH="$(tput cols)"` |
| copy-mode 里 `/` 没反应 | 本机 `mode-keys emacs`，用 `C-s` |
| yazi 报 `GLIBC_2.39 not found` | 装了 gnu 包；换 musl 静态包 |
| helix 报 `GLIBC_2.29 not found` | 装了官方包；本机需源码编译（见 install.md §8.4） |
| `ya pkg add` 报 kebab-case | 语法是 `repo:name`（冒号）不是 `repo#name` |
| yazi `S` 键报错 | rg 未装；按文件名模糊搜索用 `z` |
