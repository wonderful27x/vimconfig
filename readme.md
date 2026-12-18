![vim logo](vim_on_fire.gif) GOD OF EDITOR [VIM][0]
=================

<!-- ![vim logo](vimlogo.svg) -->

**To make good work, to make sharp tools!  
Hello, welcome to the god of editor VIM !**

This is a configuration of vim via `.vimrc` for most useful skills with the traditional faster way.

> 🐟 **完整使用手册（由 AI 大肥鱼生成）**：[跳到手册](MANUAL.md)。配置由作者精心设计，大肥鱼负责查错、陪跑和写说明书。

### Functions support
- [x] [Vim a smile](#vim-a-smile)
- [x] [Esc](#esc)
- [x] [Window control](#window-control)
- [x] [Binary cursor move](#binary-cursor-move)
- [x] Cursor move insert mode
- [x] Highlight cursorline/cursorcolumn
- [x] Case conversion insert mode
- [x] System clipboard for yank
- [x] Fast `lcd`
- [x] Fast fold
- [x] Hex format
- [x] Document format
- [x] Section jump: [[、]]、[]、][
- [x] Async command for any
- [x] Async result colorful
- [x] Custom schedule window
- [x] Grep
- [x] ctags
- [x] cscope
- [x] Macro for log
- [x] Code comments
- [x] Git tool
- [x] Highlight cpp
- [x] Preview markdown (optional)
- [x] Translator
- [x] [LSP](#lsp)
- [ ] Make
- [x] Vim 8 / Neovim (legacy Vimscript)

> note: full test on linux/wsl but not windows!

> note: this vim8 branch uses legacy Vimscript (no vim9script), compatible with Vim 8+ and Neovim; the main branch uses vim9script.

> note: Markdown 预览插件默认是注释状态，需要时按 [MANUAL.md](MANUAL.md) 的 12.1 启用。

> note: 完整使用手册（含每个功能的用法、快捷键、FAQ）：[🐟 Manual](MANUAL.md)。



### Quick Start

**Install vim**

Recommend compile source code
- `sudo apt install libwayland-dev`
- `git clone https://github.com/vim/vim.git`
- `cd vim`
- `./configure --prefix=/usr/local --with-features=huge`
- `make -j8`
- `sudo make install`
> note: Install build tools first and `libwayland-dev` is very important for clipboard support

**Config vim**
1. clone [vim-plug][1] for vim plugin manager  
`curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim`
2. add your vim settings to `.vimrc` and copy it to  
`cp .vimrc ~/`
3. open your vim and run this command for plugin install  
`:PlugInstall`

**Swap `Caps` `Ctrl`**  
In vim `Ctrl` is a very important key, place it to a comfortable place `Caps` will get you superpowers


### Vim a smile
`:Vim`

![vim-smile](vim_smile.gif)


### Esc
`<C-[>`: esc to normal mode

> ugly: `inoremap jj <esc>` / `inoremap jk <esc>`. Anything that affects input behavior is ugly!

> note: remember to swap `Caps` `Ctrl`


### Window control

**base skills**
* `<C-w> s`: split window horizontal
* `<C-w> v`: split window vertical
* `<C-w> k`: move cursor to above window
* `<C-w> j`: move cursor to below window
* `<C-w> h`: move cursor to left window
* `<C-w> l`: move cursor to right window
* `<C-w> t`: move cursor to top-left window
* `<C-w> b`: move cursor to bottom-right window
* `<C-w> p`: move cursor to last accessed window
* `<C-w> K`: move window to very top, make full with
* `<C-w> J`: move window to very bottom, make full with
* `<C-w> H`: move window to far left, make full height
* `<C-w> L`: move window to far right, make full height
* `<C-w> T`: move window to a new tab page
* `<C-w> _`: max window vertical
* `<C-w> |`: max window horizontal
* `<C-w> =`: equal all windows
* `<C-w> o`: close all windows except current one
* `<C-w> c`: close current window, last one fails
* `<C-w> q`: quit current window, last one exit vim

**custom skills**
* `\o` : max window size
* `\x` : min window horizontal
* `\X` : min window vertical
* `<S-Up>`   : window size +1 horizontal
* `<S-Down>` : window size -1 horizontal
* `<S-Left>` : window size -1 vertical
* `<S-Right>`: window size +1 vertical

![window-ctrl](window_ctrl.gif)

> note: `CapsLock` = `Ctrl`

> note: `\` is a `<leader>` key of vim by default

> ugly: `let mapleader=";"` conflict with `f;`


### Binary cursor move


### LSP

语言服务协议LSP默认使用[vim-lsp][2]支持



### Best way to learn vim

* 《Vim实用技巧 第二版》  
![practical vim](practical_vim.jpeg)

* 《[Learn Vimscript the Hard Way][3]》



[0]: <https://www.vim.org>
[1]: <https://github.com/junegunn/vim-plug>
[2]: <https://github.com/prabirshrestha/vim-lsp>
[3]: <https://learnvimscriptthehardway.stevelosh.com>
