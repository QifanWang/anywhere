# lazygit

Git 暂存 / 提交 / diff / stash 的 TUI，对标 VSCode Git 面板。yazi 里按 `gi` 拉起（`shell --block lazygit`），`q` 退出回 yazi。

> 本页逐字收录外层权威来源 `cheat-sheet.md` 的 lazygit 键位段与 `guide.md` §8 的 Git 工作流段，作为「原始速查 / andy-tui-helper 档案」；仓库其它文档中的相关记述与本页不一致时，按本页原文保留。

> 原始速查 / andy-tui-helper 档案：以下小节逐字收录外层 `cheat-sheet.md`，键位原文按此保留。

## lazygit（`gi` 进入；对标 VSCode Git 面板）

| 键 | 作用 |
|---|---|
| `h` / `l` | 折叠 / 展开侧栏（Local commits / Stash 等） |
| `Space` | 暂存 / 取消暂存当前文件（文件行上） |
| `a` | 全部暂存 / 取消 |
| `c` | 提交（写 message，Enter 确认） |
| `A` | 修补上一条提交（amend，不弹编辑器） |
| `d` | discard 选中文件 / 行 |
| `enter`（文件行） | 进 diff 视图：`Space` 暂存选中块、`v` 行选择模式 |
| `p` / `P` | pull / push |
| `z` / `Z` | 撤销 / 重做（基于 reflog） |
| `?` | 全部键位；`q` 退出回 yazi |

## 在 yazi 中的入口（原始速查：andy-tui-helper 档案，逐字收录 guide.md §8）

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
