# anywhere

跨平台现代 TUI 工具的**私人配置集合**。仓库只保存配置源文件，由引导脚本链接/复制到各平台的实际配置目录。

核心约定：`config/` 不按平台分层，只按工具命名；同一工具的配置尽量共用一份，无法共用时把变体放在同一工具目录内（如 `eza/aliases.sh` 与 `eza/aliases.ps1`）。

## 快速开始

**Windows 11**（前提：已安装 PowerShell 7）

```powershell
.\scripts\win11\prepare.ps1     # 前置准备：winget 镜像源 + Windows Terminal
# 重开 PowerShell 7 终端
.\scripts\win11\install.ps1     # 安装工具链
.\scripts\win11\bootstrap.ps1   # 链接配置到 XDG/APPDATA，校验/修复 PATH，注入 profile 引用
# 再新开终端
.\scripts\win11\verify.ps1      # 验证工具链
```

bootstrap 会自动在 `$PROFILE.CurrentUserAllHosts` 注入 shell profile 引用；如需跳过可用 `-SkipProfile`，见 `docs/win11-toolchain.md`。

**Fedora / RHEL 系（含 TencentOS）**

```bash
bash scripts/linux-fedora/prepare.sh     # 前置准备：检查依赖
bash scripts/linux-fedora/install.sh     # 安装工具链
bash scripts/linux-fedora/bootstrap.sh   # 链接配置到 XDG
# 在 ~/.bashrc / ~/.zshrc 加载 env.sh 与 aliases.sh 后新开终端
bash scripts/linux-fedora/verify.sh      # 验证工具链
```

详见各平台指南。

## 文档

| 文档 | 用途 |
| --- | --- |
| `docs/README.md` | docs 目录说明 |
| `docs/win11-toolchain.md` | Windows 11 指南 |
| `docs/linux-fedora-toolchain.md` | Fedora / RHEL 系指南 |
| `docs/toolchain.yaml` | 跨平台工具/功能对照 |
| `docs/cheatsheet/` | 按工具拆分的命令速查 |

## 原始档案：外层 README.md（2026-11-17）

> 以下内容为外层 `README.md` 的原始档案/历史记录，命令、路径、版本号按原文保留。旧路径 `~/andy-tui-helper`、`~/.bashrc` 落地记录与当时的版本号均不代表当前 `anywhere/` 跨平台布局的推荐操作；当前入口以本文件「快速开始」和各平台指南为准。

### 定位与基线

本机现代化终端工具（tmux / yazi / glow / eza）的**指南 + cheat-sheet + 配置模板 + 预览插件**。

> 定位：配置模板与文档仓库。2026-11-17 **已完成落地启用**（见下节）；
> 实际生效文件位于 `~/.bashrc` 与 `~/.config/yazi/`，本目录保留同内容模板副本便于迁移。
> `~/.tmux.conf` / `~/.config/glow/glow.yml` 原本就与模板等价，未改动；
> 现有 tmux `main` 会话未重启、未受影响。

- 机器基线：TencentOS Server 3.3（el8）、glibc 2.28、x86_64
- 整理日期：2026-11-17
- 所有版本与路径均在本机实测，见 `install.md`

### 工具清单（原始档案）

| 工具 | 版本 | 安装方式 | 实际路径 | 配置位置 |
|---|---|---|---|---|
| `tmux` | 2.7 | 系统自带 | `/usr/bin/tmux` | `~/.tmux.conf` |
| `yazi` | 26.9.1 | GitHub Release `*-linux-musl.zip` | `~/.local/bin/yazi` | `~/.config/yazi/yazi.toml` |
| `ya` | 26.9.1 | 同上（随包） | `~/.local/bin/ya` | 随 yazi |
| `glow` | v3.0.0 | `go install charm.land/glow/v3@latest` | `~/.local/bin/glow` → `$GOPATH/bin/glow` | `~/.config/glow/glow.yml` |
| `eza` | 0.23.5 | `cargo install` | `~/.local/bin/eza` → `~/.cargo/bin/eza` | 环境变量 / alias |
| `fd` | 10.2.0 | GitHub Release `*-linux-musl.tar.gz` | `~/.local/bin/fd` | 无（yazi `s` 键 / `gf` 平铺视图依赖） |

### 落地状态（2026-11-17）

| 项 | 实际位置 | 状态 |
|---|---|---|
| bashrc 片段 | `~/.bashrc` 最末尾一行 source | 已启用；备份 `~/.bashrc.bak.andy-tui-helper` |
| yazi 配置 | `~/.config/yazi/yazi.toml` | 已写入，含 previewers（glow + eza）与 `[opener]`/`[open]` glow 精读（2026-11-18 并入原 yazi-work 配置） |
| glow 预览插件 | `~/.config/yazi/plugins/glow.yazi/main.lua` | 已写入 |
| eza 预览插件 | `~/.config/yazi/plugins/eza.yazi/main.lua` | 已写入 |
| tmux / glow 配置 | `~/.tmux.conf` / `~/.config/glow/glow.yml` | 原本与模板等价，未改动 |
| tmux 会话 | `main` | 未重启、未受影响；**新开的 shell** 自动生效 |

自检（当前实测结果）：
```bash
bash -ic 'echo "$PATH" | cut -d: -f1; command -v ya; ya --version'
# → /data/mm64/cheffwang/.local/bin
#   /data/mm64/cheffwang/.local/bin/ya
#   Ya 26.9.1
```

> 已有的 pane 里 PATH 不会自动刷新，需 `source ~/.bashrc` 或新开 pane。

历史速查补充：跨 pane 控制正在运行的 yazi 可用 `ya emit` / `ya pub`（DDS），语法见 `ya emit --help`。（外层 `README.md` / `install.md` 的自检段落本身未列出该命令，此处按原始速查记录保留。）

### 重装 / 恢复（迁移到新机器时，原始档案）

> 以下四条命令为原文历史记录，含旧路径 `~/andy-tui-helper` 与 `~/.bashrc` 落地方式；当前跨平台仓库中的等价入口见本文件「快速开始」及各平台指南。

```bash
cd ~/andy-tui-helper

# 1. bashrc：必须追加在 . "$HOME/.cargo/env" 之后
printf '\n. "$HOME/andy-tui-helper/config/bashrc.snippet.sh"\n' >> ~/.bashrc

# 2. yazi 配置与插件
mkdir -p ~/.config/yazi/plugins/glow.yazi ~/.config/yazi/plugins/eza.yazi
cp -i config/yazi/yazi.toml ~/.config/yazi/yazi.toml
cp -i config/yazi/plugins/glow.yazi/main.lua ~/.config/yazi/plugins/glow.yazi/main.lua
cp -i config/yazi/plugins/eza.yazi/main.lua ~/.config/yazi/plugins/eza.yazi/main.lua

# 3. 可选：这两项原本就等价，按需覆盖
cp -i ~/.tmux.conf ~/.tmux.conf.bak && cp config/tmux.conf ~/.tmux.conf && tmux source-file ~/.tmux.conf
cp -i ~/.config/glow/glow.yml ~/.config/glow/glow.yml.bak && cp config/glow.yml ~/.config/glow/glow.yml
```

### yazi glow / eza 预览插件（原始档案）

- 生效文件：`~/.config/yazi/plugins/glow.yazi/main.lua`（markdown）、`~/.config/yazi/plugins/eza.yazi/main.lua`（目录）；模板副本在 `config/yazi/plugins/` 下
- 注册：在 `~/.config/yazi/yazi.toml` 的 `[plugin] prepend_previewers` 里
  - markdown：`url = "*.md"` / `*.markdown` / `mime = "text/markdown"` 三条规则指向 `run = "glow"`
  - 目录：`mime = "folder/*"` 指向 `run = "eza"`（树状 + git 状态，覆盖内置 `folder`；注意 yazi 26.9.1 目录 mime 是 `folder/*` 而非 `inode/directory`）
- 关键实现与验证细节见 `guide.md` §6；**本次未实跑 yazi TUI**，预览效果请在 tmux 里分别选中一个 `.md` 和一个目录确认
- 关闭：markdown 删掉 glow 三段、目录删掉 eza 一段，即回到内置 `code` / `folder` 预览器
- 浅色终端：把 glow 插件里的 `-s dark` 改为 `-s light`（eza 用终端配色，无需改）

### 本机环境事实（读其他文档前先看，原始档案）

| # | 事实 | 影响 |
|---|---|---|
| 1 | `~/.cargo/env` 会 prepend `~/.cargo/bin` | 曾让 `ya` 命中 26.5.6；**已由 `bashrc.snippet.sh` 把 `~/.local/bin` 前置修正**。注意片段里的 `case` 必须判断「是否第一项」，只判断「存在」会失效，见 `install.md` §7 |
| 2 | glibc 2.28 | yazi 官方 `*-linux-gnu.zip` 要求到 `GLIBC_2.39`，装了也跑不起来；**必须用 musl 静态包** |
| 3 | `PAGER=cat`（环境注入） | `glow -p` 只是 cat 一遍，不分页不搜索；要显式 `PAGER='less -R' glow -p` |
| 4 | tmux `mode-keys emacs` | copy-mode 搜索是 `C-s` / `C-r`，**不是** `/` |
| 5 | glow v3 的 word-wrap 上限 120 列 | `width: 0` 自适应最多 120；单 pane 178 列时右侧留黑区。分屏后各 pane 为 70~107 列，问题自然消失 |
| 6 | tmux 2.7 | 无 `window-size` 选项；多 client 时 window 尺寸被钉到最小 client |
| 7 | `~/.config/glow/glow.yml` 模板自带 `width: 80` | 会自动关闭终端宽度自适应，已改为 `width: 0` |
| 8 | yazi 26.9.1 预览器 `run` 指向 **Lua 插件名**，不是 shell 命令 | 自定义预览需 `plugins/<name>.yazi/main.lua`；增量注册用 `prepend_previewers` |
| 9 | glow v3 在 **stdout 非 TTY + 文件参数** 时输出为空（2 字节） | 插件必须用 `glow - < 'file'` 从 stdin 读；`-w 0` 同样渲染为空 |
| 10 | eza 在 **stdout 非 TTY** 时自动关闭颜色 | 插件必须 `--color=always`；图标另需 Nerd Font，默认关闭 |
| 11 | yazi 26.9.1 对**目录**的 mime 判定是 `folder/*` | 目录类 previewer 规则写 `inode/directory` 不生效；用 `mime = "folder/*"`（实测提取自二进制内嵌默认规则） |
| 12 | 插件里 `job.file.path` 是 **Url userdata** 不是字符串 | 传给 `Command:arg()` 前必须 `tostring()`，否则报 "error converting Lua userdata to string"（eza.yazi 实测踩坑） |
| 13 | `.md` 的 mime 实测是 **`text/plain`** 不是 `text/markdown` | open / previewer 规则都必须加 `url = "*.md"` 兜底，否则 `o` 落到内置 edit（nano）；内置 reveal（xdg-open）在无 GUI 服务器会以 "N left" 挂任务队列，用 `{ mime = "text/*", use = ["edit"] }` 移除 |
| 14 | glow 的 OSC 8 超链接以 **BEL（\a）** 结尾，yazi ANSI 解析不认识 | 预览里长链接折行处出现 `^G`；glow 无关闭开关，插件用 `sed -E 's/\e]8;[^\a]*\a//g'` 剥除（链接文字保留，预览里本就不可点击） |
| 15 | 本机 **less 530** 不支持 OSC 8（需 ≥590） | `glow -p` 精读时序列被 less 拆坏显示；opener 改显式管道 `glow - < f \| sed 剥 OSC 8 \| less -R`，`-p` 无法插过滤（pager 由 glow 内部拉起） |

### 维护约定（原始档案）

- 新增内容优先写 cheat-sheet（高频）或 guide（低频、需解释）；配置只放模板，不写死绝对路径以外的机器特定值。
- `~/.config/yazi/` 是实际生效目录，本目录 `config/yazi/` 是模板副本，**改动后请同步两边**（用 `diff` 核对）。
- 升级任一工具后，同步更新本表、`install.md` 的版本档案、以及 cheat-sheet 中受影响的命令。
- 不在此目录存放 token、密钥或个人数据。
