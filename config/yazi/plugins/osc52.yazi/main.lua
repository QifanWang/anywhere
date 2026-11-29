--- anywhere: copy hovered/selected paths to the system clipboard via OSC 52.
--- 场景：SSH 到无 GUI 服务器时没有本地剪贴板工具（xclip / wl-copy），内建 yank 只进
--- yazi 内部剪贴板，落不到本机系统剪贴板；OSC 52 序列由外层终端解析后写入本机剪贴板。
---
--- tmux 内的链路（实测 tmux 2.7，与 helix clip-provider.sh 同一策略）：
---   pane 进程发出的 OSC 52 会被 tmux 吞掉（set-clipboard=on 也只存 buffer 不转发，
---   转发是更高版本 tmux 的能力）→ 枚举本 session 已 attach client 的 tty，直接写
---   各 client tty 绕过 tmux，由本地终端写入本机系统剪贴板。
--- 非 tmux：io.write 直接写 stdout（与官方 term-cwd.yazi 的发送机制相同）。
--- 注意：客户端终端的焦点机制——OSC 52 只在终端获得焦点时生效，复制后直接去目标
--- app 粘贴，中途别聚焦其他终端标签。
--- @since 26.9.1（实测 yazi 26.9.1 / tmux 2.7 / VSCode 终端）

-- Pure Lua base64：插件环境无标准库 base64，也不依赖外部 base64 命令
-- （避免每次复制 spawn 子进程；Windows 亦无 base64 命令）。
-- 兼容 Lua 5.1-5.4：不用 // 整除，用 math.floor。
local function b64encode(s)
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local out = {}
	for i = 1, #s, 3 do
		local c1, c2, c3 = s:byte(i, i + 2) -- c2/c3 可为 nil（尾部不足 3 字节）
		local pad = 0
		if not c2 then
			c2, pad = 0, 2
		elseif not c3 then
			c3, pad = 0, 1
		end

		local n = c1 * 65536 + c2 * 256 + c3
		local i1 = math.floor(n / 262144) + 1
		local i2 = math.floor(n / 4096) % 64 + 1
		local i3 = math.floor(n / 64) % 64 + 1
		local i4 = n % 64 + 1

		local chunk
		if pad == 2 then
			chunk = string.char(chars:byte(i1), chars:byte(i2)) .. "=="
		elseif pad == 1 then
			chunk = string.char(chars:byte(i1), chars:byte(i2), chars:byte(i3)) .. "="
		else
			chunk = string.char(chars:byte(i1), chars:byte(i2), chars:byte(i3), chars:byte(i4))
		end
		out[#out + 1] = chunk
	end
	return table.concat(out)
end

local function emit(payload)
	if os.getenv("TMUX") then
		-- 绕过 tmux 直写 client tty：sh 子进程继承 yazi 的 TMUX / TMUX_PANE 环境，
		-- 逻辑与 helix clip-provider.sh 的 tmux 分支一致。
		local cmd = [==[
sess=
[ -n "$TMUX_PANE" ] && sess=$(tmux display-message -p -t "$TMUX_PANE" '#S' 2>/dev/null)
if [ -n "$sess" ]; then
	set -- $(tmux list-clients -t "$sess" -F '#{client_tty}' 2>/dev/null)
else
	set -- $(tmux list-clients -F '#{client_tty}' 2>/dev/null)
fi
for ct in "$@"; do
	[ -w "$ct" ] && printf '%s' "$OSC52_PAYLOAD" > "$ct" 2>/dev/null
done
]==]
		local _, err = Command("sh")
			:arg({ "-c", cmd })
			:env("OSC52_PAYLOAD", payload)
			:output()
		if err then
			ya.notify { title = "osc52", content = "Failed to write client tty: " .. tostring(err), level = "error", timeout = 5 }
		end
	else
		io.write(payload)
		io.flush()
	end
end

local function entry(_)
	local list = {}
	-- 优先取多选；无选中时取悬停项
	for _, url in ipairs(cx.active.selected) do
		list[#list + 1] = tostring(url)
	end
	if #list == 0 and cx.active.current.hovered then
		list[#list + 1] = tostring(cx.active.current.hovered.url)
	end

	if #list == 0 then
		ya.notify { title = "osc52", content = "No file hovered", level = "warn", timeout = 3 }
		return
	end

	-- \27 = ESC, \7 = BEL（OSC 序列结束符，与 ST 等价；多文件路径以 \n 连接）
	emit("\27]52;c;" .. b64encode(table.concat(list, "\n")) .. "\7")
end

return { entry = entry }
