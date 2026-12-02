# Linux（Fedora / RHEL 系）工具链

## 1. 前置说明

平台工具链文档：`docs/linux-fedora-toolchain.md`。跨平台工具/功能对照见 [toolchain.yaml](toolchain.yaml)，命令速查见 `cheatsheet/`。

**实测环境**（2026-11，版本与路径均在本机验证）：

| 项 | 值 |
| --- | --- |
| 系统 | TencentOS Server 3.3（`ID_LIKE="rhel fedora centos"`，RHEL 系），无 GUI，ssh 使用 |
| Shell | bash / zsh |
| 关键约束 | glibc 2.28（x86_64）、无 root、dnf 不可用 |
| 策略 | 全部用户级安装到 `~/.local/bin`；Rust 系用 musl 静态包，helix 源码编译 |

> 标准 Fedora 上 `dnf install tmux eza` 等可直接用；本文以实测的「无 root / 老 glibc」路径为准，glibc ≥ 2.34 的机器可优先用官方 gnu 包。

两份工具链文档（`win11-toolchain.md` 与 `linux-fedora-toolchain.md`）使用相同章节结构：

```text
1. 前置说明
2. 工具与功能
3. 安装、配置与验证
```

**包管理器**：dnf 不可用，所有工具都安装到用户目录 `~/.local/bin`。glibc 2.28 下的策略：

| 工具类型 | 策略 | 原因 |
| --- | --- | --- |
| Rust 系（yazi、fd） | GitHub Release **musl 静态包** | 官方 gnu 包要求 `GLIBC_2.29+`（yazi 实测要 2.39），musl 包 static-pie 无 glibc 依赖 |
| Go 系（glow、lazygit、fzf） | GitHub Release 单二进制 / `go install` | Go 静态编译，无 glibc 依赖 |
| eza | `cargo install`（rustup stable） | crates.io 版本够新，编译可用 |
| helix | **源码编译**（官方包同样 glibc 不兼容） | 见 §3.2 |
| tmux | 系统自带 | tmux 2.7 够用 |

**终端与 Shell**：

| 项 | 当前状态 |
| --- | --- |
| 终端 | ssh 客户端 + 终端模拟器；Nerd Font 由客户端配置，eza / yazi 图标依赖它 |
| Shell | bash / zsh |
| PATH | `config/shell/env.sh` 把 `~/.local/bin` **前置为第一项**（仅“存在”不够）；必须放在 `. "$HOME/.cargo/env"` 之后 |
| 历史命令 | **当前不配置** |
| 智能提示 | **当前不配置** |
| Wrapper / 环境变量 | `y` / `yg` / `gw`；`FZF_DEFAULT_COMMAND`、`FZF_DEFAULT_OPTS`、`HELIX_RUNTIME`、`EDITOR=hx`、`VISUAL=hx` |

`env.sh` 与 eza 别名的加载命令见 §3.2。

## 2. 工具与功能

本平台工具清单如下；每个工具承载的功能及跨平台对照见 [toolchain.yaml](toolchain.yaml)。

| 工具 | 承载功能 | 版本 | 二进制位置 | 配置源 |
| --- | --- | --- | --- | --- |
| tmux | 终端复用、会话保持 | 2.7 | `/usr/bin/tmux` | `../config/tmux/tmux.conf` |
| yazi / ya | 文件管理、预览 | 26.9.1 | `~/.local/bin/` | `../config/yazi/` |
| fd | 文件查找（yazi `s` / `gf`、fzf 候选源） | 10.2.0 | `~/.local/bin/fd` | — |
| fzf | 模糊搜索（yazi `z`） | 0.75.0 | `~/.local/bin/fzf` | `../config/shell/env.sh` |
| lazygit | Git 面板（yazi `gi`） | 0.66.3 | `~/.local/bin/lazygit` | — |
| glow | Markdown 阅读 / 预览 | 3.0.0 | `~/.local/bin/glow` → `$GOPATH/bin/glow` | `../config/glow/glow.yml` |
| eza | 目录列表 | 0.23.5 | `~/.local/bin/eza` → `~/.cargo/bin/eza` | `../config/eza/aliases.sh` |
| helix | 模态编辑器（`EDITOR`） | 25.07.1 | `~/.local/bin/hx` → `~/.cargo/bin/hx` | `../config/helix/config.toml` |

本地注意事项：

- yazi 的 `g f` / `g i` / `g v` 在 `keymap.toml` 中声明 `for = "unix"`，依赖 fd / lazygit；`z` 依赖 fzf 二进制。
- glow 非 TTY + 文件参数输出为空，预览插件需走 stdin；eza 非 TTY 自动关颜色，预览插件需 `--color=always`。
- helix 的 `HELIX_RUNTIME` 与 `EDITOR` / `VISUAL` 由 `config/shell/env.sh` 提供。

## 3. 安装、配置与验证

四步分别由 `scripts/linux-fedora/` 下的脚本完成，按顺序执行：

```bash
bash scripts/linux-fedora/prepare.sh     # 前置准备
bash scripts/linux-fedora/install.sh     # 安装工具链
bash scripts/linux-fedora/bootstrap.sh   # 链接配置
bash scripts/linux-fedora/verify.sh      # 验证（新开终端后）
```

> 除 helix 外，命令都收进脚本；下文只保留手动步骤、脚本背后的关键点和排错信息。

### 3.1 前置准备

`prepare.sh` 检查必需依赖（`curl` / `unzip` / `tar` / `cargo`、Go ≥ 1.26.5）并创建用户级安装目录 `~/.local/bin`，无需 root。缺失项逐条列出并以非零码退出，补齐后重跑即可。tmux 由系统提供（标准 Fedora 用 `dnf install tmux`），git 仅供 helix 手动编译，两者缺失都不影响脚本安装其他工具。

### 3.2 工具链

**安装**

`install.sh` 安装 §2 中除 helix 外的全部命令行工具，幂等：已安装的会跳过；升级时改脚本顶部版本号并先删旧二进制。

手动安装仅 helix 例外（官方包要求 `GLIBC_2.29+`，glibc 2.28 只能源码编译；耗时约十几分钟，`install.sh` 不自动执行）：

```bash
# 1) 源码 + grammar 子模块
git clone --recurse-submodules --depth 1 --branch 25.07.1 \
  https://github.com/helix-editor/helix /tmp/helix-src

# 2) grammar 补丁（两个子模块源不可达，见下）
cd /tmp/helix-src
# gotmpl: 原仓库 dannylongeuay/tree-sitter-go-template 已从 GitHub 删除（404），
#         按官方主分支换成 ngalaiko/tree-sitter-go-template（rev aa71f63 开头）
# prolog: grammar 源在 codeberg.org（本网络不可达），从 languages.toml 删掉其
#         [[grammar]] 条目（[[language]] 保留，代价仅 prolog 文件无语法高亮）
# —— 补丁是 TOML 手工编辑，无可靠 sed 脚本，见下方「编译踩坑」

# 3) 用 rustup stable 编译（repo 的 rust-toolchain.toml 锁 1.82，会因依赖
#    edition2024 失败；RUSTUP_TOOLCHAIN 强制覆盖，--locked 用仓库 Cargo.lock）
RUSTUP_TOOLCHAIN=stable cargo install --path helix-term --locked

# 4) 软链（同 eza 约定；~/.cargo/bin 非交互 shell 不可见）
ln -sf ~/.cargo/bin/hx ~/.local/bin/hx

# 5) runtime（查询/主题/语法高亮，与二进制同版本，平台无关）从官方包提取
curl -fsSL -o /tmp/helix.tar.xz \
  https://github.com/helix-editor/helix/releases/download/25.07.1/helix-25.07.1-x86_64-linux.tar.xz
mkdir -p ~/.local/lib/helix
tar -xJf /tmp/helix.tar.xz -C /tmp
cp -r /tmp/helix-25.07.1-x86_64-linux/runtime ~/.local/lib/helix/
```

编译踩坑（实测）：

1. 非 `bash -ic` 环境无 `~/.cargo/bin`，后台脚本要显式 export PATH
2. `rust-toolchain.toml` 锁 1.82.0 → cargo 1.82 无 edition2024；不带 `--locked` 重新解析依赖必失败
3. grammar 拉取 245 个中 2 个失败（gottmp 404 / prolog 不可达）；补丁后重跑 `cargo install`，已编译 crate 直接复用

脚本背后的关键点（排错时参考）：

- 不要用 `cargo install yazi-fm`：crates.io 只到 26.5.6，asset 宏写死 monorepo 兄弟目录布局，从 registry 安装必失败（26 个 `include_bytes!` 报错）；国内镜像还会绕过 build.rs 防护。脚本用 GitHub Release 的 musl 静态包。
- glow v3 的模块路径是 `charm.land/glow/v3`，不是 `github.com/charmbracelet/glow`（后者 `go install` 会装到 v1.5.1）。
- fzf asset 文件名不带 v 前缀（tag `v0.75.0`、文件 `fzf-0.75.0-…`）。
- `go install` 的 `$GOPATH/bin` 与 cargo 的 `~/.cargo/bin` 不在 PATH 时，脚本会软链到 `~/.local/bin`；fzf 候选源与外观由 `config/shell/env.sh` 的 `FZF_DEFAULT_COMMAND` / `FZF_DEFAULT_OPTS` 提供，无需 fzf shell 集成脚本。

**配置链接**

`bootstrap.sh` 把 `../config/glow/`、`../config/yazi/`、`../config/helix/` 链接到 `~/.config/`；tmux ≥ 3.1 链接 `../config/tmux/` → `~/.config/tmux/`，tmux < 3.1（含 2.7）改链单文件 `~/.tmux.conf`。已有配置先备份为 `.bak`，已指向同一源目录的链接会跳过。

shell 集成（只需一次）：在 `~/.bashrc`（或 `~/.zshrc`）**末尾**追加：

```bash
. "$HOME/anywhere/config/shell/env.sh"
. "$HOME/anywhere/config/eza/aliases.sh"
```

> ⚠️ 必须放在 `. "$HOME/.cargo/env"` **之后**（若使用 rustup）：cargo env 会把 `~/.cargo/bin` prepend 到 PATH 第 1 位，本文件把 `~/.local/bin` 重新前置，否则 cargo 装的旧版 `ya` 等会遮蔽新版。

yazi 插件（已随仓库入库）：`git.yazi` / `vcs-files.yazi` 在 `../config/yazi/plugins/`，`bootstrap.sh` 整目录链接后即生效，无需联网。若改用 `ya pkg add yazi-rs/plugins:git` / `yazi-rs/plugins:vcs-files`：语法是 `repo:name`（冒号），fzf 插件已内置化（add 失败属正常），且 `~/.config/yazi` 是指向本仓库的软链时会直接写进仓库。

git 角标三件套缺一不可：`yazi.toml` 的 `prepend_fetchers` + `init.lua` 的 `require("git"):setup` + `theme.toml` `[git]` 段配色。

**验证**

新开终端后运行 `verify.sh`：非交互式检查命令与版本、PATH 首项与解析路径、配置链接、shell 集成、yazi 插件；逐项 PASS / FAIL，有失败项时退出码为 1。

脚本不覆盖的交互项：

- yazi：`gf` 平铺视图 / `gi` lazygit / `gv` 变更文件 / `z` 模糊搜索；`.md` 文件预览应为 glow 渲染。
- glow 非 TTY + 文件参数必须走 stdin、eza 非 TTY 需 `--color=always`（预览插件已处理，见排错表）。

**排错**

| # | 坑 | 要点 |
| --- | --- | --- |
| 1 | yazi gnu 包 `GLIBC_2.39 not found` | glibc 2.28 必须用 musl 静态包（fd 同理） |
| 2 | `cargo install yazi-fm` 必失败 | asset 宏写死 monorepo 路径；镜像绕过 build.rs 防护 |
| 3 | glow v3 模块路径 | `charm.land/glow/v3`，不是 `github.com/charmbracelet/glow/v3` |
| 4 | glow `-w 0` 输出为空 | v3 上 0 会直接传给 glamour 导致空输出；自适应只在配置文件 `width: 0` 生效，且有 120 列硬上限（突破用 `GLOW_WIDTH`） |
| 5 | glow OSC 8 超链接 | 以 BEL（`\a`）结尾，yazi ANSI 解析不认识（预览折行处 `^G`）、less < 590 会拆坏；yazi 插件与 opener 用 sed 剥除 |
| 6 | glow 非 TTY + 文件参数输出为空 | 预览插件必须 `glow - < 'file'` 从 stdin 读 |
| 7 | eza 非 TTY 自动关颜色 | 预览插件必须 `--color=always` |
| 8 | yazi 目录 mime 是 `folder/*` | 不是 `inode/directory`（26.9.1 实测） |
| 9 | `.md` 的 mime 是 `text/plain` | open / previewer 规则必须加 `url = "*.md"` 兜底 |
| 10 | 插件里 `job.file.path` 是 userdata | 传给 `Command:arg()` 前必须 `tostring()` |
| 11 | tmux 2.7 不认 `~/.config/tmux/` | XDG 支持是 3.1+，配置须放 `~/.tmux.conf` |
| 12 | tmux `mode-keys emacs` | copy-mode 搜索是 `C-s` / `C-r`，不是 vi 的 `/` |
| 13 | PATH 前置判断 | 只判断「存在 `.local/bin`」会失效（它存在但不在首位），必须判断「是否第一项」 |
| 14 | fzf asset 命名 | tag `v0.75.0`、文件 `fzf-0.75.0-…`，不带 v 前缀 |
| 15 | `ya pkg add` 语法 | `repo:name` 冒号分隔；fzf 插件已内置化，add 会失败属正常 |

## 原始档案：外层 install.md（2026-11-17）

记录本机（TencentOS Server 3.3 / glibc 2.28 / x86_64）上四个工具的安装过程、失败根因和重装命令。
整理日期：2026-11-17。

> 以下内容为外层 `install.md` 的原始档案/历史记录，命令、路径、版本号、报错文本与实测数据按原文保留。它记录的是当时的 TencentOS Server 3.3 / glibc 2.28 / x86_64 本机安装复盘；当前跨平台操作以上文脚本入口和平台指南为准，旧路径与旧版本不得当作当前推荐操作。

### 1. 版本 / 路径档案

| 工具 | 版本 | 二进制 | 备注 |
|---|---|---|---|
| `tmux` | 2.7 | `/usr/bin/tmux` | 系统自带；`mode-keys emacs`、`prefix C-b`、`mouse on`、`history-limit 50000` |
| `rustc` / `cargo` | 1.100.0 | `~/.cargo/bin/`（rustup） | stable-x86_64-unknown-linux-gnu |
| `eza` | 0.23.5 | `~/.cargo/bin/eza` → `~/.local/bin/eza` | `cargo install` 成功 |
| `fd` | 10.2.0 | `~/.local/bin/fd` | GitHub Release musl 静态包；yazi `s` 键与 `gf` 平铺视图依赖 |
| `yazi` / `ya` | 26.9.1 (8dd895c 2026-09-01) | `~/.local/bin/yazi`、`~/.local/bin/ya` | GitHub Release **musl 静态包**；`--version` 已验证 |
| `ya`（残留，已清理） | 26.5.6 | `~/.cargo/bin/ya.cargo-26.5.6.bak` | `cargo install yazi-cli` 产物；曾遮蔽新版，见 §5。2026-11-17 已 mv 备份，`~/.cargo/bin` 下不再有可执行的 `ya` |
| `yazi-build`（残留，已清理） | 26.9.1 | `~/.cargo/bin/yazi-build.empty.bak` | 镜像路径下 bootstrap 被跳过，实为空壳（`--version` 报 `unknown task`）。2026-11-17 已 mv 备份 |
| `glow` | v3.0.0 | `~/.local/bin/glow` → `$GOPATH/bin/glow` | `go install charm.land/glow/v3@latest`；`--version` 显示 `unknown (built from source)` |
| `go` | 1.26.7 | `/usr/bin/go` | GOPATH `/data/mm64/cheffwang/go` |

### 2. glow：安装与配置修复

#### 安装

```bash
go install charm.land/glow/v3@latest
ln -sf "$(go env GOPATH)/bin/glow" "$HOME/.local/bin/glow"
```

版本路径陷阱（实测）：

| 命令 | 结果 |
|---|---|
| `go install github.com/charmbracelet/glow@latest` | 成功，但装的是 **v1.5.1（2023）** |
| `go install github.com/charmbracelet/glow/v2@latest` | 成功，v2.1.2 |
| `go install github.com/charmbracelet/glow/v3@latest` | 失败：`module declares its path as: charm.land/glow/v3 but was required as: github.com/charmbracelet/glow/v3` |
| `go install charm.land/glow/v3@latest` | 成功，v3.0.0（要求 Go ≥ 1.26.5） |

失败过的假象：`go install` 本来就是成功的，只是 `$GOPATH/bin` 不在 PATH 里，表现为「装完找不到命令」。
另外 `dnf` 在本机本身不可用（任何包都报 `[Errno 13] 权限不够: b'/.Trash-1000'`），TencentOS 源里也没有 glow 包；
无 brew / apt，官方文档那两条不适用。

#### 配置（`~/.config/glow/glow.yml`）

`glow config` 生成的默认模板写死 `width: 80`，而代码里 `viper.SetDefault("width", 0)` 才是自适应——
**模板默认值与代码默认值打架**。已改为 `width: 0`，模板见 `config/glow.yml`。

`validateOptions`（`main.go` 166-209）的判定：只有 `width == 0` 且 stdout 是 TTY 时才探测终端宽度，
并且 `if width > 120 { width = 120 }` 硬上限；非 0 的 width 不进这个分支，因此显式 `-w N` / `GLOW_WIDTH=N` 可突破上限。
非 TTY（管道、被工具捕获）时兜底回 80。

实测渲染宽度（pty）：cols=100 → 98；cols=130 / 160 / 200 → 均 118（= 120 减去 style 的 2 列 padding）；`-w 190` → 188。

**不要用 `-w 0` 去「禁用换行」**：`Flags().Changed("width")` 为真会跳过整段检测，直接把 0 传给
`glamour.WithWordWrap(0)`，实测输出为空（2 字节）。help 里那句 `set to 0 to disable` 在 v3 上是坑。

### 3. yazi：cargo install 失败根因（完整链条）

#### 现象

```bash
cargo install --locked yazi-fm yazi-cli
# Summary Successfully installed yazi-cli! Failed to install yazi-fm
```

真实报错：

```
error: couldn't read .../yazi-runner-26.5.6/../yazi-plugin/preset/plugins/null.lua: No such file or directory
... 共 26 个同类（noop.lua / mime.lua / json.lua / fzf.lua ...）
error: could not compile `yazi-runner` (lib) due to 26 previous errors
error: failed to compile `yazi-fm v26.5.6`
```

#### 根因

`yazi-macro-26.5.6/src/asset.rs:33,38` 的 asset 宏按 **monorepo 兄弟目录布局**写死了相对路径：

```rust
std::fs::read(concat!(env!("CARGO_MANIFEST_DIR"), "/../yazi-plugin/preset/", $name, ".lua"))
&include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/../yazi-plugin/preset/", $name, ".lua"))
```

从 registry 安装时每个 crate 单独解压成带版本号的目录：
`yazi-runner-26.5.6/`、`yazi-plugin-26.5.6/`。宏拼出来的却是
`yazi-runner-26.5.6/../yazi-plugin/`（**不带版本号**），该目录不存在 → 26 个 `include_bytes!` 全失败。
`yazi-cli` 不走这些宏，所以装成功；`yazi-fm` 走，所以失败。

#### 为什么官方防护没拦住（腾讯镜像是帮凶）

`yazi-fm-26.5.6/build.rs:19-26` 有防护：检测到 manifest 路径含 `/registry/src/index.crates.io-`
且没有 `YAZI_CRATE_BUILD` 时会 panic，提示必须改用 `cargo install --force yazi-build`。
本机 `~/.cargo/config.toml` 把 crates.io 替换成腾讯镜像 `sparse+https://mirrors.tencent.com/cargo/`，
解压路径是 `.../registry/src/mirrors.tencent.com-dacf54fc52f17fc8/` → **不匹配硬编码字符串** → 防护静默跳过。

同一个坑也废掉了 `cargo install --force yazi-build`：`yazi-build-26.9.1/build.rs` 同样只认
`index.crates.io-`，镜像路径下走 `else` 分支打印 `installer skipped` 直接返回，
只留下一个空壳 `yazi-build` 二进制，没有 clone 仓库、没有装 `yazi`。

**结论**：`cargo install --locked yazi-fm yazi-cli` 本身就不是官方支持的路径；`--locked` 是无辜的（包内 `Cargo.lock` 存在，也没报 lock 错误）。

#### 排除项

`rustc 1.100.0` ≥ MSRV `1.95.0`（edition 2024）；磁盘剩 1.7T、内存 available 90G；
`gcc/clang/cmake/pkg-config/oniguruma/openssl-devel` 齐全；镜像拉包正常。

#### 采用的安装方式

crates.io 上 `yazi-fm` 最新只到 `26.5.6`（2026-05-05），官方 Release 已到 `v26.9.1`，走 cargo 也装不到新版。

**gnu 包不可用**：本机 glibc 2.28，`yazi-x86_64-unknown-linux-gnu.zip` 需要
`GLIBC_2.29 / 2.30 / 2.32 / 2.33 / 2.34 / 2.39` 及 `GLIBC_ABI_DT_RELR`，直接报
`version GLIBC_2.39 not found`。

**最终方案（musl 静态包，static-pie linked，不依赖系统 glibc）**：

```bash
curl -fL -o /tmp/yazi.zip \
  https://github.com/sxyazi/yazi/releases/download/v26.9.1/yazi-x86_64-unknown-linux-musl.zip
unzip -o /tmp/yazi.zip -d /tmp/yazi-dist
d=/tmp/yazi-dist/yazi-x86_64-unknown-linux-musl
install -m 755 "$d/yazi" "$HOME/.local/bin/yazi"
install -m 755 "$d/ya"   "$HOME/.local/bin/ya"
yazi --version && ya --version
rm -rf /tmp/yazi.zip /tmp/yazi-dist
```

包内还含 `completions/`（bash / zsh / fish / nu / elv / ps1），本次未安装。

### 4. eza 与 4.5. fd

```bash
cargo install eza            # 已成功，v0.23.5
ln -sf "$HOME/.cargo/bin/eza" "$HOME/.local/bin/eza"
```

`~/.cargo/bin` 不在非交互 shell 的 PATH 里（IDE / 脚本场景），软链到已在 PATH 的 `~/.local/bin` 后可用。
eza 无配置文件，靠 alias 与 `EZA_COLORS` 等环境变量，见 `config/bashrc.snippet.sh`。

#### 4.5. fd（2026-11-18 补装）

yazi 的 `s` 键（fd 按文件名搜索）与 `gf` 平铺视图（`search_do --via=fd`）依赖 fd，
本机此前未装。同 yazi 一样用 musl 静态包规避 glibc 2.28：

```bash
curl -fsSL -o /tmp/fd.tgz \
  https://github.com/sharkdp/fd/releases/download/v10.2.0/fd-v10.2.0-x86_64-unknown-linux-musl.tar.gz
tar -xzf /tmp/fd.tgz -C /tmp
install -m 755 /tmp/fd-v10.2.0-x86_64-unknown-linux-musl/fd ~/.local/bin/fd
fd --version   # → fd 10.2.0
```

### 5. PATH 与版本错配（务必留意，历史记录）

> **2026-11-17 更新：残留已清理。** `~/.cargo/bin/ya` 与 `~/.cargo/bin/yazi-build` 已分别 mv 为
> `ya.cargo-26.5.6.bak` / `yazi-build.empty.bak`（`cargo install --list` 为空、无清单记录，
> `cargo uninstall` 会报未安装，故直接改名）。清理后实测 `ya → ~/.local/bin/ya` (26.9.1)，
> 即使 bashrc 片段丢失也不会再错配。以下为历史记录。

`~/.bashrc` 最末尾有 `. "$HOME/.cargo/env"`，该脚本把 `~/.cargo/bin` **prepend** 到 PATH 第 1 位。
当时的实测：

```
ya   -> ~/.cargo/bin/ya      (26.5.6，旧版，遮蔽新版)
eza  -> ~/.cargo/bin/eza     (软链同源，版本一致)
yazi -> ~/.local/bin/yazi    (26.9.1)
glow -> ~/.local/bin/glow    (v3.0.0)
```

即 **yazi 26.9.1 配 ya 26.5.6** 的版本错配。`config/bashrc.snippet.sh` 通过把 `~/.local/bin` 前置修正，
且该片段必须追加在 `.bashrc` 最末尾（在 `. "$HOME/.cargo/env"` 之后）才生效。

清理动作（已执行）：
```bash
mv ~/.cargo/bin/ya ~/.cargo/bin/ya.cargo-26.5.6.bak
mv ~/.cargo/bin/yazi-build ~/.cargo/bin/yazi-build.empty.bak
```

可选的进一步清理（未执行，按需）：
```bash
# registry 里的 yazi 26.5.6 / 26.9.1 源码缓存（共约 10M）
rm -rf ~/.cargo/registry/src/*/yazi-*
# 下载缓存（66M，全部 crate 的 .crate 包，不止 yazi）
# 谨慎：清了不影响已安装工具，但下次 cargo install 要重新下载
rm -rf ~/.cargo/registry/cache
```

自检：
```bash
bash -ic 'command -v ya; ya --version'   # 期望 ~/.local/bin/ya / 26.9.1
```

### 6. 重装 / 校验命令汇总

```bash
# 工具版本
tmux -V; yazi --version; ya --version; glow --version; eza --version

# 解析路径
bash -ic 'for b in tmux yazi ya glow eza; do printf "%-6s %s\n" "$b" "$(command -v "$b")"; done'

# 配置
cat ~/.config/glow/glow.yml
tmux show-options -g | grep -E 'mouse|history-limit|prefix'
tmux show-window-options -g mode-keys

# 二进制类型（确认 yazi 是静态包）
file ~/.local/bin/yazi ~/.local/bin/ya
```

### 7. 落地启用记录（2026-11-17）

- 备份 `~/.bashrc` → `~/.bashrc.bak.andy-tui-helper`；在文件末尾追加
  `. "$HOME/andy-tui-helper/config/bashrc.snippet.sh"`，位置在 `. "$HOME/.cargo/env"` **之后**。
- 新建 `~/.config/yazi/yazi.toml`（含 `[plugin] prepend_previewers`）与
  `~/.config/yazi/plugins/glow.yazi/main.lua`（glow markdown 预览插件）。
- 模板副本同步到 `~/andy-tui-helper/config/yazi/`，旧路径 `config/yazi.toml` 已删除，避免两份不一致。
- `~/.tmux.conf` / `~/.config/glow/glow.yml` 原本就与模板等价，**未改动**；tmux `main` 会话未重启。
- 清理 cargo 残留：`~/.cargo/bin/ya`（26.5.6）与 `~/.cargo/bin/yazi-build`（空壳）已 mv 为 `.bak`；
  验证 `ya → ~/.local/bin/ya` (26.9.1)、`yazi` 不受影响，详见 §5。

#### 修过的一个 bug：PATH 前置判断

`bashrc.snippet.sh` 初版写的是：

```bash
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;          # 只要存在就跳过 → 错误
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
```

PATH 里本来就**存在** `.local/bin`，但排在 `.cargo/bin` 之后，于是分支命中 `;;` 直接跳过，
`ya` 仍解析到 `~/.cargo/bin/ya` (26.5.6)。修正为只在它**已是第一项**时跳过：

```bash
case "$PATH" in
  "$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
```

修正后实测：`PATH` 第 1 项 `~/.local/bin`、第 2 项 `~/.cargo/bin`；
`ya → ~/.local/bin/ya` / `26.9.1`；`y`/`yg`/`gw` 三个 wrapper 与 `ll`/`lt`/`lg` 三个 alias 均已定义。

#### 插件静态校验

- `luajit -e "assert(loadfile('~/.config/yazi/plugins/glow.yazi/main.lua'))"` 语法通过
- `tomllib` 解析 `yazi.toml` 通过，`prepend_previewers` 三条规则正确
- `glow -s dark -w 60 - < file` 实测 stderr 为空、stdout 为渲染文本
- 含单引号的路径经 `quote()` 转义后命令可正常执行
- 插件模板副本与实际生效文件 `diff` 一致
- **未实跑 yazi TUI**（沿用用户取消的那次冒烟验证），实际预览效果需在 tmux 里打开 `.md` 确认

### 8. git 工作流与编辑器套件（2026-11-18 补装，原始档案）

lazygit / fzf / git.yazi / vcs-files.yazi / helix 五件，解决"yazi 代替 VSCode"的三个缺口
（git 视图、模糊搜索、编辑器）。版本档案：

| 工具 | 版本 | 二进制 | 安装方式 |
|---|---|---|---|
| `lazygit` | 0.66.3 | `~/.local/bin/lazygit` | GitHub Release 单二进制（Go 静态，无 glibc 依赖） |
| `fzf` | 0.75.0 | `~/.local/bin/fzf` | GitHub Release 单二进制（Go 静态） |
| `git.yazi` / `vcs-files.yazi` | 1ef5fe0 | `~/.config/yazi/plugins/` | `ya pkg add`（模板副本在 `config/yazi/plugins/`） |
| `helix` | 25.07.1 | `~/.local/bin/hx` → `~/.cargo/bin/hx` | **本机源码编译**（官方包 glibc 不兼容，见 §8.4） |

#### 8.1 lazygit（git 面板，yazi `gi` 拉起）

```bash
curl -fsSL -o /tmp/lazygit.tgz \
  https://github.com/jesseduffield/lazygit/releases/download/v0.66.3/lazygit_0.66.3_Linux_x86_64.tar.gz
tar -xzf /tmp/lazygit.tgz -C /tmp lazygit
install -m 755 /tmp/lazygit ~/.local/bin/lazygit
```

yazi 侧不需要配置 lazygit 本身，`gi` 键 `shell --block lazygit`（keymap.toml）即可。

#### 8.2 fzf（模糊搜索，yazi `z` 键）

```bash
curl -fsSL -o /tmp/fzf.tgz \
  https://github.com/junegunn/fzf/releases/download/v0.75.0/fzf-0.75.0-linux_amd64.tar.gz
tar -xzf /tmp/fzf.tgz -C /tmp fzf
install -m 755 /tmp/fzf ~/.local/bin/fzf
```

⚠️ asset 文件名**不带 v 前缀**（tag 是 `v0.75.0`、文件是 `fzf-0.75.0-…`），拼错 404。
yazi 26.9.1 默认键位已把 `z` 绑到内置 fzf 插件（`keymap-default.toml` 实测确认，
无需改 keymap）。候选源与弹窗外观由 `FZF_DEFAULT_COMMAND` / `FZF_DEFAULT_OPTS` 控制，
已设在 `config/bashrc.snippet.sh`（fd 候选源，含隐藏文件、排除 .git）。

版本号探测备注：GitHub API 匿名调用限流 403；`/releases/latest` 页面已不返回 302 重定向，
解析版本号要用 expanded_assets 页面或 HTML 里的 `/releases/tag/…` 链接。

#### 8.3 yazi 官方插件（列表角标 + 变更文件视图）

```bash
ya pkg add yazi-rs/plugins:git
ya pkg add yazi-rs/plugins:vcs-files
```

⚠️ 语法是 `repo:name`（**冒号**）；写成 `repo#name` 报 "must be in kebab-case"。
⚠️ `yazi-rs/plugins:fzf` 会失败——fzf 插件已内置化并从插件仓库移除，属正常。

git.yazi 三件套（缺一角标不显示）：`init.lua` 的 `require("git"):setup`、
`yazi.toml` 的两条 `prepend_fetchers`、`theme.toml` `[git]` 段配色。
vcs-files.yazi 提供 `gv` 键的 `vcs://` 虚拟视图（git diff HEAD + untracked）。

#### 8.4 helix（编辑器；glibc 2.28 回退源码编译）

官方包 `helix-25.07.1-x86_64-linux.tar.xz` 实测 `ldd` 要求 `GLIBC_2.29/2.32/2.33/2.34`
（同 yazi gnu 包的坑，本机 glibc 2.28）。回退源码编译：

```bash
# 1) 源码 + grammar 子模块
git clone --recurse-submodules --depth 1 --branch 25.07.1 \
  https://github.com/helix-editor/helix /tmp/helix-src
# 2) 用 rustup stable 编译（repo 的 rust-toolchain.toml 锁 1.82，会因依赖 edition2024 失败；
#    RUSTUP_TOOLCHAIN 强制覆盖为 stable，--locked 用仓库 Cargo.lock 避免重解析拉新依赖）
cd /tmp/helix-src && RUSTUP_TOOLCHAIN=stable cargo install --path helix-term --locked
# 3) 软链（同 eza 约定；~/.cargo/bin 非交互 shell 不可见）
ln -sf ~/.cargo/bin/hx ~/.local/bin/hx
# 4) runtime（查询/主题/语法高亮，与二进制同版本，平台无关）从官方包提取
mkdir -p ~/.local/lib/helix
tar -xJf /tmp/helix.tar.xz -C /tmp && cp -r /tmp/helix-25.07.1-x86_64-linux/runtime ~/.local/lib/helix/
```

`HELIX_RUNTIME` / `EDITOR=hx` / `VISUAL=hx` 环境变量在 `config/bashrc.snippet.sh`；
用户配置 `~/.config/helix/config.toml`（模板 `config/helix/config.toml`：gruvbox、相对行号）。

编译踩坑记录：① 非 `bash -ic` 环境无 `~/.cargo/bin`，nohup 后台脚本要显式 export PATH；
② helix 仓库 `rust-toolchain.toml` 锁 1.82.0，cargo 1.82 无 edition2024 feature，
不带 `--locked` 时重新解析依赖必失败，解法见上；③ grammar 拉取 245 个中 2 个失败：
`gotmpl` 原仓库 `dannylongeuay/tree-sitter-go-template` 已从 GitHub 删除（git 报
"could not read Username" = 404），按 helix 主分支换成 `ngalaiko/tree-sitter-go-template`
（rev `aa71f63…`）；`prolog` 在 codeberg.org（本网络不可达），从 `languages.toml`
删除其 `[[grammar]]` 条目（`[[language]]` 保留，代价仅 prolog 文件无语法高亮）。
补丁后重跑 `cargo install --path helix-term --locked`，已编译的 247 个 crate 直接复用。

#### 8.5 跨平台备注

macOS 平台文档目前只有占位 README；以下是外层 `install.md` 的历史记录原样保留。

本仓库目标是跨平台配置：yazi / tmux / glow / eza / lazygit / fzf 的配置文件在
Linux / macOS / Windows 通用；差异只在二进制安装命令：
- macOS：`brew install lazygit fzf helix ripgrep`（helix 官方包在 macOS 可直接用）
- 其他 Linux（glibc ≥ 2.34）：helix 官方包可直接用，无需源码编译
- Windows：`scoop install lazygit fzf helix`；tmux 无（用 Windows Terminal 多 pane）
- 插件（git.yazi / vcs-files.yazi）与全部 TOML 配置跨平台零改动
