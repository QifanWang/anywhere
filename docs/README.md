# docs 目录说明

本目录存放工具链的**说明与对照**，不含实际配置源（在 `config/`）和安装脚本（在 `scripts/`）。

| 文件 | 职责 |
| --- | --- |
| `win11-toolchain.md` | Windows 11 工具链指南：前置说明、工具与功能、安装/配置/验证流程 |
| `linux-fedora-toolchain.md` | Fedora / RHEL 系工具链指南，TencentOS 实测 |
| `toolchain.yaml` | 跨平台工具/功能对照，仅对齐各平台指南的「工具与功能」清单 |
| `cheatsheet/` | 按工具拆分的命令速查，见 `cheatsheet/README.md` |
| `tui-workflow-gaps.md` | 现代 TUI 工作流缺口分析（分析记录，未实施） |

## 各文件关系

- **平台指南**（`*-toolchain.md`）是操作入口：说明本平台装什么、怎么装、怎么验证。
- **`toolchain.yaml`** 只做对照：把各平台的工具与功能列在一起，数据取自平台指南的「工具与功能」小节。要改工具清单，先改平台指南，再同步到这里。
- **`cheatsheet/`** 只收录命令与按键，不重复安装步骤；安装步骤以平台指南为准。
- **`tui-workflow-gaps.md`** 是阶段性分析记录，只描述缺口与优先级，不含实施方案。

## 章节结构

两份平台指南结构相同：

| 文档 | 章节 |
| --- | --- |
| `win11-toolchain.md` | 1. 前置说明 / 2. 工具与功能 / 3. 安装、配置与验证 |
| `linux-fedora-toolchain.md` | 1. 前置说明 / 2. 工具与功能 / 3. 安装、配置与验证 |

第 3 节下分「前置准备」与「工具链」，工具链内按 安装 / 配置链接 / 验证 / 排错 展开。

`toolchain.yaml` 的 `platforms.<平台>.tools` 与 `functions` 取自各指南的「工具与功能」清单（均为第 2 节）；安装/配置脚本对应「安装、配置与验证」节，不在 YAML 中重复。

## 原始档案：外层 README.md 目录索引

> 以下表格为外层 `README.md` 的历史目录索引，旧文件名与旧配置路径按原文保留；当前仓库布局以本目录上表及平台指南为准。

| 文件 | 用途 |
|---|---|
| `cheat-sheet.md` | 一页速查：键位 + 命令 + 组合动作 |
| `guide.md` | 完整指南：分工、布局、工具串联、工作流、坑清单 |
| `install.md` | 安装复盘：踩坑根因、版本/路径档案、重装命令 |
| `config/bashrc.snippet.sh` | `y` / `yg` / `gw` wrapper、eza alias、PATH 修正 |
| `config/tmux.conf` | 现有配置副本 + 可选增强 |
| `config/glow.yml` | glow 配置（`width: 0` 等） |
| `config/yazi/yazi.toml` | yazi 配置（含 glow / eza 预览器注册） |
| `config/yazi/theme.toml` | 中栏图标主题（Nerd Font 字形，依赖本地终端字体） |
| `config/yazi/keymap.toml` | 键位补充：`gf` 平铺展开视图（fd 引擎） |
| `config/yazi/plugins/glow.yazi/main.lua` | markdown → glow 渲染预览插件 |
| `config/yazi/plugins/eza.yazi/main.lua` | 目录 → eza 树状预览插件 |
| `scripts/agent-layout.sh` | 一键 agent 布局：左 shell + 右 yazi（全局三栏配置；`.md` 按 `o` → glow 精读） |

## 原始档案：install.md §8.5 跨平台备注

> 以下为原始档案/历史记录。macOS 平台文档目前只有占位 README，安装命令以历史记录原样保留；当前各平台入口以 `win11-toolchain.md`、`linux-fedora-toolchain.md` 与脚本为准。

- macOS：`brew install lazygit fzf helix ripgrep`（helix 官方包在 macOS 可直接用）
- 其他 Linux（glibc ≥ 2.34）：helix 官方包可直接用，无需源码编译
- Windows：`scoop install lazygit fzf helix`；tmux 无（用 Windows Terminal 多 pane）
- 插件（git.yazi / vcs-files.yazi）与全部 TOML 配置跨平台零改动
