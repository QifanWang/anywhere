#!/usr/bin/env bash
# andy-tui-helper / agent 工作布局：左 shell + 右 yazi
#
# 用法（必须在 tmux 会话内执行）：
#   bash ~/andy-tui-helper/scripts/agent-layout.sh [window名称] [目录] [右侧pane百分比]
#
# 布局：左宽 pane = 普通 shell（跑各种 CLI agent）；右 pane = yazi
#       （全局配置 ~/.config/yazi/，三栏：父目录 / 当前目录 / 预览），
#       选中/鼠标点击条目即在右半栏预览（目录 → eza 树，markdown → glow 渲染）。
#       .md 选中后按 o/Enter → glow 分页精读（q 回 yazi）；O 交互选 glow/edit；
#       其他文件按 o/Enter → $EDITOR 编辑。
#
# 2026-11-18：原 yazi-work 专用配置（YAZI_CONFIG_HOME=~/.config/yazi-work 两栏）已废弃，
# 右 pane 与日常使用共用全局配置，无需再部署第二份配置和 plugins/keymap symlink。

set -euo pipefail

name="${1:-agent}"   # 新 window 名称
dir="${2:-$PWD}"
pct="${3:-45}"   # 右侧 pane 宽度百分比

if [[ ! "$pct" =~ ^[0-9]+$ ]] || (( pct < 10 || pct > 90 )); then
  echo "右侧百分比须为 10~90 的整数: $pct" >&2
  exit 1
fi

if [[ -z "$name" ]]; then
  echo "window 名称不能为空" >&2
  exit 1
fi

if [[ ! -d "$dir" ]]; then
  echo "目录不存在: $dir" >&2
  exit 1
fi

if [[ -z "${TMUX:-}" ]]; then
  echo "请在 tmux 会话内运行本脚本" >&2
  exit 1
fi

ycfg="$HOME/.config/yazi"
if [[ ! -f "$ycfg/yazi.toml" ]]; then
  echo "缺少 $ycfg/yazi.toml，请先按 README 部署全局配置" >&2
  exit 1
fi

# 新 window，拿到 window_id 后用它现有的 pane_id 做后续 target（避免 pane index 重排）
win="$(tmux new-window -P -F '#{window_id}' -n "$name" -c "$dir")"
p0="$(tmux list-panes -t "$win" -F '#{pane_id}' | head -1)"

# 右侧跑 yazi（全局三栏配置），左侧保持普通 shell 供 CLI agent 使用
right="$(tmux split-window -h -P -F '#{pane_id}' -t "$p0" -c "$dir" -p "$pct")"
tmux send-keys -t "$right" "yazi" C-m
tmux select-pane -t "$p0"

cat <<EOF
布局已建立（左 $((100-pct))%…右 ${pct}%）：
  左 pane    普通 shell，直接跑 CLI agent
  右 pane    yazi 三栏：父目录 | 当前目录 | 预览（目录 → eza 树，.md → glow）
             鼠标点击 / 方向键选中即预览
             .md 按 o/Enter → glow 分页精读（q 回 yazi）；O 交互选 glow/edit
             其他文件按 o/Enter → \$EDITOR 编辑
             q 退出后该 pane 变回普通 shell

提示：右 pane 默认 ${pct}%（约 $(( $(tput cols) * pct / 100 )) 列）。
预览太挤可调 ratio：~/.config/yazi/yazi.toml 的 [1, 4, 3]（保存即热生效）；
或重新运行：bash ~/andy-tui-helper/scripts/agent-layout.sh <名称> "$dir" <百分比>
EOF
