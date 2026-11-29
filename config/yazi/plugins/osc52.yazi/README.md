# osc52.yazi

把选中 / 悬停文件的路径经 **OSC 52** 转义序列写入本机系统剪贴板（anywhere 原创，无上游）。

解决场景：SSH 到无 GUI 服务器时没有本地剪贴板工具（`xclip` / `wl-copy`），yazi 内建 yank
只进内部剪贴板，落不到本地（Mac / Windows）系统剪贴板。

## 链路

**tmux 内**（实测 tmux 2.7）：

```
yazi → 枚举 session client 的 tty（tmux list-clients）→ 直接写各 client tty → 本地终端 → 系统剪贴板
```

> 为什么绕过 tmux：实测 tmux 2.7 会吞掉 pane 进程发出的 OSC 52（`set -s set-clipboard on`
> 也只存 buffer 不转发外层终端，转发是更高版本 tmux 的能力）。策略与
> `~/.config/helix/clip-provider.sh`（helix 剪贴板 provider）一致。

**非 tmux**：`io.write` 直接写 stdout（与官方 `term-cwd.yazi` 的发送机制相同）。

## Usage

```toml
# keymap.toml
[[mgr.prepend_keymap]]
on   = [ "c" ]
run  = "plugin osc52"
desc = "复制路径到系统剪贴板（OSC 52）"
for  = "unix"
```

实现要点：

- 多选时全部路径以 `\n` 连接写入剪贴板；无选中时取悬停项
- base64 为纯 Lua 实现（不 spawn `base64` 命令，兼容 Lua 5.1-5.4）
- tmux 内经 `sh -c` 子进程执行 client tty 直写（继承 `TMUX` / `TMUX_PANE` 环境）

使用注意（来自 helix 侧同样机制的实测）：

- 外层终端须支持 OSC 52：VSCode 终端 / Windows Terminal ≥1.18 / iTerm2 / kitty；
  **macOS 自带 Terminal.app 不支持**
- 焦点机制：OSC 52 只在终端获得焦点时生效，复制后直接去目标 app 粘贴，
  中途别聚焦其他终端标签，否则其缓存写入会覆盖剪贴板

## License

MIT，随仓库分发。
