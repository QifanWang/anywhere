#!/bin/sh
# helix 自定义剪贴板 provider 写入端（yank 时被调用，内容经 stdin 传入）
# 两条链路，按场景选择：
# 1. 非 tmux：hx spawn 的子进程无控制终端（/dev/tty 打不开），沿父进程链
#    探测 hx 进程的 pty，直接向该 pty 写 OSC 52，由客户端终端
#    （VSCode/CodeBuddy xterm.js，需支持 OSC 52）写入本地系统剪贴板。
# 2. tmux 内：本机 tmux 仅 2.7，pane 发出的 OSC 52 会被 tmux 吞掉
#    （set-clipboard=external 直接丢弃；=on 也只存 buffer 不转发外层终端，
#    pane OSC 52 转发是 tmux 更高版本的能力，实测确认）。
#    → 改为 1) 写 tmux buffer（供 helix 内 p 粘贴，读侧 show-buffer）
#           2) 遍历本 pane 所属 session 的已 attach client，直接写各 client
#              的 tty（即本地终端的 pty），绕过 tmux 直达本地剪贴板。
# 可用 HX_CLIP_TTY=/dev/pts/N 显式指定 pty 覆盖自动探测（仅非 tmux 场景）。
c=$(cat)
b64=$(printf %s "$c" | base64 -w 0)

if [ -n "$TMUX" ]; then
  # 写 tmux buffer：helix 内 p（=tmux show-buffer）从这里读
  printf %s "$c" | tmux load-buffer - 2>/dev/null

  # 定位本 pane 所属 session 的 client，直接写 client tty
  sess=
  [ -n "$TMUX_PANE" ] && sess=$(tmux display-message -p -t "$TMUX_PANE" '#S' 2>/dev/null)
  if [ -n "$sess" ]; then
    set -- $(tmux list-clients -t "$sess" -F '#{client_tty}' 2>/dev/null)
  else
    set -- $(tmux list-clients -F '#{client_tty}' 2>/dev/null)
  fi
  for ct in "$@"; do
    [ -w "$ct" ] && printf '\033]52;c;%s\007' "$b64" > "$ct" 2>/dev/null
  done
  exit 0
fi

# 非 tmux：沿父进程链探测 hx 的 pty
tty_path=
if [ -n "$HX_CLIP_TTY" ] && [ -w "$HX_CLIP_TTY" ]; then
  tty_path="$HX_CLIP_TTY"
else
  p=$$
  i=0
  while [ "$p" != 1 ] && [ $i -lt 10 ]; do
    t=$(ps -o tty= -p "$p" 2>/dev/null)
    case "$t" in
      pts/*|tty*) tty_path="/dev/$t"; break ;;
    esac
    p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
    i=$((i+1))
  done
fi

if [ -n "$tty_path" ] && [ -w "$tty_path" ]; then
  # 互斥锁：防止多个 hx 实例并发发序列导致 OSC 52 拼坏
  exec 9>"$HOME/.config/helix/.cliplock" || true
  flock 9 2>/dev/null
  printf '\033]52;c;%s\007' "$b64" > "$tty_path" 2>/dev/null
  flock -u 9 2>/dev/null
fi
true
