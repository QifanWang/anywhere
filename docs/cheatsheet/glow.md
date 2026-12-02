# glow

配置源文件：`../../config/glow/glow.yml`。

| 命令 | 作用 |
| --- | --- |
| `glow README.md` | 渲染指定文件 |
| `glow -p README.md` | 使用系统 Pager 查看长文档 |
| `glow -w 80 README.md` | 指定换行宽度 |
| `glow -s dark README.md` | 指定样式：`auto` / `dark` / `light` / 自定义 JSON |
| `glow -a .` | 包含隐藏文件与 `.gitignore` 中的文件 |
| `glow .` | 在目录中打开交互式 TUI |
| `glow` | 从当前目录开始浏览 Markdown |
| `glow -` | 从标准输入读取 |
| `glow config` | 用 `$EDITOR` 打开配置文件 |

管道用法：

```bash
curl -sL https://example.com/README.md | glow -
git log --oneline | glow -
```

交互式 TUI 按键：

| 按键 | 作用 |
| --- | --- |
| `↑` / `↓`、`j` / `k` | 上下移动 |
| `Enter` | 打开文档 |
| `Esc` | 返回上一层 |
| `/` | 搜索 |
| `?` | 帮助 |
| `q` / `Ctrl+C` | 退出 |

> v3 注意：`-w 0` 输出为空（自适应只在配置文件 `width: 0` 生效，且有 120 列硬上限）；预览插件应通过 stdin 读取（`glow - < file`），避免非 TTY + 文件参数输出为空。详见 `../toolchain.yaml`。

---

## 原始速查（andy-tui-helper 档案，逐字收录外层 cheat-sheet.md 的 glow 段）

```bash
glow doc.md                                  # 分屏 ≤120 列直接看
GLOW_WIDTH="$(tput cols)" glow doc.md        # 宽屏铺满，绕开 120 上限
glow -w 100 doc.md                           # 显式指定宽度
PAGER='less -R' glow -p doc.md               # 本机 PAGER=cat，必须显式指定
glow -s notty doc.md | rg '关键词'           # 无 ANSI，脚本化搜索
glow doc.md | sed 's/\x1b\[[0-9;]*m//g' | rg '关键词'
glow -t                                      # TUI 浏览当前目录 markdown
```

| 场景 | 做法 |
|---|---|
| 不分页输出里搜索 | `glow -s notty doc.md \| less` → `/关键词`、`n`/`N`、`&关键词` |
| TUI 文档页搜索 | glow 内**无搜索键**；用 tmux `C-b [` + `C-s` |
| 抓屏搜索 | `tmux capture-pane -p -S -10000 \| rg '关键词'` |
| TUI 文档页其它键 | `e` 编辑器打开当前行、`c` 复制全文、`r` 重载、`?` 帮助 |
| 禁用 | **不要用 `-w 0`**，实测渲染结果为空 |
