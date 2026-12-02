# helix（hx）

配置源文件：`../../config/helix/config.toml`。linux-fedora 会安装 `hx` 并把配置链接到 `~/.config/helix`；win11 的 `bootstrap.ps1` 也链接这份配置，但 `install.ps1` 不安装 helix，需要单独安装并加入 PATH。

| 按键 | 作用 |
| --- | --- |
| `i` / `Esc` | 进入 / 退出插入模式 |
| `w` / `e` / `b` | 按 word 向后 / 向词尾 / 向前移动 |
| `x` / `d` | 删字符 / 删选择（选区朝向自动） |
| `v` / `V` | 进入字符 / 行选择 |
| `y` / `p` | 复制（同步系统剪贴板）/ 粘贴选择 |
| `u` / `U` | 撤销 / 重做 |
| `:w` / `:q` | 保存 / 退出（`wq` 保存退出） |
| `space f` / `space s` | 文件选择器 / 全工程符号搜索 |

> 剪贴板方案（ssh 远程，仅 Linux/SSH 验证）：yank 时发 OSC 52（由本地终端写入本机剪贴板）+ 写 tmux buffer；paste 读 tmux buffer。写入端为 `../../config/helix/clip-provider.sh`，由 `config.toml` 的 `paste` 调用，需可执行权限。Win11 虽链接同一份配置，但该链路依赖 tmux / `/dev/pts` / `flock`，未适配，Win11 请使用 Helix 原生剪贴板。linux-fedora 在 glibc 2.28 上必须源码编译，见 `../linux-fedora-toolchain.md` 第 3.2 节。

---

## 原始速查（andy-tui-helper 档案，逐字收录外层 cheat-sheet.md 的 helix 段）

| 键 | 作用 |
|---|---|
| `i` / `Esc` | 进入 / 退出插入模式 |
| `w` / `e` / `b` | 下一 word 词首 / 词尾 / 上一 word |
| `v` / `V` | 字符选择 / 行选择（鼠标拖选也可） |
| `y` / `p` / `R` | 复制 / 粘贴选择 / 替换选择（不进剪贴板的内部寄存器） |
| `x` / `d` / `c` | 删字符 / 删选择 / 改选择（删后进插入） |
| `u` / `U` | 撤销 / 重做 |
| `/` | 文件内搜索；`n` / `N` 下/上个匹配 |
| `Space f` / `Space s` | 文件选择器（fzf 式）/ 全工程符号搜索 |
| `Space w d` / `Space q` | 关闭当前文件 / 退出 |
| `:w` / `:wq` / `:q!` | 保存 / 保存退出 / 强制退出 |

> 复制粘贴：`v` 选中 → `y` 复制（进 helix 寄存器）→ 移动光标 `p` 粘贴，全程不用剪贴板。
> 要粘贴到终端外：无 GUI 服务器上没有系统剪贴板，用 tmux `C-b ]` 或终端自带选择复制。
