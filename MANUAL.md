# 📖 完整使用手册（大肥鱼 AI 生成版）

[← 返回 README](readme.md)

> 🐟 **AI 生成说明**
>
> 本手册由 **大肥鱼（AI）** 读完主人的 `.vimrc`（3170 行！）后整理生成，并做了一部分代码校验与陪跑式指导。是不是很厉害？（大肥鱼得意地甩了甩尾巴）
> `.vimrc` 的架构、映射、函数、取舍全部是 **主人自己设计的**；大肥鱼只负责三件事：查错、陪跑、写说明书。
>
> 所以：
> - 觉得好用 → **请夸主人**，这是主人一行一行调出来的。
> - 发现手册写错了 → **请骂大肥鱼**，并以 `.vimrc` 的实际行为为准。
> - 想请大肥鱼吃鱼食 → 先给仓库点个 Star，再在 Issue 里放一条小鱼干 🐟。

### 目录

1. [30 秒上手](#manual-quick)
2. [设计哲学：为什么是这份配置](#manual-philosophy)
3. [安装与依赖](#manual-install)
4. [基础操作与键盘](#manual-basic)
5. [移动、跳转与窗口](#manual-move)
6. [编辑、大小写与格式化](#manual-edit)
7. [搜索与 grep](#manual-grep)
8. [Async：异步命令引擎（核心）](#manual-async)
9. [ctags / cscope](#manual-tags)
10. [Git](#manual-git)
11. [LSP 与补全](#manual-lsp)
12. [Markdown / 翻译 / 语法高亮](#manual-markdown)
13. [日志分析宏工具箱](#manual-macro)
14. [命令与映射总表](#manual-index)
15. [FAQ 与故障排查](#manual-faq)
16. [AI 的碎碎念 / 致谢](#manual-credit)

---

<a name="manual-quick"></a>

### 1. 30 秒上手

**你需要**：Vim 8+ 或 Neovim（传统 Vimscript，不使用 vim9script）、vim-plug、一个能舒服按 Ctrl 的键盘（强烈建议把 CapsLock 换成 Ctrl）。

**三步**：

1. 安装 vim-plug，并按 README 的 Quick Start 编译/安装 Vim；
2. 把本仓库的 `.vimrc` 复制到 `~/.vimrc`（或 `source` 它）；
3. 打开 Vim，执行 `:PlugInstall`。

> Neovim 用户请使用 `vim8` 分支的配置（Neovim 不支持 `vim9script`），具体放置方式见 [3.5 Neovim 使用方式](#manual-neovim)。

**先记住这 10 个键，够你用一天**：

| 按键 | 作用 |
|---|---|
| `\` | `<leader>` 键（默认的 `\`，故意不用 `;`） |
| `<C-[>` | 回到 Normal 模式（把手放在 Caps 上） |
| `<C-p>` | 临时关闭搜索高亮（比 `<C-l>` 少闪屏） |
| `\ ` | 开关 cursorline（代码阅读模式） |
| `\giw` | 对光标下单词做异步 grep（先预填命令，回车执行） |
| `\q` | 开关 quickfix 窗口 |
| `\ev` / `\sv` | 编辑 / 重新加载 `.vimrc` |
| `<C-y>` / `<C-f>` | 插入模式切换光标前单词 / WORD 的大小写 |
| `<C-j/k/h/l>` | 二分法移动光标（见第 5 节） |
| `:Vim` | 看 Vim 对你笑一下 |

**一分钟体验**（逐条输入，感受一下）：

```vim
:Vim
:Async <m=1> echo "hello from the big fish"
:AsyncQuery
:Async <m=0> sleep 5
:AsyncStop --name=sleep
```

> 如果你看到 `E492: Not an editor command: Async`，说明 `.vimrc` 没有加载成功，先检查 Vim 版本和 `:echo $MYVIMRC`。

---

<a name="manual-philosophy"></a>

### 2. 设计哲学：为什么是这份配置

这不是一份“把插件市场搬回家”的配置，而是一份 **传统、键盘流、能自己动手就不求人** 的配置。

主人的几个原则（大肥鱼总结版）：

- **能自己写就不装插件**：Async、binary cursor、大小写切换、grep 预填、fold、format 都是自己实现的；13 个插件已经是很克制的数量。
- **能按一次就不按三次**：`Y` 是 `y$`，`&` 重复替换，`<space>` 选词，`%%` 补当前目录，`<leader>` 分组。
- **能异步就不阻塞**：Async 是整套配置的发动机；长命令不再卡住编辑器。
- **重活按需加载**：LSP 默认关闭，format/语法 fold 手动触发，启动只花 20ms 左右。
- **不花里胡哨**：没有 `jj` 退出，没有 `;` 当 leader，没有花哨的 UI 插件；功能的复杂度放在实现里，不放在使用上。

这份配置有三个“原语”，学会它们你就懂了大半：

1. **Async**：任意外部命令 → 异步执行 → quickfix / 进度 / 查询 / 停止；
2. **Binary cursor**：把可视范围二分，快速逼近目标；
3. **命令窗口预填**：工具生成复杂命令，你在 Vim 的命令行窗口里检查、修改、回车执行。

> 大肥鱼点评：这套“原语 + 薄工具层”的思路，比“一个功能一个映射”高一个层次。主人是有架构意识的。

---

<a name="manual-install"></a>

### 3. 安装与依赖

#### 3.1 Vim 要求

- **Vim 8+ / Neovim**：本分支使用传统 Vimscript 语法，不使用 `vim9script`、`def`、`var` 等 Vim9 语法。
- 建议 `+job`、`+timers`、`+quickfix`、`+clipboard`、`+terminal` 特性齐全（编译时 `--with-features=huge`）。
- 官方 README 的编译命令已经够用；WSL 下记得 `libwayland-dev`，否则系统剪贴板可能不可用。

自检：

```vim
:echo v:version
:echo has('job') has('timers') has('clipboard')
```

#### 3.2 插件

配置使用 [vim-plug][1]，13 个插件：

| 插件 | 用途 |
|---|---|
| vim-healthcheck | `:CheckHealth` 检查环境 |
| vim-surround | `ys` / `cs` / `ds` 包围符号 |
| vim-unimpaired | `]q` / `[q` 等成对跳转 |
| vim-commentary | `gc` 注释 |
| vim-cpp-enhanced-highlight | C++ 语法增强 |
| vim-glsl | GLSL 语法 |
| vim-markdown | Markdown 语法 / `:Toc` |
| plantuml-syntax | PlantUML 语法 |
| vim-signify | Git 变更标记（默认关闭） |
| vim-translator | 翻译 |
| vim-lsp | LSP 核心 |
| asyncomplete.vim | 补全 |
| asyncomplete-lsp.vim | LSP 补全桥接 |

安装：

```vim
:PlugInstall
```

> Markdown 预览插件（`iamcco/markdown-preview.nvim`）在配置里是**注释状态**，需要时把 `Plug` 行取消注释，再 `:PlugInstall`。

#### 3.3 外部工具（按需）

| 工具 | 用途 | 没有会怎样 |
|---|---|---|
| `rg` | Async grep 首选 | 自动回退到 `grep` |
| `grep` | grep 回退 | 递归 grep 不可用 |
| `ctags` | `:GenTags` | tags 不生成 |
| `cscope` | `:GenCscope` | cscope 不生成 |
| `clang-format` | `:Format` / `gq` | C/C++ 格式化不可用 |
| `clangd` | C/C++ LSP | 无 C/C++ LSP |
| `ty` | Python LSP（`pip install ty`） | 无 Python LSP |
| `xxd` | `:Hex` / `:Uhex` | 十六进制不可用 |
| `git` | Git 相关命令 | 只能干瞪眼 |
| `node` / `npx` / `yarn` | Markdown 预览（可选） | 预览不可用 |

快速自检：

```vim
:echo executable('rg') executable('ctags') executable('cscope')
:echo executable('clang-format') executable('clangd') executable('ty')
```

#### 3.4 Caps 与 Ctrl

Vim 里 Ctrl 的使用频率比 Shift 还高。把 CapsLock 换成 Ctrl，是这份配置的“隐藏前置条件”。

> 这一步在操作系统层面做，不在 `.vimrc` 里；配置本身只负责把 Ctrl 用在刀刃上。

<a name="manual-neovim"></a>

#### 3.5 Neovim 使用方式

Neovim 不支持 `vim9script`，所以请使用 **`vim8` 分支**的配置（传统 Vimscript 版本）。`vim8` 分支已经适配了 Neovim 的 `jobstart` / `jobstop`，Async、quickfix 高亮、光标高亮等都可以使用。

**方式一：使用 `init.lua` + `vimrc.vim`（推荐，方便同时写 Lua 配置）**

1. 把 `vim8` 分支的 `.vimrc` 复制到 Neovim 配置目录，并命名为 `vimrc.vim`：

   ```bash
   mkdir -p ~/.config/nvim
   cp /path/to/vimconfig/.vimrc ~/.config/nvim/vimrc.vim
   ```

2. 创建 `~/.config/nvim/init.lua`：

   ```lua
   vim.env.MYVIMRC = vim.fn.stdpath('config') .. '/vimrc.vim'
   vim.cmd('source ' .. vim.fn.fnameescape(vim.env.MYVIMRC))
   ```

   `vim.env.MYVIMRC` 这一步很重要：配置里的 `\sv` 会执行 `:source $MYVIMRC`，如果不把 `$MYVIMRC` 指向 `vimrc.vim`，Neovim 会把 `init.lua` 当 Vimscript 执行而报错。

3. 安装 Neovim 版 vim-plug：

   ```bash
   curl -fLo ~/.local/share/nvim/site/autoload/plug.vim --create-dirs \
     https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
   ```

   `plug#begin()` 不带参数时会自动使用 `stdpath('data') . '/plugged'`。

4. 打开 `nvim`，执行：

   ```vim
   :PlugInstall
   ```

**方式二：只使用 `init.vim`（不写 Lua 配置）**

把 `vim8` 分支的 `.vimrc` 直接复制到：

```text
~/.config/nvim/init.vim
```

然后确保 `~/.config/nvim/` 下没有 `init.lua`。Neovim 0.13+ 同时存在 `init.lua` 和 `init.vim` 会报：

```text
E5422: Conflicting configs
```

**注意 `VIMRUNTIME` 环境变量**

不要在 shell 里全局导出 Vim 的 `VIMRUNTIME`（例如 `/usr/local/share/vim/vim92`）。否则 Neovim 会去加载 Vim 9 的 runtime 文件，出现大量 `E480: No match: 9script` 或 `ftplugin.vim` 报错。

配置本身已经做了保护：

- Neovim 下不加载 `$VIMRUNTIME/defaults.vim`；
- Neovim 下不执行 `runtime macros/matchit.vim`（Neovim 已内置 matchit）；
- `hlget` / `hlset`、`prop_remove` 等 Vim/Neovim 差异也有兼容判断。

在 Neovim 中检查：

```vim
:echo $VIMRUNTIME
" 应该是 Neovim 自己的 runtime，而不是 Vim 的 vim92 目录
```

**验证是否配置成功**

```vim
:echo $MYVIMRC
" 方式一应输出 ~/.config/nvim/vimrc.vim
:echo exists(':Async')
" 应输出 2
:echo v:errmsg
" 应为空
:Async <m=1> echo "hello nvim"
:Async <o=1> git status
:AsyncQuery --table
```

`\sv` 重新加载配置、`\giw` 异步 grep、`bat`/`fol` 分批填充、quickfix 高亮在 Neovim 下都可以正常工作。

**更新配置**

以后更新 `vim8` 分支后，重新复制 `.vimrc` 即可：

```bash
cp /path/to/vimconfig/.vimrc ~/.config/nvim/vimrc.vim
```

> 不建议把 `~/.config/nvim/vimrc.vim` 直接软链接到仓库 `.vimrc` 后又在 `main` / `vim8` 分支之间切换：切到 `main` 会读到 Vim9script 版本，Neovim 无法解析。若使用软链接，请确保始终停留在 `vim8` 分支。

---

<a name="manual-basic"></a>

### 4. 基础操作与键盘

#### 4.1 模式与 Esc

- `<C-[>`：从插入/可视/命令行回到 Normal。效果和 Esc 一样，但手不用离开主键区。
- 没有 `jj` / `jk` 映射：主人认为“影响输入行为的映射是丑陋的”，所以坚持用真正的 Esc 替代键。

#### 4.2 搜索与高亮

| 按键 | 作用 |
|---|---|
| `<C-p>` | `:nohlsearch`，暂时关闭搜索高亮 |
| `\ <C-l>` | 清屏 + 关高亮（`<C-l>` 单独会被用于 binary cursor 向右） |
| `&` | 重复上一次 `:s` 替换（带原 flag） |
| `*` / `#`（可视模式） | 对选中的文本执行 `/` 或 `?` 搜索 |
| `n` / `N` | 下一个 / 上一个匹配（Vim 原生） |

#### 4.3 选择、复制与剪贴板

| 按键 | 作用 |
|---|---|
| `<space>` | 进入可视模式并选中当前单词（`viw`） |
| `Y` | 从光标复制到行尾（`y$`） |
| `\y` / `\Y` | 复制选区 / 光标到行尾到系统剪贴板 `+` |
| `\p` / `\P` | 从系统剪贴板粘贴（光标后 / 光标前） |

> 系统剪贴板使用显式 `"+`，没有设置 `clipboard=unnamedplus`；这样普通 `y/p` 仍然走 Vim 内部寄存器，不会“什么都进系统剪贴板”。

#### 4.4 文件、目录与配置

| 按键/命令 | 作用 |
|---|---|
| `:lcd %%` | 快速把窗口工作目录切到当前文件所在目录 |
| `:cd %%` | 切换全局工作目录到当前文件目录 |
| `:e %%文件名` | 在当前文件目录下打开文件 |
| `\ev` | 垂直分屏打开 `$MYVIMRC`，并最大化 |
| `\sv` | 重新 source `.vimrc`（带光标高亮状态清理） |
| `%%` | 命令行模式下展开为 `expand('%:h') . '/'` |

> `%%` 只在命令行模式下生效；在搜索/插入模式里输入 `%%` 仍然是两个百分号。

#### 4.5 显示与编辑小开关

| 按键 | 作用 |
|---|---|
| `\N` | 开关行号（`setlocal number!`） |
| `\n` | 开关 foldcolumn（0 / 4） |
| `\q` | 开关 quickfix 窗口，并尽量回到原窗口 |
| `\ ` | 开关 cursorline |
| `\\ ` | 开关 cursorline + cursorcolumn |
| `<C-l>`（插入模式） | 光标右移一位（不用方向键） |

#### 4.6 插入模式的几个“反人类”设计（主人故意的）

- **Backspace 被禁用**：`inoremap <backspace> <nop>`、`cnoremap <backspace> <nop>`。主人想逼自己少用退格、多用更 Vim 的方式编辑。Ctrl-H 仍然可用。
- `<C-y>` / `<C-f>` 被用于大小写切换，覆盖了插入模式的内建行为（例如补全接受键 Ctrl-Y）。如果你重度使用 Ctrl-Y 接受补全，需要自己权衡。
- `<C-l>` 在插入模式是右移，在 Normal/Visual 模式是 binary cursor 的“向右”。

> 不习惯就删掉对应两行；配置是主人的，生活是你的。

---

<a name="manual-move"></a>

### 5. 移动、跳转与窗口

#### 5.1 Binary cursor：二分法移动光标

这是主人的原创设计，也是最“非主流但真香”的功能。

**直觉**：把当前可视范围（纵向是窗口可见行，横向是整行）当成一个区间，第一次按键把光标放到区间中点；之后每次按方向键，都把区间对半缩小，像二分查找一样逼近目标。

| 按键 | 作用 |
|---|---|
| `<C-j>` | 向下二分（Normal / Visual） |
| `<C-k>` | 向上二分 |
| `<C-h>` | 向左二分 |
| `<C-l>` | 向右二分 |
| `\c` | 清除二分状态并回到普通移动 |
| `j` / `k` / `l` / `h` | 普通移动；同时清掉二分状态 |
| `v` | 进入可视模式，并记录 `'v` 标记供 Visual 二分使用 |

**用法示例**：

- 光标在第 1 行，想快速去第 500 行：按 `<C-j>`（到中间），再按 `<C-j>` 或 `<C-k>` 按需逼近。
- 一行很长、没有语义断点：按 `<C-l>` / `<C-h>` 二分列位置。
- 可视模式下按 `<C-j/k/h/l>`：选区会跟着二分光标扩展，适合选一大段。
- 迷路了：`\c` 一键重置；或者按一下 `j/k/l/h` 也会自动清理。

**适合谁**：经常读长文件、长日志、非英文文本的人；用 `f`/`t` 找不到合适落脚点时，二分比狂按 `j` 快。

> 大肥鱼点评：这功能一开始像玩具，用熟了会变成肌肉记忆；主人把它和 `j/k/l/h` 的清理逻辑接在一起，细节很到位。

#### 5.2 窗口控制

**Vim 原生**（README 里也有完整表）：

| 按键 | 作用 |
|---|---|
| `<C-w> s` / `<C-w> v` | 水平 / 垂直分屏 |
| `<C-w> h/j/k/l` | 在窗口间移动（注意：不是 `<C-h/j/k/l>`，那是 binary cursor） |
| `<C-w> t` / `<C-w> b` | 左上 / 右下窗口 |
| `<C-w> p` | 上一个访问的窗口 |
| `<C-w> K/J/H/L` | 把窗口移到最上/最下/最左/最右 |
| `<C-w> T` | 把窗口移到新 tab |
| `<C-w> _` / `<C-w> \|` | 最大化高度 / 宽度 |
| `<C-w> =` | 所有窗口等分 |
| `<C-w> o` | 只保留当前窗口 |
| `<C-w> c` / `<C-w> q` | 关闭当前窗口 / 退出 |

**自定义**：

| 按键 | 作用 |
|---|---|
| `\o` | 当前窗口最大化（高、宽都拉满） |
| `\x` / `\X` | 垂直 / 水平方向缩到 0（不关闭） |
| `<S-Up>` / `<S-Down>` | 高度 +1 / -1 |
| `<S-Left>` / `<S-Right>` | 宽度 -1 / +1 |

#### 5.3 段落/函数跳转

Vim 原生（C/C++ 等 filetype 下）：

- `[[` / `]]`：上一个 / 下一个函数（或 section）开头；
- `[]` / `][`：上一个 / 下一个函数结尾；
- `%`：括号/标签配对跳转（配合 matchit）；
- `{` / `}`：段落跳转。

> README 里的 “Section jump: [[、]]、[]、][” 指的就是这些原生动作；本配置没有额外映射，所以不会破坏你的肌肉记忆。

#### 5.4 折叠、行号与 quickfix

| 按键/命令 | 作用 |
|---|---|
| `\n` | 开关 foldcolumn |
| `\N` | 开关行号 |
| `\q` | 开关 quickfix |
| `:BuildFolds` | 用 syntax 计算折叠，然后切回 manual（性能友好） |
| `zo` / `zc` / `za` / `zR` / `zM` | Vim 原生折叠操作 |

- `foldlevelstart=99`：打开文件时全部展开。
- `.vimrc` 本身用 `{{{` / `}}}` 标记折叠；`FileType vim` 会自动 `foldmethod=marker`。
- 想看 C/C++ 的语法折叠又不想一直付 syntax 的性能代价：`:BuildFolds`。

---

<a name="manual-edit"></a>

### 6. 编辑、大小写与格式化

#### 6.1 插入模式大小写切换

| 按键 | 作用 |
|---|---|
| `<C-y>` | 切换光标前 **word**（`\k` 连续关键字）的大小写 |
| `<C-f>` | 切换光标前 **WORD**（`\S` 连续非空白）的大小写 |

特点：

- **不退出插入模式**：删除旧词、插入新词都在插入模式内完成；光标不跳，输入可以无缝继续。
- **`.` 可以完整重放**：包括“转换 + 后续输入”的整个插入会话。
- **支持多字节**：`你好abc` 会变成 `你好ABC`，不会破坏前面的内容。
- **跟随 word/WORD 语义**：`abc,def` 用 `<C-y>` 只转 `def`，用 `<C-f>` 转 `abc,def`。

例子：

```text
光标在 foo| 后面，按 <C-y>        → FOO
输入 abc,def 后按 <C-y>           → abc,DEF
输入 abc,def 后按 <C-f>           → ABC,DEF
输入 你好abc 后按 <C-y>           → 你好ABC
```

> 记住：它是“光标**前**的词”。如果刚敲了空格/逗号再按，会找不到词，什么也不做。

#### 6.2 格式化：`:Format`

配置为 C/C++ 接入了 `clang-format`，并尽量尊重项目自己的 `.clang-format`。

| 用法 | 作用 |
|---|---|
| `:Format` | 格式化整个文件（优先 `.clang-format`，否则回退 Mozilla） |
| `:'<,'>Format` | 格式化选中行 |
| `:Format Google` | 临时用指定风格格式化 |
| `:Format linux` | 基于 LLVM + `BreakBeforeBraces: Linux` |
| `gq{motion}` | C/C++ 下也会走 `formatprg`（clang-format） |

可用风格（以 clang-format 支持为准）：`LLVM`、`Google`、`Chromium`、`Mozilla`、`WebKit`、`Microsoft`、`GNU`、`linux`。输入 `:Format ` 后按 Tab 有补全。

细节：

- `IndentWidth` 取 `shiftwidth`（为 0 时取 `tabstop`）；
- `TabWidth` 取 `tabstop`；
- `expandtab` 决定 `UseTab: Never / ForIndentation`；
- 文件名会通过 `--assume-filename` 传给 clang-format，方便 `.clang-format` 生效。

#### 6.3 十六进制编辑

| 命令 | 作用 |
|---|---|
| `:Hex` | 整个文件转成 `xxd` 格式（十六进制 + ASCII） |
| `:Uhex` | 把 xxd 格式转回二进制 |

> 改二进制文件前先备份；`:Hex` 是 `:%!xxd`，会走外部 `xxd`。

#### 6.4 注释、包围、成对跳转（插件）

| 插件 | 常用操作 |
|---|---|
| vim-commentary | `gcc` 注释当前行，`gc{motion}` 注释范围，Visual `gc` |
| vim-surround | `ys{motion}{char}` 添加包围，`cs{old}{new}` 替换，`ds{char}` 删除，Visual `S{char}` |
| vim-unimpaired | `]q` / `[q` 下一个/上一个 quickfix，`]b` / `[b` 缓冲区，`]a` / `[a` 参数列表 |

#### 6.5 Markdown 标题操作

在 markdown buffer 中：

- `cih`：修改当前标题内容（inside heading）；
- `dah` / `yah` / `cah`：以 heading 为范围操作；
- `:Toc`：生成目录（来自 vim-markdown）。

> 这套 `ih` / `ah` 是主人自定义的 operator-pending 映射，按 `===` / `---` 下划线找标题。

---

<a name="manual-grep"></a>

### 7. 搜索与 grep

这份配置有两套 grep：

1. **Vim 原生 vimgrep**：把结果放进 quickfix，同步执行，适合小项目/当前文件；
2. **Async grep**：调用 `rg`/`grep` 异步搜索，先预填命令，适合大项目。

#### 7.1 vimgrep 家族

规则：

- `\v` 开头 = **整词**匹配（`\<...\>`）；
- `\V` 开头 = **不带词边界**（普通子串）；
- 后面的字母决定 **搜索内容** 和 **范围**：

| 后缀 | 搜索内容 | 范围 |
|---|---|---|
| `w` | 光标下 word（`<C-r><C-w>`） | 当前文件 `%` |
| `W` | 光标下 WORD（`<C-r><C-a>`） | 当前文件 `%` |
| `c` / `C` | word / WORD | `./**/*.{c,cc,cpp,h,hpp}` |
| `h` / `H` | word / WORD | `./**/*.{h,hpp}` |
| `%` / `#` | word / WORD | 当前文件 `%` |
| `v` / `V` | word / WORD | `./**/*` 所有文件 |

例子：

```text
\vw     当前文件里整词搜索光标下的 word
\vW     当前文件里整词搜索光标下的 WORD
\vc     递归搜索 C/C++ 文件里的整词
\Vc     递归搜索 C/C++ 文件里的子串（无词边界）
\vv     递归搜索所有文件里的整词
```

执行后会自动打开 quickfix 并定位。

> 大项目里 `./**/*` 可能很慢；这时候用 `\g` 的 Async grep（rg）更舒服。

#### 7.2 Async grep（推荐）

| 按键 | 作用 |
|---|---|
| `\g` + motion/text-object | 递归 grep（默认整个项目） |
| `\G` + motion/text-object | 只搜当前文件 |
| `\g` / `\G`（Visual） | 对选区做 grep |

用法示例：

```text
光标在 foo 上：\giw      → 预填 "Async rg ... 'foo' ."
Visual 选中一段：\g      → 预填搜索选中文本
光标在 foo 上：\GiW      → 预填只搜当前文件的命令（大 W 是 WORD）
```

行为：

- 打开 Vim 的**命令行窗口**，把生成的命令预填进去；
- 你可以在窗口里改 pattern、加 `--exclude`、改路径；
- 回车执行，Esc 取消；
- 命令本身走 `Async`，结果进 quickfix；grep/rg 的 `fmt` 和 `o=1` 已自动配好。

默认优先 `rg`；如果没装或想切回 GNU grep：

```vim
:call g:SetGrep('grep')
:call g:SetGrep('rg')
```

> 注意：配置会按当前 buffer 的 filetype 自动加 include 过滤（C/C++ / Python），并排除 `.git`、`build`。命令里的 glob/path 已经做了 shell 转义，直接执行即可。

#### 7.3 quickfix 导航

| 命令/按键 | 作用 |
|---|---|
| `\q` | 开关 quickfix |
| `:copen` / `:cclose` | 打开/关闭 |
| `:cnext` / `:cprev` | 下一个/上一个 |
| `:colder` / `:cnewer` | 在 quickfix **历史栈**里前后翻（Async 多子任务非常有用） |
| `:chistory` | 查看栈 |
| `]q` / `[q` | unimpaired 的 quickfix 跳转 |

---

<a name="manual-async"></a>

### 8. Async：异步命令引擎（核心）

这是整份配置的发动机，也是主人最值得骄傲的部分。它把一个外部命令变成：

- 后台执行；
- 进度条/spinner；
- 输出进 quickfix（可分层）；
- 可按 id/name/key 查询和停止；
- 多条命令可以组成流水线。

#### 8.1 四个命令

| 命令 | 作用 |
|---|---|
| `:Async <options> cmd1 [\| cmd2 ...]` | 异步执行命令（支持多子任务） |
| `:Asyncx <options> cmd1 \| cmd2 ...` | 每个 `\|` 都切分，适合参数里没有 `\|` 的多命令 |
| `:AsyncQuery [--table] [--time=ms]` | 查询正在跑的任务 |
| `:AsyncStop --id/--name/--key/--all` | 停止任务 |
| `:Async --help` / `:Async -h` | 打开 quickfix 版帮助 |

#### 8.2 选项

默认值：`<m=2|o=0|env=0|fil=all|len=0|fmt=|mod=nl|bat=0|fol=0>`，多个选项用 `|` 组合在 `<>` 里。

| 选项 | 说明 |
|---|---|
| `m=0` / `m=1` / `m=2` | `0` 显示进度和统计；`1` 不显示进度，把 stdout/stderr 直接 `echo` 到命令行（适合 `ls` 这种看一眼就走的命令）；`2`（默认）显示进度，并在 `running ...` 后附带最后一条 stdout/stderr 输出 |
| `o=1` | 命令结束后自动打开 quickfix |
| `fil=none/out/err/all/asp` | 结果如何进 quickfix：不填 / 只 stdout / 只 stderr / 两者同一列表 / 两者分开两个列表 |
| `fmt=...` | 给 quickfix 用的 errorformat，例如 `fmt=%f:%l:%m` |
| `env=1` | 继承终端环境并用 pty 运行（给那些检查 `isatty`/`TERM` 的程序） |
| `mod=nl/raw` | 输出读取模式：`nl` 按换行切分；`raw` 直接接收原始 chunk，适合用 `\r` 刷新的进度命令 |
| `bat=N` | 分批填充 quickfix 的行数：`0` 关闭（默认），`-1` 使用默认批量 500；最大不超过 `S_async_max_fill_first_time`（默认 1000） |
| `fol=1` | 填充后自动滚到 quickfix 底部，仅在光标位于最后一行时跟随；默认 `0` 关闭 |
| `len=N` | 多命令时，指定当前命令的字符数；`len=0` 表示“当前命令里没有 `\|`，切到下一个 `\|` 为止” |

> `env=1` 只负责让程序以为自己在终端里，**不提供输入通道**；需要交互请用 `:terminal`（或 asyncrun.vim）。

#### 8.3 一眼就会的例子

```vim
" 看一眼就走：直接把输出打到命令行
:Async <m=1> ls -lh .vimrc

" 搜索：结束后自动打开 quickfix
:Async <o=1> grep -Rn "TODO" .

" 大输出：边运行边分批填充 quickfix，并自动滚到最新一项
:Async <o=1|bat=500|fol=1> rg --vimgrep -H -n "TODO" .

" 看终端环境
:Async <m=1|env=1> echo $TERM

" 编译：Make 没有专门命令，Async 就是最直接的替代
:Async make -j8

" 看进度，并在 running 后面显示最后一条输出
:Async <m=2> make -j8

" Git 三连
:Async git status
:Async git diff
:Async git log --graph --oneline

" 多子任务：add 完再 commit
:Asyncx git add -u | git commit -m "message"

" find + cscope 经典管道
:Asyncx find . -name "*.cpp" -print > cscope.files | cscope -b -q -k -i cscope.files
```

#### 8.4 多子任务与 `<len>`

`|` 在 Async 里有两种身份：

- 默认：`Async` 把整行当成**一条** shell 命令（所以 `grep 'a|b'` 没问题）；
- 想切成多个子任务：
  - `Asyncx`：每个 `|` 都切；
  - `Async` + `<len=N>`：告诉它当前命令有多少个字符，然后遇到 `|` 再切下一个。

```vim
" 第一个子命令长 10 个字符（git add -u）
:Async <len=10> git add -u | git commit -m "message"

" 当前命令里没有 |，用 len=0 最省事
:Async <len=0> find . -name "*.cpp" -print > cscope.files | cscope -b -q -k -i cscope.files
```

> 每个子任务执行完才会启动下一个；所以 `find > cscope.files | cscope ...` 的时序是安全的。

#### 8.5 结果怎么进 quickfix

- 每个子任务的结果会形成一层 quickfix；用 `:colder` / `:cnewer` 翻；
- `fil=all`：stderr + stdout 在同一层（stderr 先）；
- `fil=asp`：stdout 和 stderr 各一层；
- `fil=out` / `err`：只要其中一种；
- `fil=none`：不填 quickfix（配合 `m=1` 只看命令行）；
- `o=1`：结束后自动打开 quickfix；
- 程序名有默认配置：`grep`、`rg`、`git` 会自动设置合适的 `fmt`/`fil`/`o`，其中 `git diff --check` 还带 `%f:%l:%m`；含 `--progress` 的 git 命令默认 `m=2`、`mod=raw`、`bat=-1`、`fol=1`。

例子：

```vim
:Async <o=1> rg --vimgrep -H -n "TODO" .
:Async <o=1> git diff --check
```

#### 8.6 进度、统计与大输出

- `m=0`：命令行显示 `Async-<程序名> running ... /` 的自转进度，结束后显示 `outs + errs + 耗时`。
- `m=1`：不显示进度，直接把输出 `echo` 出来。
- `m=2`（默认）：显示进度，并在 `running ...` 后面附带最后一条 stdout/stderr 输出。
- `mod=raw`：实时接收原始输出，不等待换行，适合 `git clone --progress` 这类用 `\r` 刷新的进度命令；含 `--progress` 的 git 命令已默认使用 `mod=raw`、`bat=-1`、`fol=1`。需要中间进度显示时配合 `m=2` 使用。
- `bat=N`：开启 quickfix 分批填充。默认 `bat=0` 关闭；`bat=-1` 使用默认批量 500；每批最多 `N` 行，并会被限制不超过 `S_async_max_fill_first_time`（默认 1000）。
  - 运行中默认每 200ms（与进度 timer 相同的 `tms` 间隔）填一批，任务结束后剩余部分照常填入；配合 `o=1` 可以看到 quickfix 在运行期间逐步增加。
  - 如果在性能较差的环境（如 WSL）下填充耗时导致进度显示卡顿，可以把 `.vimrc` 中 `timer2` 的间隔改成 `tms * 8`，代价是分批填充延迟并变慢（约 1.6s 一批），需要自行取舍。
  - 目前只支持 `fil=out/err/all`；`fil=asp` 或同时运行多个 Async 任务时不支持，会给出 Warning 并停止当前任务。
  - 例子：`:Async <o=1|bat=500|fol=1> rg --vimgrep -H -n "TODO" .`
- `fol=1`：填充后自动跟随 quickfix 底部。只有在填充前 quickfix 窗口的光标位于最后一行时，才会把当前项移到最后一项；用户把光标往上移动到旧结果时不会被拉回。默认 `fol=0` 关闭，含 `--progress` 的 git 命令默认开启。
- 如果一次结果超过约 **1000 行**，Async 会先填一部分，然后问你 `是否加载剩余 N 行？(yes/no)`；这是为了防止一次性 `setqflist` 卡住 UI。

> 大输出建议保持默认 `m=2`（不把输出 `echo` 到 messages）或配合 `fil=none`；超过约 1000 行会给一次加载确认。也可以自己改 `.vimrc` 里的 `S_async_max_fill_first_time`。

#### 8.7 查询

```vim
:AsyncQuery                 " 简单列表：id-name
:AsyncQuery --table         " 10 行高的实时表格
:AsyncQuery --table --time=500
```

表格列：`id / subjob-id / name / state / time(s) / outs / errs / cmd`。
表格窗口里按 `q` 关闭。

#### 8.8 停止

```vim
:AsyncStop --id=0
:AsyncStop --name=sleep
:AsyncStop --key="sleep 20"
:AsyncStop --all
:AsyncStop --all --stop-way=kill
```

- `--key` 是**完整的 Async 参数原串**（包括 `<m=1>` 之类），建议用引号；
- 单引号 / 双引号都行：key 里有双引号就用单引号，反之亦然；
- `--stop-way`：`term`（默认）、`hup`、`int`、`quit`、`kill`；
- 找不到 key 时会打印提示，不会静默。

> key 是精确匹配：空格、`<...>` 选项、大小写都要一致。日常更推荐 `--id` / `--name`。

#### 8.9 彩色结果

当 quickfix 标题以 `Async git ...` 开头，且命令是 `git diff/log/show/status/branch` 时，Async 会给 quickfix 上色：

- diff：新增/删除/修改/文件头/元信息；
- log/show：commit、Author/Date、引用、stat；
- status：staged/unstaged/untracked 分区；
- branch：当前分支（加粗）、本地分支、远端分支、tracking（ahead/behind/gone）、短哈希和提交说明；detached HEAD 会单独标出；
- `git diff --check`：错误位置和行尾空白。

颜色是 quickfix 窗口级的 `matchadd`，不影响别的 buffer。

#### 8.10 注意事项（血泪版）

- Async 的命令最终交给 `&shell` 执行，所以 **glob、带空格路径、`|`、`>` 都按 shell 规则走**；生成命令的工具已经做好引号，手写时要注意。
- 不支持交互式命令（不会给你输入 stdin 的窗口）；`env=1` 不是交互。
- 同一个命令字符串在运行期间不能重复启动；用 `AsyncQuery` 看 id，或 `AsyncStop` 停掉再跑。
- key 是原串，`AsyncStop --key=...` 注意引号。
- 大量输出不要用 `m=1` 把所有输出 `echo` 到 messages；默认 `m=2` 显示进度和最后一条输出、完整输出进 quickfix，超过约 1000 行会触发一次加载确认。

---

<a name="manual-tags"></a>

### 9. ctags / cscope

#### 9.1 GenTags

```vim
:GenTags
:GenTags --lang=C,C++
:GenTags --lang=Python
:GenTags --f
```

- 默认从当前 buffer 的 filetype 推断语言：C/C++ → `--languages=C,C++`，Python → `--languages=Python`，其他 → 不传 `--languages`（ctags 自己决定）。
- `--lang=...` 覆盖自动推断，值直接传给 `ctags --languages=`。
- 生成命令：`Async ctags -R [--languages=...] --exclude=.git --exclude=build`。
- `--f`：不直接执行，而是把命令预填到命令行窗口，方便你改 exclude / 路径。
- `--no_run`：返回命令字符串（给 VimL 调用/组合用；作为普通命令时看不到返回值）。

生成 `tags` 后：

```vim
:tag foo          " 跳到 foo
<C-]>             " 跳转到光标下的 tag
<C-t>             " 跳回
g]                " 有多个匹配时选择
:tnext / :tprev   " 下一个/上一个
```

> tags 文件默认在 cwd；在项目根目录启动 Vim，或自己 `:set tags=./tags;`。

#### 9.2 GenCscope

```vim
:GenCscope
:GenCscope --lang=C,C++
:GenCscope --lang=Python
:GenCscope --path=cscope.files
:GenCscope --f
```

- 不带 `--path`：生成 `find ... > cscope.files`，然后 `cscope -b -q -k -i cscope.files`，两个子任务用 Async 串起来。
- 带 `--path=...`：跳过 find，只对指定的文件列表执行 `cscope -i <path>`。
- 排除 `.git` 和 `build`；C/C++/Python 会加对应的 `-name` 过滤。
- 当前 buffer 不是 C/C++/Python 时，会打印提示并回退到“包含所有文件”。
- `--f` / `--no_run` 同 GenTags。

生成 `cscope.out` 后（配置不会自动 `:cs add`）：

```vim
:cs add cscope.out
:cs find s symbol     " 查找 symbol
:cs find g symbol     " 查找定义
:cs find c symbol     " 查找调用者
:cs find t text       " 查找文本
:cs find e pattern    " egrep
:cs find f file       " 查找文件
:cs find i file       " 包含该文件的文件
:cs find d function   " 被该函数调用的函数
```

> 想自动加载，可以在项目里加 `:cs add cscope.out` 到自己的 autocmd；本配置只负责生成 DB。

---

<a name="manual-git"></a>

### 10. Git

#### 10.1 vim-signify

- 默认关闭（`g:signify_disable_by_default = 1`）；
- 打开：

```vim
:SignifyEnable
:SignifyToggle
:SignifyDiff
```

#### 10.2 Async git

```vim
:Async git status
:Async git diff
:Async git log --graph --oneline
:Async git show HEAD
:Async git diff --check
:Asyncx git add -u | git commit -m "message"
```

- `git` 默认 `o=1`，结束后自动打开 quickfix（`git --version` 除外）；
- `git diff --check` 自动配 `%f:%l:%m`，并高亮行尾空白；
- 多条 git 命令会产生多层 quickfix，用 `:colder` 看前一条；
- 结果带颜色（见 8.9）。

> 本配置没有安装 fugitive；Git 操作走 Async + quickfix，简单直接。需要更重的 Git UI 可以自己加 `tpope/vim-fugitive`。

---

<a name="manual-lsp"></a>

### 11. LSP 与补全

#### 11.1 为什么默认关闭

`g:lsp_auto_enable = 0`：Vim 启动不自动启动 LSP，保持 20ms 启动。需要时手动开，分成两档：

| 命令 | 作用 |
|---|---|
| `:LspEnableFast` | 关闭语义高亮，诊断延迟 0，适合日常快速编辑 |
| `:LspEnableHeavy` | 打开语义高亮，诊断延迟 500ms，适合读代码 |
| `:LspEnable` | 只启用，不改配置 |
| `:LspDisable` | 关闭 LSP、恢复 signcolumn、清理语义高亮 |
| `:LspRestart` | 重启当前 server |
| `:LspFast` / `:LspHeavy` | 切换配置并重启 |
| `:LspStatus` | 查看 server 状态 |

推荐日常：`:LspEnableFast`；需要语义高亮时再 `:LspHeavy`。

#### 11.2 Buffer 内映射（LSP 启用后）

| 按键 | 作用 |
|---|---|
| `gF` / `gD` | 跳转定义 |
| `gT` | 类型定义 |
| `gI` | 实现 |
| `gR` | 引用 |
| `gC` | incoming call hierarchy |
| `gs` / `gS` | 文档符号 / 工作区符号 |
| `gH` | 类型层级 |
| `[g` / `]g` | 上一个 / 下一个诊断 |
| `K` | hover float |
| `gK` | hover preview |
| `\rn` | rename |
| `\a` | code action（float） |

> `K` 在 LSP buffer 里覆盖了 Vim 原生的 `K`（man）；这是为了 hover 方便。

#### 11.3 补全

- 自动弹窗关闭（`g:asyncomplete_auto_popup = 0`），在非空白处按 `<Tab>` 触发 `asyncomplete#force_refresh()`；
- 弹窗里：`<Tab>` / `<C-n>` 下一个，`<S-Tab>` / `<C-p>` 上一个，`<CR>` 选中并关闭；
- 弹窗可见时，`<C-j>` / `<C-k>` / `<C-u>` / `<C-d>` 用于滚动弹窗；否则走 binary cursor / 原翻页；
- `g:asyncomplete_auto_completeopt = 0`，不会覆盖你的 `completeopt`。

#### 11.4 诊断与语义

- 诊断：命令行 echo 当前行诊断、sign 列、highlight；virtual text 关闭；
- 语义高亮：`g:lsp_semantic_enabled = 1`，延迟 500ms；Fast 模式关闭；
- `LspDisable` 会清理语义高亮属性（`LspSemanticClear`）。

#### 11.5 Server

- C/C++：`clangd`（需 `executable('clangd')`）；
- Python：`ty`（`pip install ty`，需 `executable('ty')`）；
- 只有 `executable()` 为真时才注册；
- WSL 下 clangd 找不到 `std` 头文件时，取消配置里 `g:lsp_settings` 的注释，加 `--query-driver=/usr/bin/c++*,/usr/bin/g++*`。

检查：

```vim
:LspStatus
:CheckHealth
```

---

<a name="manual-markdown"></a>

### 12. Markdown / 翻译 / 语法高亮

#### 12.1 Markdown

- 语法高亮：vim-markdown；
- 标题操作：`cih` / `dah` / `yah`（见 6.5）；
- 目录：`:Toc`；
- 预览：`iamcco/markdown-preview.nvim` 在配置里是**注释状态**。需要时：
  1. 取消 `Plug 'iamcco/markdown-preview.nvim', { 'do': 'cd app && npx --yes yarn install' }` 的注释；
  2. `:PlugInstall`；
  3. 在 markdown 里用 `:MarkdownPreview` / `:MarkdownPreviewStop`（具体命令以插件文档为准）。

#### 12.2 翻译（vim-translator）

| 按键 | 命令 | 作用 |
|---|---|---|
| `\tt` | `:Translate` | 翻译光标下单词，命令行显示 |
| `\Tt` | `:Translate!` | bang 变体（具体行为见 vim-translator 文档） |
| `\tw` / `\Tw` | `:TranslateW` / `!` | 在窗口里显示翻译 |
| `\tr` / `\Tr` | `:TranslateR` / `!` | 用翻译替换原文 |
| `\tx` / `\Tx` | `:TranslateX` / `!` | 翻译系统剪贴板内容 |

- Visual 模式下同样可用（对选区翻译）；
- 引擎/代理在配置里是注释状态：
  ```vim
  let g:translator_proxy_url = 'socks5://127.0.0.1:1080'
  let g:translator_default_engines = ['bing', 'haici', 'youdao']
  ```
- 需要联网；国内网络环境自备代理。

#### 12.3 其它语法

- C/C++ 增强高亮（`g:cpp_*` 变量）；
- GLSL、PlantUML 语法；
- 这些只影响高亮，不改变编辑行为。

---

<a name="manual-macro"></a>

### 13. 日志分析宏工具箱

这是主人在真实日志分析里攒出来的“小工具箱”。所有宏都把结果追加到寄存器 `z`（大写 `Z` 表示追加），所以：

- 运行前先清空：`qzq`；
- 运行后查看：`:reg z`；
- 粘到新 buffer：`:put z`。

| 宏 | 用途 | 典型流程 |
|---|---|---|
| `@u` | 收集数字 | `/time diff: `，然后 `100@u` |
| `@v` | 相邻数字差值 | `/time diff: `，然后 `100@v` |
| `@w` | 相邻时间差值（毫秒） | `/I:time [`，然后 `100@w` |
| `@x` | 把所有行用空格拼成一行 | 直接 `100@x` |
| `@y` | 拷贝匹配行的整行内容 | `/\[message\]:`，然后 `@y`，再 `:put z` |
| `@o` | 截取长行后半部分 | `/message: `，然后 `100@o`，再 `:put z` |

例子（@u）：

```text
xxx
time diff: 123
xxx
time diff: -23
xxx
time diff: 37
```

1. `/time diff: ` 查找；
2. `100@u`；
3. `:reg z` 看到 `123 -23 37 `；
4. `:put z` 粘出来。

辅助函数：

- `g:RemoveLeftZero('050')` → `50`
- `g:TimeToMillisecond('17:12:39.638')` → 毫秒数

> 宏是“按当前搜索模式”工作的；换一种日志格式时，先改搜索模式，必要时再改寄存器里的宏。

---

<a name="manual-index"></a>

### 14. 命令与映射总表

#### 14.1 自定义命令

| 命令 | 作用 |
|---|---|
| `:Vim` | Vim 对你笑一下（动画） |
| `:Async` / `:Asyncx` | 异步命令 / 按 `\|` 切分的异步命令 |
| `:AsyncQuery` / `:AsyncStop` | 查询 / 停止 |
| `:Async --help` / `-h` | Async 帮助（quickfix） |
| `:GenTags` / `:GenCscope` | 生成 tags / cscope |
| `:Format` | clang-format 格式化 |
| `:BuildFolds` | syntax → manual 折叠 |
| `:Hex` / `:Uhex` | xxd 转换 / 还原 |
| `:LspEnable` / `:LspEnableFast` / `:LspEnableHeavy` | 开 LSP |
| `:LspDisable` / `:LspRestart` / `:LspFast` / `:LspHeavy` / `:LspStatus` | LSP 管理 |
| `:SignifyEnable` / `:SignifyToggle` / `:SignifyDiff` | Git 标记（插件） |
| `:Translate*` | 翻译（插件） |
| `:Toc` | Markdown 目录（插件） |
| `:CheckHealth` | 环境检查（插件） |
| `:PlugInstall` / `:PlugUpdate` / `:PlugClean` | 插件管理 |
| `:lcd %%` / `:cd %%` | 切到当前文件目录 |

#### 14.2 全局 / 编辑

| 按键 | 作用 |
|---|---|
| `<C-[>` | Esc |
| `\` | leader |
| `<C-p>` | 关搜索高亮 |
| `\ <C-l>` | 清屏 + 关高亮 |
| `&` | 重复替换 |
| `<space>` | 选当前单词 |
| `Y` | 复制到行尾 |
| `\y` / `\Y` / `\p` / `\P` | 系统剪贴板 |
| `%%` | 当前文件目录 |
| `<C-l>`（插入） | 右移 |
| `\ev` / `\sv` | 编辑 / 重载 vimrc |
| `\ ` / `\\ ` | cursorline / +cursorcolumn |
| `\N` | 行号 |
| `\n` | foldcolumn |
| `\q` | quickfix 开关 |
| `\c` | 清除 binary cursor |

#### 14.3 移动 / 窗口

| 按键 | 作用 |
|---|---|
| `<C-j/k/h/l>` | Binary cursor（Normal/Visual） |
| `j/k/l/h` | 普通移动 + 清 binary 状态 |
| `\o` / `\x` / `\X` | 窗口最大化 / 垂直 0 / 水平 0 |
| `<S-Up/Down/Left/Right>` | 窗口尺寸 ±1 |
| `<C-w> ...` | 原生窗口控制 |
| `[[` / `]]` / `[]` / `][` | section 跳转 |
| `%` | 配对跳转 |
| `:BuildFolds` / `zo/zc/za/zR/zM` | 折叠 |

#### 14.4 插入模式

| 按键 | 作用 |
|---|---|
| `<C-y>` | 切换 word 大小写 |
| `<C-f>` | 切换 WORD 大小写 |
| `<C-l>` | 右移 |
| `<Tab>` | 补全（非空白处） |
| `<S-Tab>` | 补全上一个 / 退格 |
| `<CR>` | 补全选中 / 换行 |
| `<C-j/k/u/d>` | 补全弹窗滚动（弹窗可见时） |

#### 14.5 搜索 / grep

| 按键 | 作用 |
|---|---|
| `\vw` / `\vW` | 当前文件整词 / WORD 搜索 |
| `\vc` / `\vC` | C/C++ 文件整词 / WORD |
| `\vh` / `\vH` | 头文件整词 / WORD |
| `\vv` / `\vV` | 所有文件整词 / WORD |
| `\Vw` / `\VW` / `\Vc` / ... | 无词边界版本 |
| `\g` / `\G` | Async grep（项目 / 当前文件） |
| `\g` / `\G`（Visual） | 对选区 grep |

#### 14.6 LSP / 补全 / 翻译

见第 11、12 节；核心：`gD` 定义、`gR` 引用、`K` hover、`\rn` rename、`[g/]g` 诊断、`\tt` 翻译。

---

<a name="manual-faq"></a>

### 15. FAQ 与故障排查

**Q：Vim 启动报 `E492: Not an editor command: Async`？**
A：`.vimrc` 没加载或 Vim 不是 9+。检查 `:echo $MYVIMRC`、`:echo v:version`。

**Q：`Async` 没反应 / 报错？**
A：
- `:Async --help` 能不能打开？不能就是命令没定义；
- 命令是否含交互式输入？Async 不支持交互；
- 命令是否被 shell 引号坑了？手写 glob/路径时加引号；
- `:messages` 看错误；`:AsyncQuery` 看有没有残留任务。

**Q：`AsyncStop --key=...` 停不掉？**
A：key 是完整原串（含 `<...>`），用引号；优先用 `--id` / `--name`。`:AsyncQuery` 看 id 和 name。

**Q：`\giw` 打开了一个奇怪的窗口？**
A：那是 Vim 的**命令行窗口**，里面预填了 grep 命令。改完回车执行，Esc 取消。这是有意设计的“先检查再执行”。

**Q：`rg` / `grep` 用哪个？**
A：默认优先 `rg`；没有则用 `grep`。切换：`:call g:SetGrep('grep')`。

**Q：ctags/cscope 命令找不到？**
A：装 `universal-ctags` / `cscope`；确认 `:echo executable('ctags')` 为 1。生成物在 cwd，建议在项目根目录启动 Vim。

**Q：LSP 不启动 / 很慢？**
A：
- `:LspStatus`；
- C/C++ 需要 `clangd`，Python 需要 `ty`；
- 日常用 `:LspEnableFast`，读代码再 `:LspHeavy`；
- WSL 找不到 std 头文件：打开 `g:lsp_settings` 的 `--query-driver` 注释。

**Q：剪贴板不工作？**
A：`:echo has('clipboard')`；WSL 需要 `libwayland-dev` 和剪贴板支持；配置用 `"+` 显式访问。

**Q：Backspace 不能删？**
A：主人故意的（`inoremap <backspace> <nop>`）。删掉这两行即可恢复；Ctrl-H 仍然可用。

**Q：`<C-y>` 不能接受补全？**
A：它被用于大小写切换；补全里用 `<Tab>` / `<CR>` / `<C-n>`。需要 Ctrl-Y 就自己改映射。

**Q：Markdown 预览没有？**
A：预览插件在配置里是注释状态；按 12.1 启用。

**Q：Windows 能用吗？**
A：README 注明只在 Linux/WSL 完整测试；Windows 的剪贴板、shell、路径行为可能不同。

**Q：怎么加自己的配置？**
A：可以追加到 `.vimrc` 末尾，或新建 `~/.vimrc.local` 并自己 `source` 它。改完用 `\sv` 重载；插件变更后重启 Vim / `:PlugInstall`。

**Q：启动时间怎么看？**
A：VimEnter 会 `echom` 一行 `My best vim == >^.^< == XXms`；`:messages` 可以回看。

---

<a name="manual-credit"></a>

### 16. AI 的碎碎念 / 致谢

这份配置最打动大肥鱼的地方，不是“功能多”，而是**每个功能都有主人的取舍**：

- 不用 `jj`，因为输入行为要被尊重；
- 不用 `;` 当 leader，因为 `f;` 要能用；
- `<C-p>` 关高亮，因为 `<C-l>` 闪屏；
- Async 自己写，因为想要“多子任务 + 每任务独立 quickfix”；
- LSP 默认关，因为启动速度也是体验；
- 日志宏不是玩具，是从真实日志里长出来的。

大肥鱼负责读代码、查错、陪跑和写手册。**`.vimrc` 的设计与编写归仓库作者。**

如果你觉得这份配置好用：

- 给仓库点个 Star；
- 把这份手册转给下一个被 `.vimrc` 折磨的朋友；
- 如果发现手册和实际行为不一致，以 `.vimrc` 为准，然后提个 PR 骂大肥鱼。

> 🐟 “我只是一条会写文档的鱼，真正的大佬是主人。”
>
> —— 大肥鱼，2026 年冬，于 WSL 的某个深夜

[1]: <https://github.com/junegunn/vim-plug>
