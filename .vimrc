" echo "My best vim == >^.^< =="

" vim8 branch: legacy Vimscript version (no vim9script)
" Compatible with Vim 8+ and Neovim. The main branch keeps the vim9script version.

" Quick Start
" -----------
" 1) clone vim-plug for vim plugin magager
" >>>>> curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
"
" 2) add your vim settings here and copy it to
" >>>>> cp .vimrc ~/
"
" 3) open your vim and run command for plugin install
" >>>>> :PlugInstall



let s:START_TIME = reltime()



" ========加载默认设置========
" Neovim 自带默认配置，且 VIMRUNTIME 有时会指向 Vim 的 runtime（如 WSL 环境），
" 不能加载 Vim9 runtime 的 defaults.vim，只在 Vim 下加载
if !has('nvim') && filereadable($VIMRUNTIME . '/defaults.vim')
    source $VIMRUNTIME/defaults.vim
endif

" ==========override defaults.vim========== {{{
set ttimeout		" time out for key codes
set ttimeoutlen=30	" wait up to ms after Esc for special key
set scrolloff=0     	" 上下滚动时光标距离边界的偏移
" }}}



" ==========core settings========== {{{
" 启动时自动加载matchit插件，用于%配对标签间跳转, 如html标签，但是(),{}等是默认支持的
" Neovim 已内置 matchit 插件，没有 macros/matchit.vim 路径，跳过
if !has('nvim')
    runtime macros/matchit.vim
endif

set history=200         "设置命令回朔历史为200条，默认为50

set ignorecase          "开启大小写不敏感，作用于查找和补全
set smartcase           "开启智能大小写敏感，输入大写则匹配大写，否则使用ignorecase

set number              " 显示行号
set incsearch           " 查找是预览第一处匹配
set hlsearch            " 高亮查找匹配项

" tab settings
set tabstop=4           " tab/制表符 四个空格
set shiftwidth=4        " >> << 四个空格
set expandtab           " tab/制表符 展开为四个空格
set softtabstop=4       " 连续4个空格视为一个tab/制表符
" retab命令可以按照上面设置的规则格式化代码

" ==========file encode settings========== {{{
set fileformat=unix             "当前缓冲区用哪种换行符，写入时一致
set fileformats=unix,dos,mac    "读文件时“尝试识别”的行尾格式列表（探测顺序），并据此设置fileformat
set nobomb                      "utf-8标准格式，bomb微软用的多
set encoding=utf-8              "vim 内部使用的字符编码方式，包括缓冲区、菜单文本、消息文本等
set fileencoding=utf-8          "vim 当前编辑的文件字符编码方式，保存和新建都是这种编码格式
set fileencodings=ucs-bom,utf-8,gb18030,gbk,default,latin1
" vim启动时按照列表进行探测，并将fileencoding设置为此编码方式，
" 这很好理解，即打开文件和保存文件默认情况下应该保持编码方式不变
" 可以理解为设置vim支持的文件编码格式，类似fileformats
" }}}

" 状态栏 statusline settings
set laststatus=2
let &statusline = '%<%f %h%m%r%=[%{empty(&fenc) ? &enc : &fenc},%{&ff}]    %-14.(%l,%c%V%) %P'

" tab 命令补全模式, 此模式tab会显示补全列表
set wildmenu
set wildmode=full

" 设置补全行为
" menuone: 只有一个选项也弹出
" noinsert: 不自动插入第一项
" noselect: 不自动选中第一项
" preview: 弹出预览窗口显示更多信息
set completeopt=menuone,noselect,noinsert,preview,popup
set completeopt-=noselect
set completeopt-=noinsert
set completeopt-=preview

" 插入模式和命令行模式禁用退格删除键，防止不良习惯
inoremap <backspace> <nop>
cnoremap <backspace> <nop>

" %% 映射为 %:h, 即当前活动缓冲区文件路径（去掉文件名）
cnoremap <expr> %% getcmdtype() == ':' ? expand('%:h') . '/' : '%%'

" &映射为&&, 即重复上次替换命令带flag
nnoremap & :&&<CR>
xnoremap & :&&<CR>

" " 重映射<C-d>为光标指向屏幕最后一行然后执行zz, 即将屏幕最后一行显示在屏幕中间,也可理解为向下翻动半页
" nnoremap <C-d> Lzz
" " 重映射<C-u>为光标指向屏幕最后一行然后执行zz, 即将屏幕最后一行显示在屏幕中间,也可理解为向上翻动半页
" nnoremap <C-u> Hzz
" 重映射<C-l>插入模式下光标右移一位
inoremap <C-l> <Right>

" space进入可视模式并选中单词
nnoremap <space> viw

" visual search for */# settings
" 可视模式按*/#对选中文本进行查询
" 注意符号:, 这是一条命令行映射，而命令行或插入模式下<C-u>代表清除至行首
xnoremap * :<C-u>call <SID>VSetSearch('/')<CR>/<C-R>=@/<CR><CR>
xnoremap # :<C-u>call <SID>VSetSearch('?')<CR>?<C-R>=@/<CR><CR>

" :nohlearch 命令暂时关闭高亮模式，直到执行新的或重复的查找命令
" <C-l>原是清屏重绘快捷键，将其和nohlearch一起作用
" nnoremap <silent> <C-l> :<C-u>nohlsearch<CR><C-l>
" 但是清屏会使屏幕闪烁一下，效果非常差，所以重映射<C-p>为暂时关闭高亮模式
" 并重映射<leader><C-l>为清屏，因为我们想将<C-l>用于其他功能
nnoremap <silent> <C-p> :<C-u>nohlsearch<CR>
nnoremap <silent> <leader><C-l> :<C-u>nohlsearch<CR><C-l>

" # 光标出的行列高亮切换，阅读代码时比较方便
" # 隐藏常规高亮并链接行与列的样式
" highlight! link CursorLine None
nnoremap <silent> <leader><space> :<C-u>call <SID>ToggleCursorHighlight(v:false)<CR>
nnoremap <silent> <leader><leader><space> :<C-u>call <SID>ToggleCursorHighlight(v:true)<CR>
augroup TrackWindowCursorHighlight
    autocmd!
    autocmd WinEnter,BufEnter * call <SID>TrackWindowCursorHighlight('enter')
    autocmd WinLeave * call <SID>TrackWindowCursorHighlight('leave')
    " -----------------------------------------------------
    " autocmd WinNew * TrackWindowCursorHighlight('new')
    " autocmd WinEnter * TrackWindowCursorHighlight('enter')
    " autocmd WinLeave * TrackWindowCursorHighlight('leave')
    " autocmd BufLeave * TrackWindowCursorHighlight('leave_buf')
    " autocmd BufEnter * TrackWindowCursorHighlight('enter_buf')
    " autocmd BufWinEnter * TrackWindowCursorHighlight('enter_buf_win')
    " autocmd BufWinLeave * TrackWindowCursorHighlight('leave_buf_win')
    " autocmd FileType * TrackWindowCursorHighlight('filetype')
    " autocmd DirChanged * TrackWindowCursorHighlight('dir_changed')
    " autocmd BufEnter,BufWinEnter,WinEnter,FileType,DirChanged * echomsg expand('<event>') bufname('%') &filetype
augroup END

" map Y to yank text from cursor to the end of line
nnoremap Y y$

" 设置快捷键将选中文本复制到系统剪切板
nnoremap <leader>y "+y
xnoremap <leader>y "+y
nnoremap <Leader>Y "+y$
" nnoremap <Leader><Leader>y "+yy
" 设置快捷键将系统剪切板内容粘贴至vim
nnoremap <Leader>p "+p
nnoremap <Leader>P "+P

" 让配置变更立即生效, 使用快捷键运行source感觉更好
" autocmd BufWritePost $MYVIMRC source $MYVIMRC
" 设置快捷键打开vimrc
nnoremap <Leader>ev :vsplit $MYVIMRC<CR>:<c-u>resize 9999<CR>:<c-u>vertical resize 9999<CR>:echo "edit vimrc ..."<CR>
" 设置快捷键应用vimrc
nnoremap <Leader>sv :<c-u>call <SID>SourceVimrcBefore()<CR>:<c-u>source $MYVIMRC<CR>:<C-u>nohlsearch<CR>:<c-u>call <SID>SourceVimrcAfter()<CR>

" colorscheme morning   " 设置配色方案

" ==========cursor shape and color settings========== {{{
" Set cursor shape and color
" before . setting shape, after . setting color
" 1 -> blinking block  闪烁的方块
" 2 -> solid block  不闪烁的方块
" 3 -> blinking underscore  闪烁的下划线
" 4 -> solid underscore  不闪烁的下划线
" 5 -> blinking vertical bar  闪烁的竖线
" 6 -> solid vertical bar  不闪烁的竖线
if &term =~ "xterm"
    let &t_SI = "\<Esc>[1 q"    "start INSERT mode
    let &t_SR = "\<Esc>[1 q"    "start REPLACE mode
    let &t_EI = "\<Esc>[2 q"    "end insert or replace mode
    let &t_VS = "\<Esc>[2 q"    "cursor normally visible
    " &t_SI = "\<Esc>[1 q" .. "\<Esc>]12;rgb:CD/B3/8B\x7"
    " &t_SR = "\<Esc>[1 q" .. "\<Esc>]12;rgb:CD/B3/8B\x7"
    " &t_EI = "\<Esc>[2 q" .. "\<Esc>]12;rgb:CD/B3/8B\x7"
    " &t_VS = "\<Esc>[2 q" .. "\<Esc>]12;rgb:CD/B3/8B\x7"
endif
" }}}

"==========window settings========== {{{
" set window size to 0 but not close
nnoremap <leader>x :<c-u>vertical resize 0<CR>
nnoremap <leader>X :<c-u>resize 0<CR>
" nnoremap <leader><leader>x :<c-u>resize 0<CR>
" max window size
nnoremap <leader>o :<c-u>resize 9999<CR>:<c-u>vertical resize 9999<CR>:echo "max window size"<CR>
" increase/decrease window size
nnoremap <S-Up> :<c-u>resize +1<CR>
nnoremap <S-Down> :<c-u>resize -1<CR>
nnoremap <S-Left> :<c-u>vertical resize -1<CR>
nnoremap <S-Right> :<c-u>vertical resize +1<CR>
" }}}

" ==========toggle case========== {{{
" 插入模式下转换光标前单词/字符串大小写
" inoremap <C-y> <esc>viw~gi
" inoremap <C-f> <esc>viW~gi
" 考虑命名空间god::VIM,
" 现在想在中间加一个命名空间变成god::EDITOR::VIM
" 于是编辑成这样god::editorVIM,
" 光标在editor的末尾，<C-y>将其转换为大写，可是VIM也被转换了
" 改进版本:
" inoremap <C-y> <esc>vgew~gi
" inoremap <C-f> <esc>vgEW~gi
" 但是这又引入了另一个bug, 当光标位于单词首字母时，只有光标下的字母会被转换
" 改进版本2:
" inoremap <C-y> <esc>vb~gi
" inoremap <C-f> <esc>vB~gi
" 这个版本也有问题，输入: abc y, <C-y>变成: ABC Y,
" 而且上两个版本在文本第一行首单词的转换也有问题
" 终极版本: (先插入一个零时字符*再删除）
" inoremap <C-y> *<esc>vb~f*s
" inoremap <C-f> *<esc>vB~gi<backspace>
" 上面的版本也有问题，那就是会打断.的记录，导致后续执行.命令不能获得完整表达
" 终终极版本: (1.先获取和转换单词 2.用<C-h>删除要转换的单词 " 3.重新插入转换的单词 全程没有离开插入模式，.能完美重放)
let s:S_toggle_case_word = ''
inoremap <silent> <C-y> <C-r>=<SID>ToggleCase("word")<CR><C-r>=<SID>DeleteToggleWord()<CR><C-r>=<SID>InsertToggleWord()<CR>
inoremap <silent> <C-f> <C-r>=<SID>ToggleCase("WORD")<CR><C-r>=<SID>DeleteToggleWord()<CR><C-r>=<SID>InsertToggleWord()<CR>
" }}}

" ==========binary cursor location========== {{{
" This is the most powerful cursor moving action created by wonderful!!!
" As its name shows the cursor moving acts in binary search mode
" <C-j> <C-k> binary move the cursor in vertical direction
" <C-h> <C-k> binary move the cursor in horizontal direction
" The cursor will always be in middle when first moving
" If you miss the target call <leader>c or just move with [h j k l] to clear the location and try again
" The binary location is especially useful when edit with which is not English,
" beacuse it will be difficult to use f to find where you want to go

let s:S_c_jkhl_binary_called = 0
let s:S_c_jkhl_col = 0

let s:S_v_beg = 0
let s:S_v_mid = 0
let s:S_v_end = 0
let s:S_v_last_p = 0

let s:S_h_beg = 0
let s:S_h_mid = 0
let s:S_h_end = 0
let s:S_h_last_p = 0

" 映射成<Plug>方便别的地方用
nnoremap <Plug>(N_BinaryLocationDown)   :<c-u>call <SID>BinaryLocationV("down", "null")<CR>
nnoremap <Plug>(N_BinaryLocationUp)     :<c-u>call <SID>BinaryLocationV("up", "null")<CR>
nnoremap <Plug>(N_BinaryLocationLeft)   :<c-u>call <SID>BinaryLocationH("left", "null")<CR>
nnoremap <Plug>(N_BinaryLocationRight)  :<c-u>call <SID>BinaryLocationH("right", "null")<CR>
" -------------------------------------------------
xnoremap <Plug>(V_BinaryLocationDown)   :<c-u>call <SID>BinaryLocationV("down", "visual")<CR>
xnoremap <Plug>(V_BinaryLocationUp)     :<c-u>call <SID>BinaryLocationV("up", "visual")<CR>
xnoremap <Plug>(V_BinaryLocationLeft)   :<c-u>call <SID>BinaryLocationH("left", "visual")<CR>
xnoremap <Plug>(V_BinaryLocationRight)  :<c-u>call <SID>BinaryLocationH("right", "visual")<CR>
" ------------------------------------------
nmap <silent> <C-j> <Plug>(N_BinaryLocationDown)
nmap <silent> <C-k> <Plug>(N_BinaryLocationUp)
nmap <silent> <C-h> <Plug>(N_BinaryLocationLeft)
nmap <silent> <C-l> <Plug>(N_BinaryLocationRight)
" -------------------------------------------------
nnoremap v vmv
xmap <silent> <C-j> <Plug>(V_BinaryLocationDown)
xmap <silent> <C-k> <Plug>(V_BinaryLocationUp)
xmap <silent> <C-h> <Plug>(V_BinaryLocationLeft)
xmap <silent> <C-l> <Plug>(V_BinaryLocationRight)
" ------------------------------------------
" nnoremap <silent> j j:<c-u>call <SID>BinaryClearFast()<CR>
" nnoremap <silent> k k:<c-u>call <SID>BinaryClearFast()<CR>
" nnoremap <silent> l l:<c-u>call <SID>BinaryClearFast()<CR>
" nnoremap <silent> h h:<c-u>call <SID>BinaryClearFast()<CR>
" 上面的方法在<C-o>的情况下会触发bug!!!
" nnoremap <silent> j <Cmd>call <SID>KEY_J()<CR>
" nnoremap <silent> k <Cmd>call <SID>KEY_K()<CR>
" nnoremap <silent> l <Cmd>call <SID>KEY_L()<CR>
" nnoremap <silent> h <Cmd>call <SID>KEY_H()<CR>
" <Cmd>需要vim9支持
nnoremap <silent> j :<c-u>call <SID>KEY_J(v:count1)<CR>
nnoremap <silent> k :<c-u>call <SID>KEY_K(v:count1)<CR>
nnoremap <silent> l :<c-u>call <SID>KEY_L(v:count1)<CR>
nnoremap <silent> h :<c-u>call <SID>KEY_H(v:count1)<CR>
nnoremap <leader>c :<c-u>call <SID>BinaryClear("false")<CR>
xnoremap <leader>c :<c-u>call <SID>BinaryClear("false")<CR>
" }}}

" ================functions================ {{{
" ==========functions for source MYVIMRC========== {{{
function! s:SourceVimrcBefore() abort
    call s:ResetCursorHighlight()
endfunction

function! s:SourceVimrcAfter() abort
    echo 'run source vimrc ok!'
endfunction
" }}}

" ==========functions for visual search for */# settings========== {{{
function! s:VSetSearch(cmdtype) abort
    let temp = @s
    norm! gv"sy
    let @/ = '\V' . substitute(escape(@s, a:cmdtype . '\'), '\n', '\\n', 'g')
    let @s = temp
endfunction
" }}}

" ==========functions for toggle cursor highlight========== {{{
let s:S_cursor_hl = -1
let s:S_cursor_hl_col = v:false
if exists('*hlget')
    let s:S_saved_cursorline_hl = hlget('CursorLine')
else
    let s:S_saved_cursorline_hl = execute('highlight CursorLine')
endif
" --------------------------------------
function! s:ResetCursorHighlight() abort
    if s:S_cursor_hl != -1
        call s:RecoverCursorHighlight()
        let s:S_cursor_hl = -1
        let s:S_cursor_hl_col = v:false
    endif
endfunction

function! s:RecoverCursorHighlight() abort
    highlight clear CursorLine
    if exists('*hlset')
        call hlset(s:S_saved_cursorline_hl)
    else
        for hl_line in split(s:S_saved_cursorline_hl, "\n")
            let attrs = matchstr(hl_line, '^CursorLine\s\+xxx\s\+\zs.*')
            if !empty(attrs)
                execute 'highlight CursorLine ' . attrs
            endif
        endfor
    endif
    setlocal nocursorline nocursorcolumn
endfunction

function! s:SetCursorHighlight() abort
    highlight! link CursorLine CursorColumn
    setlocal cursorline
    if s:S_cursor_hl_col
        setlocal cursorcolumn
    endif
endfunction

function! s:ToggleCursorHighlight(col) abort
    let s:S_cursor_hl_col = a:col
    if s:S_cursor_hl == -1
        let s:S_cursor_hl = 1
    else
        let s:S_cursor_hl = s:S_cursor_hl == 1 ? 0 : 1
    endif
    if s:S_cursor_hl == 1
        call s:SetCursorHighlight()
    else
        call s:RecoverCursorHighlight()
    endif
endfunction

function! s:TrackWindowCursorHighlight(action) abort
    " echom action
    if s:S_cursor_hl == -1
        return
    endif
    if s:S_cursor_hl == 1 && a:action ==# 'enter'
        call s:SetCursorHighlight()
    else
        call s:RecoverCursorHighlight()
    endif
endfunction
" }}}

" ==========functions for toggle case========== {{{
" 插入转换单词
function! s:InsertToggleWord() abort
    return s:S_toggle_case_word
endfunction

" 删除转换处单词
function! s:DeleteToggleWord() abort
    let len = strchars(s:S_toggle_case_word)
    return repeat("\<C-h>", len)
endfunction

" 光标前单词大小写转换
function! s:ToggleCase(mode) abort
    let s:S_toggle_case_word = ''

    let line = getline('.')
    " col('.') 是字节位置，strpart 也是字节语义，二者保持一致
    let pos = col('.') - 1
    let before = strpart(line, 0, pos)

    " '\k': iskeyword, '\S': non-whitespace
    " 正则按字符匹配，天然支持多字节
    let pat = a:mode ==# 'WORD' ? '\S\+$' : '\k\+$'
    let word = matchstr(before, pat)

    if empty(word)
        return ""
    endif

    for char in split(word, '\zs')
        if char =~# '\u'
            let s:S_toggle_case_word .= tolower(char)
        else
            let s:S_toggle_case_word .= toupper(char)
        endif
    endfor

    return ""
endfunction
" }}}

" ==========functions for binary cursor location========== {{{
function! s:KEY_J(count) abort
    " 执行原义j, 带数量功能
    execute 'normal! ' . a:count . 'j'
    " 清理标记
    call s:BinaryClearFast()
endfunction

function! s:KEY_K(count) abort
    execute 'normal! ' . a:count . 'k'
    call s:BinaryClearFast()
endfunction

function! s:KEY_L(count) abort
    execute 'normal! ' . a:count . 'l'
    call s:BinaryClearFast()
endfunction

function! s:KEY_H(count) abort
    execute 'normal! ' . a:count . 'h'
    call s:BinaryClearFast()
endfunction

function! s:ResetV() abort
    let s:S_v_beg = line('w0')
    let s:S_v_end = line('w$') + 1
    let s:S_v_mid = s:S_v_beg + (s:S_v_end - s:S_v_beg) / 2
    let s:S_v_last_p = 0
endfunction

function! s:ResetH() abort
    let s:S_h_beg = 1
    let s:S_h_end = col('$')
    let s:S_h_mid = s:S_h_beg + (s:S_h_end - s:S_h_beg) / 2
    let s:S_h_last_p = 0
endfunction

function! s:BinaryClearFast() abort
    if s:S_c_jkhl_binary_called == 0
        return
    endif
    call s:ResetV()
    call s:ResetH()
    let s:S_c_jkhl_binary_called = 0
    let s:S_c_jkhl_col = 0
endfunction

function! s:BinaryClear(quiet) abort
    call s:ResetV()
    call s:ResetH()
    let s:S_c_jkhl_binary_called = 0
    let s:S_c_jkhl_col = 0
    if a:quiet !=? 'true'
        echo "Binary location has been cleared!"
    endif
endfunction

function! s:VisualMark() abort
    silent execute "normal! `vv``"
endfunction

function! s:BinaryLocationV(direction, type) abort
    if s:S_c_jkhl_binary_called == 0
        let s:S_c_jkhl_col = col('.')
    endif
    let s:S_c_jkhl_binary_called += 1

    " 窗口可见第一行变化，即窗口滚动，reset
    let v_p = line('w0')
    if v_p != s:S_v_last_p
       call s:ResetV()
       let s:S_c_jkhl_col = col('.')
       call cursor(s:S_v_mid, s:S_c_jkhl_col)
       let s:S_v_last_p = v_p
       if a:type ==? 'visual'
           call s:VisualMark()
       endif
       " echo "call BinaryLocationV(\"" .. direction .. "\")" .. " -> beg: " ..  S_v_beg .. " end: " .. S_v_end .. " mid: " .. S_v_mid
       return
   endif

   if a:direction ==? 'down'
       let s:S_v_beg = s:S_v_mid
   elseif a:direction ==? 'up'
       let s:S_v_end = s:S_v_mid
   endif

   let s:S_v_mid = s:S_v_beg + (s:S_v_end - s:S_v_beg) / 2

   call cursor(s:S_v_mid, s:S_c_jkhl_col)

   if a:type ==? 'visual'
       call s:VisualMark()
   endif

   " echo "call BinaryLocationV(\"" .. direction .. "\")" .. " -> beg: " ..  S_v_beg .. " end: " .. S_v_end .. " mid: " .. S_v_mid
endfunction

function! s:BinaryLocationH(direction, type) abort
    let s:S_c_jkhl_binary_called += 1

    " 光标行发生变化，即上下移动了，reset
    let h_p = line('.')
    if h_p != s:S_h_last_p
        call s:ResetH()
        call cursor(0, s:S_h_mid)
        let s:S_h_last_p = h_p
        if a:type ==? 'visual'
           call s:VisualMark()
        endif
        " echo "call BinaryLocationH(\"" .. direction .. "\")" .. " -> beg: " ..  S_h_beg .. " end: " .. S_h_end .. " mid: " .. S_h_mid
        return
    endif

    if a:direction ==? 'left'
        let s:S_h_end = s:S_h_mid
    elseif a:direction ==? 'right'
        let s:S_h_beg = s:S_h_mid
    endif

    let s:S_h_mid = s:S_h_beg + (s:S_h_end - s:S_h_beg) / 2

    call cursor(0, s:S_h_mid)

    if a:type ==? 'visual'
       call s:VisualMark()
    endif

    " echo "call BinaryLocationH(\"" .. direction .. "\")" .. " -> beg: " ..  S_h_beg .. " end: " .. S_h_end .. " mid: " .. S_h_mid
endfunction
" }}}
" }}}
" }}}

" ==========tools========== {{{
" ==========schedule window========== {{{
" 全局保存 timer 和 buffer 的映射
let s:S_custom_schedule_window = {}

" 打开窗口并初始化, titile: 窗口标题 timer_fun: timer回调函数名 time刷新时间
function! s:OpenCustomScheduleWindow(title, timer_fun, time) abort
    " 复用同标题窗口
    let exist = bufnr('^' . escape('[' . a:title . ']', '[]*?') . '$')
    if exist != -1
        let wins = win_findbuf(exist)
        if !empty(wins)
            call win_gotoid(wins[0])
            return
        endif
        execute 'botright sbuffer ' . exist
        return
    endif

    " 在下方开一个 10 行的分屏
    execute 'botright :10split'

    " 创建一个无关联的 scratch buffer
    enew
    " 设置 buffer 属性：不关联文件、不保存、关闭窗口时自动销毁(wipe)
    setlocal buftype=nofile bufhidden=wipe noswapfile
    " 禁止修改
    setlocal nomodifiable
    " 设置 buffer 名称
    execute 'file [' . a:title . ']'

    let bufnr = bufnr('%')

    " 启动 timer 刷新内容
    let timer = timer_start(a:time, function(a:timer_fun, [bufnr]), {'repeat': -1})
    let s:S_custom_schedule_window[bufnr] = timer
    " 立即执行一次回调，不然会等待time的时间间隔
    call call(function(a:timer_fun), [bufnr, timer])

    " 映射 q 关闭窗口
    nnoremap <buffer> <silent> q :close<CR>
endfunction

" 窗口关闭时的清理逻辑
function! s:OnCustomScheduleWindowClosed(bufnr) abort
    if has_key(s:S_custom_schedule_window, a:bufnr)
        call timer_stop(s:S_custom_schedule_window[a:bufnr])
        call remove(s:S_custom_schedule_window, a:bufnr)
    endif
    " 可以在这里写其他清理逻辑
    " echom "自定义窗口已关闭，timer 已停止"
endfunction

" 监听 buffer 销毁（窗口关闭时自动触发）
augroup WindowAutoCleanup
  autocmd!
  autocmd BufWipeout * call <SID>OnCustomScheduleWindowClosed(str2nr(expand('<abuf>')))
augroup END
" }}}

" ==========async========== {{{
let s:S_async_tick_ctr = {
     \ 'index': 0,
     \ 'static_count': 0,
     \ 'max_loop_times': 12,
     \ 'curr_loop_times': 0,
     \ 'loop_id': 0,
     \ 'min_id': 0,
     \ 'max_id': 0,
     \ 'timeout': 0,
     \ 'start_time': ''
    \ }

let s:S_async_job_id = -1
let s:S_async_jobs = {}
let s:S_async_max_fill_first_time = 1000
" 特别注意：batch_size是分批填充数，千万不可以大于max_fill
let s:S_async_batch_size = 500

" " 子任务
" S_subjob = {
"     org: '',      "原始async命令
"     cmd: '',      "真正的program命令
"     len: '',      "cmd的长度
"     fmt: '',      "输出格式
"     fil: '',      "填充类型，none/all/asp/out/err
"     bat: '',      "分批填充控制
"     fol: '0',     "填充后quickfix滚到最后一项 0/1
"     env: '',      "是否继承vim终端env，模拟tty
"     mod: 'nl',    "输出读取模式 nl/raw
"     o: '',        "命令结束后是否打开quickfix
"     m: ''         "命令行打印out/err, 过程和状态信息隐藏
"     nr: '',       "输出再按\r切分
"     ts: '',       "命令执行起始时间
"     te: '',       "命令执行结束时间
"     nouts: 0,     "命令结果out数
"     nerrs: 0,     "命令结果err数
"     sts: 'uninit',"状态信息
" }

" " 每个AsyncJob包含一个subjobs列表，里面包含具体的命令参数，
" " subjob_id是当前job对象正在执行的子任务索引，当一个子任务执行结束后，
" " 如果subjobs里还有未执行的子任务，会重新创建一个job对象，同时subjob_id++
" " 注意id不会变，id是和AsyncJob绑定的，即一个AsyncJob + id + subjobs
" " 这样做是因为，有的工作可能需要多条命令才能完成，且这些命令有先后顺序
" S_async_jobs[key] = {
"     id: -1,              "job id, 每个AsyncJob对应一个id，从0开始增长
"     job: v:null,         "job对象, 真正执行外部命令的对象
"     timer: -1,           "计时器, 用于更新进度等信息
"     timer2: -1,          "计时器, 用于quickfix分批填充
"     state: 'uninit',     "状态, 分为uninit/running/stopping/done/xdone, 用于时序控制
"     outs: [],            "标准输出
"     errs: [],            "错误输出
"     nouts: 0,            "标准输出计数
"     nerrs: 0,            "错误输出计数
"     last_output: '',     "最后一条输出(m=2时显示)
"     out_buf: '',         "raw模式下stdout未完结的缓冲
"     err_buf: '',         "raw模式下stderr未完结的缓冲
"     prog_idx: 0,         "进度索引
"     subjobs: [],         "子任务列表
"     subjob_id: 0,        "当前子任务索引
"     qfx_filled: v:false, "quickfix填充过一次
"     qfx_opened: v:false, "quickfix打开了
"     exit_code: 0,        "exit code
"     exit_done: v:false,  "exit_cb回调完成
"     close_done: v:false  "close_cb回调完成
" }

" Async异步命令，可以执行任意外部命令
" 格式: Async <...> cmd1 [...] | <...> cmd2 [...]
" | : 多条命令用|分隔, 形成一个有先后顺序的子任务的整体
" <>: 是命令前缀，可以指定命令执行后的一些行为, 如o=1表示结束后打开quickfix
"     当有多条命令时用len=num指定命令的长度，<>指定的不同行为也用|隔开，如<len=27|o=1>
" 下面是一条生成cscope的完整命令：
" Async <len=42> find . -name "*.cpp" -print > cscope.files | cscope -b -q -k -i cscope.files
"
" AsyncQuery命令用于查询正在执行的异步命令，--table以表格形式实时显示
"
" AsyncStop命令用于停止异步命令
" --id=: 任务id
" --name=: 任务的程序名
" --key=: Async的完整命令
" --all=: 停止所有任务
" --stop-way=: 停止方式['term', 'hup', 'int', 'quit', 'kill']
command! -nargs=+ -complete=customlist,<SID>AsyncComplete Async call <SID>Async(<q-args>, "Async")
command! -nargs=+ -complete=customlist,<SID>AsyncComplete Asyncx call <SID>Async(<q-args>, "Asyncx")
command! -nargs=* AsyncQuery call <SID>AsyncQuery(<q-args>)
command! -nargs=+ -complete=customlist,<SID>AsyncStopComplete AsyncStop call <SID>AsyncStop(<q-args>)
" ------------------------------------------------------
command! -nargs=1 AsyncSleep call <SID>AsyncSleep(<q-args>)
command! -nargs=* AsyncTest call <SID>AsyncTest(<q-args>)

function! s:AsyncTest(args) abort
    let ts = empty(a:args) ? '10' : a:args

    " var cmd = 'Async <o=1> grep -Rn vim .'
    " var cmd = 'Async sleep ' .. ts
    " var cmd = 'Async <o=1> rg --vimgrep -H -n vim .'
    let cmd = 'Async <len=14|o=1> grep -Rn vim . | sleep ' . ts

    execute cmd
    return cmd
endfunction

function! s:AsyncSleep(args) abort
    let cmd = 'Async sleep ' . a:args
    execute cmd
    return cmd
endfunction

function! s:AsyncHelp() abort
    let helps = []
    call add(helps, 'Async <options> cmd1 [args] | <options> cmd2 [args] | ...')
    call add(helps, '    cmd      : can be any external program that does not run at interaction mode')
    call add(helps, '    <options>: default is <m=2|o=0|env=0|fil=all|len=0|fmt=|mod=nl|bat=0|fol=0>')
    call add(helps, '        m  : 0/2 print job working message; 1 only prints stdout/stderr (default: 2)')
    call add(helps, '             0: show working message and job stats only')
    call add(helps, '             1: hide working message, print stdout/stderr directly')
    call add(helps, '             2: show working message and the last stdout/stderr item behind it')
    call add(helps, '             if you want to run a simple command let "m=1" is very useful')
    call add(helps, '             examples: "Async <m=1> ls -lh .vimrc" you will see the result in command line directly')
    call add(helps, '        o  : auto open quickfix window after job done for 1')
    call add(helps, '        fil: what to set to quickfix.')
    call add(helps, '             none: nothing to set to quickfix.')
    call add(helps, '             all : stderr + stdout int one window.')
    call add(helps, '             asp : stdout + stderr int different windows.')
    call add(helps, '             err : only stderr.')
    call add(helps, '             out : only stdout.')
    call add(helps, '        len: number of command chars for multi commands. multi commands can be concat with "|",')
    call add(helps, '             but the command args may also havs "|", so use "len=num" to specify the command len.')
    call add(helps, '             however if you do know command args does not contain "|" use "len=0" is easy.')
    call add(helps, '             for example: "Async <len=0> git add -u | git commit -m "message"" will be the same as:')
    call add(helps, '             "Async <len=10> git add -u | git commit -m "message"".')
    call add(helps, '             also there is a more easy commad: "Asyncx git add -u | git commit -m "message"".')
    call add(helps, '             note that each command result will put to a new quickfix, so use "colder" to checkout them.')
    call add(helps, '        fmt: errformat for quickfix')
    call add(helps, '        env: inherit terminal environment for 1')
    call add(helps, '             examples: "Async <m=1|env=1> echo $TERM"')
    call add(helps, '        mod: output read mode nl/raw; nl splits lines, raw receives chunks directly')
    call add(helps, '             raw is useful for \r progress; git commands with --progress default to raw')
    call add(helps, '        bat: batch fill quickfix lines; 0 disables it (default: 0)')
    call add(helps, '             -1 uses default batch size (500), max is S_async_max_fill_first_time')
    call add(helps, '             supported fil: err/out/all; not support fil=asp or multi jobs')
    call add(helps, '             examples: "Async <o=1|bat=500> rg --vimgrep -H -n TODO ."')
    call add(helps, '        fol: auto scroll quickfix to bottom on fill for 1 (default: 0)')
    call add(helps, '             only follows when the quickfix cursor is on the last line')
    call add(helps, '             git commands with --progress enable bat and fol by default')

    call setqflist([], ' ', {
        \ 'title': "Async help",
        \ 'lines': helps
    \ })
    botright copen 25
endfunction

" 异步命令主函数
function! s:Async(args, subcmd) abort
    if a:args ==# '--help' || a:args ==# '-h'
        call s:AsyncHelp()
        return
    endif

    let cmd = a:args
    let subjobs = s:ParseAsyncArgs(a:args, a:subcmd)

    echom 'Async ' . cmd
    redraw
    if len(subjobs) == 0
        echom 'Async no subjobs to run!'
        return
    endif

    " test
    " var shell_cmd = [&shell, &shellcmdflag, subjobs[0].cmd]
    " echom 'Async cmd: ' .. cmd
    " echom 'Async subjobs: '
    " echom subjobs
    " echom 'Async subjobs[0].shell_cmd: ' .. string(shell_cmd)
    " return

    if has_key(s:S_async_jobs, cmd)
        echom 'job for [' . cmd . "] 已存在!"
        return
    endif

    " 建字典
    let job_id = s:GenJobID()
    let s:S_async_jobs[cmd] = {
        \ 'id': job_id,
        \ 'job': v:null,
        \ 'timer': -1,
        \ 'timer2': -1,
        \ 'state': 'uninit',
        \ 'outs': [],
        \ 'errs': [],
        \ 'nouts': 0,
        \ 'nerrs': 0,
        \ 'last_output': '',
        \ 'out_buf': '',
        \ 'err_buf': '',
        \ 'nvim_out_buf': '',
        \ 'nvim_err_buf': '',
        \ 'prog_idx': 0,
        \ 'subjobs': subjobs,
        \ 'subjob_id': 0,
        \ 'qfx_filled': v:false,
        \ 'qfx_opened': v:false,
        \ 'exit_code': 0,
        \ 'exit_done': v:false,
        \ 'close_done': v:false
    \ }

    " 先把timer启动起来，防止job结束过快timer还没创建
    " 每 200 毫秒更新一次状态
    call s:StartAsyncTimer(cmd, 200)

    " 启动异步任务, 从第0个任务开始
    call s:StartAsyncSubjob(cmd, 0)
endfunction

function! s:AsyncComplete(ArgLead, CmdLine, CursorPos) abort
    let options = ['<m=1>', '<o=1>', '<o=1|mod=raw|fol=1|bat=-1>', '<m=1|env=1>', '<o=1|env=1>', '<len=', '<fil=', '<fmt=']
    return filter(options, {_, v -> stridx(v, a:ArgLead) == 0})
endfunction

function! s:GenJobID() abort
    let s:S_async_job_id += 1
    return s:S_async_job_id
endfunction

function! s:GetSubjobs(key) abort
    return s:S_async_jobs[a:key].subjobs
endfunction

function! s:GetCurrSubjob(key) abort
    let id = s:S_async_jobs[a:key].subjob_id
    return s:S_async_jobs[a:key].subjobs[id]
endfunction

function! s:GetCurrSubjobCmd(key) abort
    return s:GetCurrSubjob(a:key).cmd
endfunction

function! s:GetCurrSubjobProgram(key) abort
    return split(s:GetCurrSubjobCmd(a:key))[0]
endfunction

function! s:IsLastSubJob(key) abort
    let subjob_size = len(s:GetSubjobs(a:key))
    return s:S_async_jobs[a:key].subjob_id == subjob_size - 1
endfunction

" ==========async的启动========== {{{
" 启动一个timer
function! s:StartAsyncTimer(key, tms) abort
    if s:GetCurrSubjob(a:key).m != '1'
        echo "Async-" . s:GetCurrSubjobProgram(a:key) . " running ... |"
    endif

    let timer = timer_start(
        \ a:tms,
        \ function('s:AsyncTick', [a:key]),
        \ {'repeat': -1}
        \ )
    let s:S_async_jobs[a:key].timer = timer

    " 注意：在一些性能很差的环境下（如WSL）quickfix填充每个批次时有可能很耗时导致Async
    " 的进度显示卡顿，这时可以将计时设置成tms*8来缓解卡顿, AsyncTick的旋转图标是四个一
    " 循环, tms*8是为了让AsyncTick的进度标能旋转2圈, 但是这样会导致分批填充延迟和变慢，
    " 需要自行取舍，不过一般情况来说, 默认每批填充500条应该不会卡顿
    let timer2 = timer_start(
        \ a:tms,
        \ function('s:AsyncTickFillQuickfixWithBatch', [a:key]),
        \ {'repeat': -1}
        \ )
    let s:S_async_jobs[a:key].timer2 = timer2
endfunction

" 启动一个子任务
" subjob_id: 启动的subjob id
function! s:StartAsyncSubjob(key, subjob_id) abort
    " 先reset
    let s:S_async_jobs[a:key].exit_code = 0
    let s:S_async_jobs[a:key].exit_done = v:false
    let s:S_async_jobs[a:key].close_done = v:false
    let s:S_async_jobs[a:key].qfx_filled = v:false
    let s:S_async_jobs[a:key].qfx_opened = v:false
    let s:S_async_jobs[a:key].state = 'uninit'
    let s:S_async_jobs[a:key].outs = []
    let s:S_async_jobs[a:key].errs = []
    let s:S_async_jobs[a:key].nouts = 0
    let s:S_async_jobs[a:key].nerrs = 0
    let s:S_async_jobs[a:key].last_output = ''
    let s:S_async_jobs[a:key].out_buf = ''
    let s:S_async_jobs[a:key].err_buf = ''
    let s:S_async_jobs[a:key].nvim_out_buf = ''
    let s:S_async_jobs[a:key].nvim_err_buf = ''
    let s:S_async_jobs[a:key].prog_idx = 0
    " 最关键的
    let s:S_async_jobs[a:key].subjob_id = a:subjob_id

    let curr_subjob = s:GetCurrSubjob(a:key)
    let shell_cmd = [&shell, &shellcmdflag, curr_subjob.cmd]

    let curr_subjob.ts = string(reltime())

    " 异步任务
    " mod: nl 按换行符切分输出，raw 直接接收输出 chunk，适合使用\r刷新的进度命令
    " raw 模式下 chunk 可能在一行中间断开，由 OnJobOut/OnJobErr 自己拼行
    " out_cb : 标准输出回调
    " err_cb : 标准错误回调
    " exit_cb: 进程退出回调
    let job_out_mode = curr_subjob.mod ==# 'raw' ? 'raw' : 'nl'
    let async_job = v:null
    if has('nvim')
        " Neovim 使用 jobstart，接口和 Vim 的 job_start 不同，这里做一层适配
        let nvim_opts = {
            \ 'on_stdout': {id, data, event -> s:OnNvimOut(a:key, data)},
            \ 'on_stderr': {id, data, event -> s:OnNvimErr(a:key, data)},
            \ 'on_exit': {id, code, event -> s:OnNvimExit(a:key, id, code)},
            \ }
        if curr_subjob.env == '1'
            let nvim_opts['env'] = environ()
            let nvim_opts['pty'] = 1
        endif
        let async_job = jobstart(shell_cmd, nvim_opts)
    elseif curr_subjob.env == '1'
        " echom "has env: " .. curr_subjob.env
        let async_job = job_start(shell_cmd, {
            \ 'env': environ(),
            \ 'pty': 1,
            \ 'out_mode': job_out_mode,
            \ 'err_mode': job_out_mode,
            \ 'out_cb': {ch, msg -> s:OnJobOut(a:key, ch, msg)},
            \ 'err_cb': {ch, msg -> s:OnJobErr(a:key, ch, msg)},
            \ 'close_cb': {ch -> s:OnJobClose(a:key, ch)},
            \ 'exit_cb': {job, code -> s:OnJobExit(a:key, job, code)},
        \ })
    else
        " echom "no env: " .. curr_subjob.env
        let async_job = job_start(shell_cmd, {
            \ 'out_mode': job_out_mode,
            \ 'err_mode': job_out_mode,
            \ 'out_cb': {ch, msg -> s:OnJobOut(a:key, ch, msg)},
            \ 'err_cb': {ch, msg -> s:OnJobErr(a:key, ch, msg)},
            \ 'close_cb': {ch -> s:OnJobClose(a:key, ch)},
            \ 'exit_cb': {job, code -> s:OnJobExit(a:key, job, code)},
        \ })
    endif

    " var status = job_status(async_job)
    " if status ==# 'fail'
    "     echom '启动job失败(' .. status .. '): ' .. key
    "     redraw
    " else
    "     echom '启动job成功(' .. status .. '): ' .. key
    "     redraw
    " endif

    " job 对象填进字典
    " 由于OnJobExit可以在job返回前结束，所以使用一个状态来控制
    " OnJobExit是在vim进行执行的，所以和下面的逻辑是同步的
    if s:S_async_jobs[a:key].state != 'done' && s:S_async_jobs[a:key].state != 'xdone'
        let s:S_async_jobs[a:key].job = async_job
        let s:S_async_jobs[a:key].state = 'running'
        let curr_subjob.sts = 'running'
    endif

    call s:UpdateTickCtr()
endfunction
" }}}

" ==========async的回调及后处理========== {{{
" nl模式下每行已经由Vim切好，这里只负责按\r切出进度片段
function! s:SplitAsyncOutput(subjob, msg) abort
    if get(a:subjob, 'nr', '1') == '1' && a:msg =~# '\r'
        return split(a:msg, '\r')
    endif
    return [a:msg]
endfunction

" 处理raw模式下已经确认完结的一段输出(末尾一定带分隔符)
" 先按\n分行并保留真正的空行，nr=1时再把每行按\r切成多个进度片段
function! s:SplitRawOutput(complete, nr) abort
    let msgs = []
    let ends_nl = a:complete =~# '\n$'
    let nl_parts = split(a:complete, '\n', 1)
    if ends_nl && !empty(nl_parts)
        " 末尾的\n是分隔符，不是多出来的一行空行
        call remove(nl_parts, -1)
    endif

    for part in nl_parts
        if a:nr == '1' && part =~# '\r'
            let cr_parts = split(part, '\r', 1)
            " \r开头的进度行会切出空片段，首尾空片段去掉，中间空行保留
            while !empty(cr_parts) && cr_parts[0] == ''
                call remove(cr_parts, 0)
            endwhile
            while !empty(cr_parts) && cr_parts[-1] == ''
                call remove(cr_parts, -1)
            endwhile
            call extend(msgs, cr_parts)
        elseif a:nr != '1' && part =~# '\r$'
            " nr=0时不按\r切分，只去掉CRLF行尾的\r，和nl模式保持一致
            call add(msgs, substitute(part, '\r$', '', ''))
        else
            call add(msgs, part)
        endif
    endfor
    return msgs
endfunction

" 从raw chunk中提取已经完结的输出，返回:
"   msgs   : 已完结、可以写入outs/errs的片段
"   display: 未完结尾部raw_tail清理后的文本，仅用于m=2显示
" 未完结的原始尾部raw_tail会保存在out_buf/err_buf中，等待下一个chunk拼接
function! s:ExtractRawOutput(key, stream, nr, msg) abort
    let bufkey = a:stream ==# 'out' ? 'out_buf' : 'err_buf'
    " 上次没处理完的尾巴 + 这次的新chunk
    let buf = s:S_async_jobs[a:key][bufkey] . a:msg
    let effective = buf
    if a:nr == '1' && buf =~# '\r$'
        " 末尾的\r可能是被chunk切开的\r\n，先留到下次再判断
        let effective = strpart(buf, 0, strlen(buf) - 1)
    endif

    " 找到最后一个真正的分隔符位置，它之前的内容都是完结的
    let cut = strridx(effective, "\n")
    if a:nr == '1'
        let cut = max([cut, strridx(effective, "\r")])
    endif

    let msgs = []
    let raw_tail = buf
    if cut >= 0
        let complete = strpart(effective, 0, cut + 1)
        let raw_tail = strpart(buf, cut + 1)
        let msgs = s:SplitRawOutput(complete, a:nr)
    endif

    " 原始尾巴保留下来，等下一个chunk拼成完整行
    let s:S_async_jobs[a:key][bufkey] = raw_tail

    " 展示给命令行的版本不能带\r，否则光标会回到行首；只更新last_output，不进quickfix
    let display = raw_tail
    if a:nr == '1'
        let display = substitute(display, '\r', '', 'g')
    else
        let display = matchstr(display, '[^\r]*$')
    endif
    return {'msgs': msgs, 'display': display}
endfunction

" 把已完结的输出追加到outs/errs，更新计数、last_output和按需echo
function! s:AppendAsyncOutput(key, stream, msgs) abort
    if empty(a:msgs) | return | endif
    let subjob = s:GetCurrSubjob(a:key)
    if a:stream ==# 'out'
        for part in a:msgs
            call add(s:S_async_jobs[a:key].outs, part)
            let s:S_async_jobs[a:key].nouts += 1
            let subjob.nouts += 1
        endfor
        " 如果out不会填充到quickfix，就打印它
        " 如果m=1也打印，因为过程信息没有了
        if subjob.m == '1' || (subjob.fil !=# 'out' && subjob.fil !=# 'all')
            " echom GetCurrSubjobProgram(key) .. ": " .. msg
            for part in a:msgs
                echom part
            endfor
        endif
    else
        for part in a:msgs
            call add(s:S_async_jobs[a:key].errs, part)
            let s:S_async_jobs[a:key].nerrs += 1
            let subjob.nerrs += 1
        endfor
        " 如果err不会填充到quickfix，就打印它
        " 如果m=1也打印，因为过程信息没有了
        if subjob.m == '1' || (subjob.fil !=# 'err' && subjob.fil !=# 'all')
            " echom GetCurrSubjobProgram(key) .. ": " .. msg
            for part in a:msgs
                echom part
            endfor
        endif
    endif
    let s:S_async_jobs[a:key].last_output = a:msgs[-1]
endfunction

" 子任务结束时把raw缓冲里剩下的尾巴刷出来
" 传入一个虚拟\n，复用ExtractRawOutput的切分逻辑，把残留当作最后一行处理
function! s:FlushRawOutput(key, stream) abort
    let bufkey = a:stream ==# 'out' ? 'out_buf' : 'err_buf'
    if empty(s:S_async_jobs[a:key][bufkey])
        return
    endif
    let subjob = s:GetCurrSubjob(a:key)
    let res = s:ExtractRawOutput(a:key, a:stream, subjob.nr, "\n")
    call s:AppendAsyncOutput(a:key, a:stream, res.msgs)
    if !empty(res.display)
        let s:S_async_jobs[a:key].last_output = res.display
    endif
endfunction

function! s:OnJobOut(key, ch, msg) abort
    " OnJobExit后仍可能收到OnJobOut和OnJobErr
    if !has_key(s:S_async_jobs, a:key) | return | endif

    let subjob = s:GetCurrSubjob(a:key)
    if subjob.mod ==# 'raw'
        " raw模式收到的chunk可能不完整，先拼行再处理
        let res = s:ExtractRawOutput(a:key, 'out', subjob.nr, a:msg)
        call s:AppendAsyncOutput(a:key, 'out', res.msgs)
        " 还没遇到分隔符的尾巴也要立刻显示出来，让m=2能看到实时进度
        if !empty(res.display)
            let s:S_async_jobs[a:key].last_output = res.display
        endif
    else
        " nl模式下的解析，对\r进行切分, 如果设置了nr=1
        call s:AppendAsyncOutput(a:key, 'out', s:SplitAsyncOutput(subjob, a:msg))
    endif
endfunction

function! s:OnJobErr(key, ch, msg) abort
    " OnJobExit后仍可能收到OnJobOut和OnJobErr
    if !has_key(s:S_async_jobs, a:key) | return | endif

    let subjob = s:GetCurrSubjob(a:key)
    if subjob.mod ==# 'raw'
        " raw模式收到的chunk可能不完整，先拼行再处理
        let res = s:ExtractRawOutput(a:key, 'err', subjob.nr, a:msg)
        call s:AppendAsyncOutput(a:key, 'err', res.msgs)
        " 还没遇到分隔符的尾巴也要立刻显示出来，让m=2能看到实时进度
        if !empty(res.display)
            let s:S_async_jobs[a:key].last_output = res.display
        endif
    else
        call s:AppendAsyncOutput(a:key, 'err', s:SplitAsyncOutput(subjob, a:msg))
    endif
endfunction

" ========== Neovim job 回调适配 ==========
" Neovim 的 on_stdout/on_stderr 收到的是按 \n 拆分的行列表，最后一个元素可能是不完整行；
" raw 模式下直接把 data 用 \n 拼回原始 chunk，交给现有 raw 缓冲逻辑；
" nl 模式下自己维护未完结行缓冲，凑成完整行后再交给 OnJobOut/OnJobErr。
function! s:OnNvimOut(key, data) abort
    if !has_key(s:S_async_jobs, a:key) | return | endif
    let subjob = s:GetCurrSubjob(a:key)
    let chunk = join(a:data, "\n")
    if subjob.mod ==# 'raw'
        call s:OnJobOut(a:key, 0, chunk)
        return
    endif

    let buf = s:S_async_jobs[a:key].nvim_out_buf . chunk
    let parts = split(buf, "\n", 1)
    if buf =~# '\n$'
        let s:S_async_jobs[a:key].nvim_out_buf = ''
        if !empty(parts)
            call remove(parts, -1)
        endif
    elseif empty(parts)
        let s:S_async_jobs[a:key].nvim_out_buf = ''
    else
        let s:S_async_jobs[a:key].nvim_out_buf = remove(parts, -1)
    endif
    for part in parts
        " 和 Vim nl 模式保持一致：去掉 CRLF 行尾的 \r
        if part =~# '\r$'
            let part = substitute(part, '\r$', '', '')
        endif
        call s:OnJobOut(a:key, 0, part)
    endfor
endfunction

function! s:OnNvimErr(key, data) abort
    if !has_key(s:S_async_jobs, a:key) | return | endif
    let subjob = s:GetCurrSubjob(a:key)
    let chunk = join(a:data, "\n")
    if subjob.mod ==# 'raw'
        call s:OnJobErr(a:key, 0, chunk)
        return
    endif

    let buf = s:S_async_jobs[a:key].nvim_err_buf . chunk
    let parts = split(buf, "\n", 1)
    if buf =~# '\n$'
        let s:S_async_jobs[a:key].nvim_err_buf = ''
        if !empty(parts)
            call remove(parts, -1)
        endif
    elseif empty(parts)
        let s:S_async_jobs[a:key].nvim_err_buf = ''
    else
        let s:S_async_jobs[a:key].nvim_err_buf = remove(parts, -1)
    endif
    for part in parts
        if part =~# '\r$'
            let part = substitute(part, '\r$', '', '')
        endif
        call s:OnJobErr(a:key, 0, part)
    endfor
endfunction

function! s:OnNvimExit(key, job, code) abort
    if !has_key(s:S_async_jobs, a:key) | return | endif
    let subjob = s:GetCurrSubjob(a:key)
    " nl 模式把还没换行的尾巴刷出来
    if subjob.mod !=# 'raw'
        if !empty(s:S_async_jobs[a:key].nvim_out_buf)
            let line = substitute(s:S_async_jobs[a:key].nvim_out_buf, '\r$', '', '')
            let s:S_async_jobs[a:key].nvim_out_buf = ''
            call s:OnJobOut(a:key, a:job, line)
        endif
        if !empty(s:S_async_jobs[a:key].nvim_err_buf)
            let line = substitute(s:S_async_jobs[a:key].nvim_err_buf, '\r$', '', '')
            let s:S_async_jobs[a:key].nvim_err_buf = ''
            call s:OnJobErr(a:key, a:job, line)
        endif
    endif
    call s:OnJobClose(a:key, a:job)
    call s:OnJobExit(a:key, a:job, a:code)
endfunction

" 测试中发现exit_cb和close_cb的调用顺序并不是固定的，
" 但close_cb一定在所有数据回调之后，
" 所以收尾工作应该在close_cb和exit_cb都调用之后
function! s:OnJobClose(key, ch) abort
    " echom "!!!OnJobClose"
    " LogEvent('CLOSE')
    if !has_key(s:S_async_jobs, a:key) | return | endif
    if s:GetCurrSubjob(a:key).mod ==# 'raw'
        " close前先把raw缓冲里没换行的尾巴刷出来，避免丢最后一段输出
        call s:FlushRawOutput(a:key, 'out')
        call s:FlushRawOutput(a:key, 'err')
    endif
    let s:S_async_jobs[a:key].close_done = v:true
    call s:AsyncJobFinish(a:key)
endfunction

function! s:OnJobExit(key, job, code) abort
    " echom "!!!OnJobExit"
    " LogEvent('EXIT: ' .. code)

    if !has_key(s:S_async_jobs, a:key) | return | endif

    let s:S_async_jobs[a:key].job = a:job
    let s:S_async_jobs[a:key].exit_done = v:true
    let s:S_async_jobs[a:key].exit_code = a:code

    let curr_subjob = s:GetCurrSubjob(a:key)

    if s:S_async_jobs[a:key].state ==# 'uninit'
        let s:S_async_jobs[a:key].state = 'running'
        let curr_subjob.sts = 'running'
    endif

    " echom split(key)[0] .. " exit: " .. len(S_async_jobs[key].outs) .. " + " .. len(S_async_jobs[key].errs)

    call s:AsyncJobFinish(a:key)
endfunction

function! s:AsyncJobFinish(key) abort
    if !has_key(s:S_async_jobs, a:key) | return | endif

    let job = s:S_async_jobs[a:key]

    " exit_cb和close_cb都调用了才执行结束工作
    if !job.exit_done || !job.close_done | return | endif

    let curr_subjob = s:GetCurrSubjob(a:key)

    try
        if s:IsLastSubJob(a:key) || job.state ==# 'stopping'
            " 如果是最后一个subjob或发送了stopping信号才停止timer
            let timer = get(job, 'timer', -1)
            call s:StopTimer(timer, 'term')
            let job.timer = -1

            let timer2 = get(job, 'timer2', -1)
            call s:StopTimer(timer2, 'term')
            let job.timer2 = -1
        else
            " 否则暂停timer2，等下一个子任务启动再继续
            " 防止在有input输入等暂停操作时分批填充仍在运行
            " 从而打乱暂停前后的时序完整性
            let timer2 = get(job, 'timer2', -1)
            if timer2 != -1
                call timer_pause(timer2, 1)
            endif
        endif

        " 执行后期处理任务
        call s:AsyncJobDone(a:key, job.exit_code)
    finally
        " 如果是最后一个subjob或发送了停止命令清理整个AsyncJob
        if s:IsLastSubJob(a:key) || job.state ==# 'stopping'
            call remove(s:S_async_jobs, a:key)
            return
        endif

        " 更新状态
        let finish_type = job.state ==# 'stopping' ? 'xdone' : 'done'
        let job.state = finish_type
        let curr_subjob.sts = finish_type
        let ts_list = eval(curr_subjob.ts)
        let time = printf('%.1f', reltimefloat(reltime(ts_list)))
        let curr_subjob.te = time

        " 启动一个新的job执行后续任务
        if curr_subjob.m != '1'
            echo "Async-" . s:GetCurrSubjobProgram(a:key) . " running ... |"
        endif
        let subjob_id = job.subjob_id + 1
        call s:StartAsyncSubjob(a:key, subjob_id)

        " 下一个 subjob 已经启动，恢复 timer2
        let timer2 = get(job, 'timer2', -1)
        if timer2 != -1
            call timer_pause(timer2, 0)
        endif
    endtry
endfunction

function! s:AsyncJobDone(key, code) abort
    let subjob = s:GetCurrSubjob(a:key)

    if subjob.m != '1'
        echom "Async-" . s:GetCurrSubjobProgram(a:key) . " finish(" . string(a:code) . "). Processing data ..."
    endif

    " call EchoMsg(S_async_jobs[key].outs)
    " call EchoMsg(S_async_jobs[key].errs)

    call s:AsyncOutputProcess(a:key, a:code)
    let finish_type = s:S_async_jobs[a:key].state ==# 'stopping' ? ' xdone | ' : ' done | '
    let ts_list = eval(subjob.ts)
    let time = printf('%.1f', reltimefloat(reltime(ts_list)))

    if subjob.m != '1'
        echom "Async-" . s:GetCurrSubjobProgram(a:key) . finish_type . s:S_async_jobs[a:key].nouts . " outs + " . s:S_async_jobs[a:key].nerrs . ' errs | ' . time . 's'
    endif
endfunction

function! s:SetQuickfixList(title, lines, format, action) abort
    let n = strcharlen(a:title)
    let short_title = n > 100
        \ ? 'Async ' . strcharpart(a:title, 0, 30) . ' ... ' . strcharpart(a:title, n - 70, 70)
        \ : 'Async ' . a:title

    if !empty(a:format)
        call setqflist([], a:action, {
            \ 'title': short_title,
            \ 'lines': a:lines,
            \ 'efm': a:format
        \ })
    else
        call setqflist([], a:action, {
            \ 'title': short_title,
            \ 'items': map(copy(a:lines), {_, line -> {'text': line}})
        \ })
    endif
endfunction

" 填充前判断是否需要跟随quickfix底部
" - fol != 1: 不跟随
" - 当前subjob第一次填充: 总是跟随，避免旧quickfix窗口光标不在底部导致新任务不跟随
" - quickfix窗口未打开: 允许跟随（如果 o=1，本次填充会打开窗口并直接滚到底部）
" - quickfix窗口已打开: 只有光标位于最后一行时才跟随；
"   用户把光标往上移动到旧结果时不跟随，避免每次填充都被强行拉回底部
function! s:ShouldFollowQuickfixBottom(key) abort
    let subjob = s:GetCurrSubjob(a:key)
    if get(subjob, 'fol', '0') !=# '1'
        return v:false
    endif

    " 新job/subjob第一次填充：不管旧quickfix窗口停在哪里，都跟随到新列表底部
    if !s:S_async_jobs[a:key].qfx_filled
        return v:true
    endif

    let qfwin = getqflist({'winid': 0}).winid
    if qfwin == 0
        return v:true
    endif

    let qfsize = getqflist({'size': 0}).size
    if qfsize == 0
        return v:true
    endif

    let qfbuf = winbufnr(qfwin)
    let qflines = getbufinfo(qfbuf)[0].linecount
    " 用quickfix窗口里的光标位置判断，而不是视口是否覆盖到底部：
    " list很短、整屏都能显示完时，光标移到第一行但仍能看到最后一行，
    " 用视口判断会误以为用户还在底部。
    " 注意 getqflist({'idx': 0}).idx 在qf窗口内移动光标时不会更新，所以不能用它。
    return getcurpos(qfwin)[1] >= qflines
endfunction

" 填充后把quickfix窗口滚到最后一项
" 只有 should_follow 为 true 时才移动当前项，避免打断用户向上查看旧结果
function! s:FollowQuickfixBottom(key, should_follow) abort
    if !a:should_follow
        return
    endif
    if getqflist({'winid': 0}).winid == 0
        return
    endif
    let size = getqflist({'size': 0}).size
    if size > 0
        call setqflist([], 'a', {'idx': size})
    endif
endfunction

function! s:AsyncDataProcessRest(key, outs, errs) abort
    let subjob = s:GetCurrSubjob(a:key)
    let filled_outs = 0
    let filled_errs = 0

    if subjob.fil ==? 'err' && !empty(a:errs)
        call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, 'a')
        let filled_errs = len(a:errs)
    elseif subjob.fil ==? 'out' && !empty(a:outs)
        call s:SetQuickfixList(subjob.cmd, a:outs, subjob.fmt, 'a')
        let filled_outs = len(a:outs)
    elseif subjob.fil ==? 'all'
        if !empty(a:errs)
            call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, 'a')
            let filled_errs = len(a:errs)
        endif
        if !empty(a:outs)
            call s:SetQuickfixList(subjob.cmd, a:outs, subjob.fmt, 'a')
            let filled_outs = len(a:outs)
        endif
    elseif subjob.fil ==? 'asp'
        if !empty(a:outs)
            call s:SetQuickfixList(subjob.cmd, a:outs, subjob.fmt, 'a')
            let filled_outs = len(a:outs)
        endif
        if !empty(a:errs)
            " asp模式下outs和errs是分开的，如果outs非空，说明errs还没有填入
            if !empty(a:outs)
                call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, ' ')
            else
                call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, 'a')
            endif
            let filled_errs = len(a:errs)
        endif
    endif

    return {'n_outs': filled_outs, 'n_errs': filled_errs}
endfunction

function! s:AsyncOutputProcess(key, code) abort
    let subjob = s:GetCurrSubjob(a:key)

    if subjob.fil ==? 'none'
        return {'n_outs': 0, 'n_errs': 0}
    endif

    let errs = []
    let outs = []

    let nfe = len(s:S_async_jobs[a:key].errs)
    let nfo = len(s:S_async_jobs[a:key].outs)
    if !empty(subjob.fmt)
        " 如果指定了具体格式, 过滤空项
        " 注意filter会原地修改list内容，如果希望保留用copy
        let errs = filter(s:S_async_jobs[a:key].errs, '!empty(v:val)')
        let outs = filter(s:S_async_jobs[a:key].outs, '!empty(v:val)')

        let nfe -= len(errs)
        let nfo -= len(outs)
        if nfe > 0
            echom 'Filter ' . nfe . ' blank lines of errs.'
        endif
        if nfo > 0
            echom 'Filter ' . nfo . ' blank lines of outs.'
        endif
    else
        let errs = s:S_async_jobs[a:key].errs
        let outs = s:S_async_jobs[a:key].outs
    endif

    return s:AsyncDataProcess(a:key, outs, errs, a:code)
endfunction

" 分batch填充
function! s:AsyncOutputProcessBatch(key, code) abort
    let subjob = s:GetCurrSubjob(a:key)

    if subjob.fil ==? 'none' || subjob.bat == '0'
        return {'n_outs': 0, 'n_errs': 0}
    endif

    " 如果当前有多个job，分批填充也会出问题
    if len(s:S_async_jobs) > 1
        echom 'Warning: Use batch fill while has multi jobs!'
        call s:StopAsyncJobWithKey(a:key, 'term')
        return {'n_outs': 0, 'n_errs': 0}
    endif

    " 如果out/err分窗口填充也不支持
    if subjob.fil ==? 'asp'
        echom 'Warning: Use batch fill while has <fil=asp>!'
        call s:StopAsyncJobWithKey(a:key, 'term')
        return {'n_outs': 0, 'n_errs': 0}
    endif

    " 分批填充在o=1时才有意义
    " if subjob.o != '1'
    "     echom 'Warning: Use batch fill while <o!=1>!'
    "     StopAsyncJobWithKey(key, 'term')
    "     return {'n_outs': 0, 'n_errs': 0}
    " endif

    let errs = []
    let outs = []
    " 从output中取一个batch的数据，errs + outs <= batch
    if subjob.fil ==? 'err'
        " 从errs取batch
        let n = str2nr(subjob.bat)
        let n = min([max([n, 0]), len(s:S_async_jobs[a:key].errs)])
        let errs = n > 0 ? remove(s:S_async_jobs[a:key].errs, 0, n - 1) : []
    elseif subjob.fil ==? 'out'
        " 从outs取batch
        let n = str2nr(subjob.bat)
        let n = min([max([n, 0]), len(s:S_async_jobs[a:key].outs)])
        let outs = n > 0 ? remove(s:S_async_jobs[a:key].outs, 0, n - 1) : []
    elseif subjob.fil ==? 'all'
        " 从errs取batch
        let n = str2nr(subjob.bat)
        let n = min([max([n, 0]), len(s:S_async_jobs[a:key].errs)])
        let errs = n > 0 ? remove(s:S_async_jobs[a:key].errs, 0, n - 1) : []
        " ---------------------------------------
        " 从outs取剩余
        let n = str2nr(subjob.bat) - len(errs)
        let n = min([max([n, 0]), len(s:S_async_jobs[a:key].outs)])
        let outs = n > 0 ? remove(s:S_async_jobs[a:key].outs, 0, n - 1) : []
    endif

    let nfe = len(errs)
    let nfo = len(outs)
    if !empty(subjob.fmt)
        " 如果指定了具体格式, 过滤空项
        " 注意filter会原地修改list内容，如果希望保留用copy
        let errs = filter(errs, '!empty(v:val)')
        let outs = filter(outs, '!empty(v:val)')

        let nfe -= len(errs)
        let nfo -= len(outs)
        if nfe > 0
            echom 'Filter ' . nfe . ' blank lines of errs.'
        endif
        if nfo > 0
            echom 'Filter ' . nfo . ' blank lines of outs.'
        endif
    endif

    if empty(outs) && empty(errs)
        return {'n_outs': 0, 'n_errs': 0}
    endif

    return s:AsyncDataProcess(a:key, outs, errs, a:code)
endfunction

function! s:AsyncDataProcess(key, outs, errs, code) abort
    " var ts = reltime()

    let subjob = s:GetCurrSubjob(a:key)

    " 填充前先记录用户是否正在底部查看，填充后再决定是否滚到最后一项
    let follow_bottom = s:ShouldFollowQuickfixBottom(a:key)

    let max_fill = s:S_async_max_fill_first_time
    if empty(subjob.fmt)
        " 如果没有指定格式设置为最大值，即首次全部填充，因为速度是很快的
        let max_fill = 9223372036854775807
    endif

    " 如果当前有多个job，全部填充，防止等待用户决定加载剩余数据时
    " 后续的任务到来打乱时序，造成quickfix的混乱
    if len(s:S_async_jobs) > 1
        let max_fill = 9223372036854775807
    endif

    " 如果大于最大首次填充数，第一次只填充最大的一半，剩下的让用户决定是否继续填充
    " 因为10000条数据需要10s，会导致ui卡住，用户不知道发生了什么，体验很差
    let outs_fill_len = 0
    let errs_fill_len = 0
    let outs_bg = 0
    let errs_bg = 0
    let filled_len = 0
    let filled_outs = 0
    let filled_errs = 0

    let filled = v:false
    let act = s:S_async_jobs[a:key].qfx_filled ? 'a' : ' '
    if subjob.fil ==? 'err' && !empty(a:errs)
        let errs_fill_len = len(a:errs) > max_fill ? max_fill / 2 : len(a:errs)
        let errs_sub_list = slice(a:errs, errs_bg, errs_bg + errs_fill_len)
        call s:SetQuickfixList(subjob.cmd, errs_sub_list, subjob.fmt, act)
        let filled_errs = len(errs_sub_list)
        " 计算下次的
        let filled_len = errs_fill_len
        let errs_bg += errs_fill_len
        let errs_fill_len = len(a:errs) - errs_bg

        let filled = v:true
    elseif subjob.fil ==? 'out' && !empty(a:outs)
        let outs_fill_len = len(a:outs) > max_fill ? max_fill / 2 : len(a:outs)
        let outs_sub_list = slice(a:outs, outs_bg, outs_bg + outs_fill_len)
        call s:SetQuickfixList(subjob.cmd, outs_sub_list, subjob.fmt, act)
        let filled_outs = len(outs_sub_list)
        " 计算下次的
        let filled_len = outs_fill_len
        let outs_bg += outs_fill_len
        let outs_fill_len = len(a:outs) - outs_bg

        let filled = v:true
    elseif subjob.fil ==? 'all' && (!empty(a:errs) || !empty(a:outs))
        if (len(a:errs) + len(a:outs)) > max_fill
            " 这种情况二者之和只能是最大的一半
            let errs_fill_len = len(a:errs) > max_fill / 2 ? max_fill / 2 : len(a:errs)
            let errs_sub_list = slice(a:errs, errs_bg, errs_bg + errs_fill_len)
            call s:SetQuickfixList(subjob.cmd, errs_sub_list, subjob.fmt, act)
            let filled_errs = len(errs_sub_list)
            " outs补充那一半剩下的部分
            let outs_fill_len = max_fill / 2 - errs_fill_len
            let outs_fill_len = len(a:outs) < outs_fill_len ? len(a:outs) : outs_fill_len
            let outs_sub_list = slice(a:outs, outs_bg, outs_bg + outs_fill_len)
            call s:SetQuickfixList(subjob.cmd, outs_sub_list, subjob.fmt, 'a')
            let filled_outs = len(outs_sub_list)

            " 计算下次的
            let filled_len = errs_fill_len + outs_fill_len
            let errs_bg += errs_fill_len
            let errs_fill_len = len(a:errs) - errs_bg
            let outs_bg += outs_fill_len
            let outs_fill_len = len(a:outs) - outs_bg
        else
            " 这种情况说明二者全部填完
            call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, act)
            call s:SetQuickfixList(subjob.cmd, a:outs, subjob.fmt, 'a')
            let filled_errs = len(a:errs)
            let filled_outs = len(a:outs)
            let filled_len = len(a:errs) + len(a:outs)
        endif
        let filled = v:true
    elseif subjob.fil ==? 'asp'
        if (len(a:errs) + len(a:outs)) > max_fill
            " 这种情况二者之和只能是最大的一半
            let outs_fill_len = len(a:outs) > max_fill / 2 ? max_fill / 2 : len(a:outs)
            let outs_sub_list = slice(a:outs, outs_bg, outs_bg + outs_fill_len)
            if outs_fill_len > 0
                call s:SetQuickfixList(subjob.cmd, outs_sub_list, subjob.fmt, act)
                let filled_outs = len(outs_sub_list)
            endif

            " errs补充那一半剩下的部分
            let errs_fill_len = max_fill / 2 - outs_fill_len
            let errs_fill_len = len(a:errs) < errs_fill_len ? len(a:errs) : errs_fill_len
            let errs_sub_list = slice(a:errs, errs_bg, errs_bg + errs_fill_len)
            " 如果本次errs需要填，或者outs恰好填完errs下次还需要填
            if errs_fill_len > 0 || (len(a:outs) - outs_fill_len == 0 && len(a:errs) > 0)
                call s:SetQuickfixList(subjob.cmd, errs_sub_list, subjob.fmt, act)
                let filled_errs = len(errs_sub_list)
            endif

            " 计算下次的
            let filled_len = outs_fill_len + errs_fill_len
            let outs_bg += outs_fill_len
            let outs_fill_len = len(a:outs) - outs_bg
            let errs_bg += errs_fill_len
            let errs_fill_len = len(a:errs) - errs_bg
        else
            " 这种情况说明二者全部填完
            if !empty(a:outs)
                call s:SetQuickfixList(subjob.cmd, a:outs, subjob.fmt, act)
                let filled_outs = len(a:outs)
            endif
            if !empty(a:errs)
                call s:SetQuickfixList(subjob.cmd, a:errs, subjob.fmt, act)
                let filled_errs = len(a:errs)
            endif
            let filled_len = len(a:errs) + len(a:outs)
        endif
        if !empty(a:outs) || !empty(a:errs)
            let filled = v:true
        endif
    endif

    let s:S_async_jobs[a:key].qfx_filled = filled ? v:true : s:S_async_jobs[a:key].qfx_filled

    " var te = printf('%.1f', reltimefloat(reltime(ts)))
    " echom "AsyncDataProcess cost: " .. te .. 's'

    " 打开窗口
    if subjob.o == '1'  && filled && !s:S_async_jobs[a:key].qfx_opened
        botright copen
        let s:S_async_jobs[a:key].qfx_opened = v:true
    endif

    if outs_fill_len > 0 || errs_fill_len > 0
        let msg = "Async-" . split(subjob.cmd)[0] . ' finish(' . string(a:code) . ') | '
            \ . string(filled_len) . ' loaded, ' . '是否加载剩余 ' . string(outs_fill_len + errs_fill_len) . ' 行？'
        redraw

        let answer = tolower(trim(input(msg . ' (yes/no): ')))
        if answer == 'yes' || answer == 'y'
            echom "Async-" . split(subjob.cmd)[0] . " data processing ..."
            let outs_sub_list = slice(a:outs, outs_bg, outs_bg + outs_fill_len)
            let errs_sub_list = slice(a:errs, errs_bg, errs_bg + errs_fill_len)
            let rest = s:AsyncDataProcessRest(a:key, outs_sub_list, errs_sub_list)
            let filled_outs += rest.n_outs
            let filled_errs += rest.n_errs
        endif

        " var choice = confirm(msg, "&Yes\n&No", 1)
        " if choice == 1
        "     echom "Async-" .. split(subjob.cmd)[0] .. " data processing ..."
        "     var outs_sub_list = slice(outs, outs_bg, outs_bg + outs_fill_len)
        "     var errs_sub_list = slice(errs, errs_bg, errs_bg + errs_fill_len)
        "     call AsyncDataProcessRest(key, outs_sub_list, errs_sub_list)
        " endif
    endif

    if filled
        call s:FollowQuickfixBottom(a:key, follow_bottom)
    endif

    return {'n_outs': filled_outs, 'n_errs': filled_errs}
endfunction

function! s:EchoMsg(lines) abort
    for line in a:lines
        echom line
    endfor
endfunction

let s:S_log_seq = 0
function! s:LogEvent(msg) abort
    let log_dir = expand('~/logs/vim')
    if !isdirectory(log_dir)
        call mkdir(log_dir, 'p')
    endif

    " var time = strftime('%H:%M:%S')
    " writefile([time .. ' ' .. msg], log_dir .. '/vim-async.log', 'a')

    " 获取微秒精度的时间差
    let us = float2nr(reltimefloat(reltime()) * 1000000)
    let s:S_log_seq += 1
    " 格式：序号 | 微秒 | 事件
    let line = printf('[%05d] [%d] %s', s:S_log_seq, us, a:msg)
    call writefile([line], log_dir . '/vim-async.log', 'a')
endfunction
" }}}

" ==========async quickfix高亮处理========== {{{
augroup AsyncHighlight
    autocmd!
    autocmd BufWinEnter * call <SID>AsyncHighlight()
augroup END

function! s:AsyncHighlight() abort
    if &buftype != 'quickfix'
        return
    endif

    " location list 的 buftype 也是 quickfix，额外排除
    if getwininfo(win_getid())[0].loclist
        return
    endif

    " 先清除残留配色
    " call clearmatches()
    for id in get(w:, 'async_highlight_ids', [])
        " match 可能已被其他操作清除，删除失败不能中断 Async 的 quickfix 填充
        try
            call matchdelete(id)
        catch
            " ignore stale match id
        endtry
    endfor
    let w:async_highlight_ids = []

    let title = getqflist({'title': 0}).title
    " echom 'quickfix title: ' .. title

    " 根据不同命令设置不同颜色高亮
    try
        if title =~# '^Async git'
            call s:AsyncHighlight_git(title)
        endif
    catch
        " 高亮失败不能影响 Async 正常完成
    endtry
endfunction

" ==========git highlight========== {{{
function! s:AsyncHighlight_git(cmd) abort
    if a:cmd !~# '^Async git \%(diff\|log\|show\|status\|branch\)\%(\s\|$\)'
        return
    endif

    " 普通输出以 || 开头；--graph 会在正文前插入 *、|、/、\ 等字符。
    let prefix = '^||\s*'
    if a:cmd =~# '\%(^\|\s\)--graph\%(\s\|=\|$\)'
        let prefix = '^||\s*\%([*|/\\]\s*\)*'
    endif

    " Diff
    highlight default qfDiffAdd     ctermfg=green  guifg=#98c379
    highlight default qfDiffDelete  ctermfg=red    guifg=#e06c75
    highlight default qfDiffChange  ctermfg=yellow guifg=#e5c07b
    highlight default qfDiffText    ctermfg=blue   guifg=#61afef
    highlight default qfDiffTitle   ctermfg=cyan   guifg=#56b6c2
    highlight default qfDiffComment ctermfg=gray   guifg=#5c6370

    " Log
    highlight default qfGitCommit   ctermfg=yellow  guifg=#e5c07b
    highlight default qfGitMeta     ctermfg=cyan    guifg=#56b6c2
    highlight default qfGitMessage  ctermfg=white   guifg=#abb2bf
    highlight default qfGitRef      ctermfg=magenta guifg=#c678dd
    highlight default qfGitStat     ctermfg=gray    guifg=#5c6370

    " Status：按所在区块配色，而不是按 modified/deleted 等字样配色。
    highlight default qfGitStatusBranch   ctermfg=cyan  guifg=#56b6c2
    highlight default qfGitStatusHeader   ctermfg=yellow guifg=#e5c07b
    highlight default qfGitStatusStaged   ctermfg=green guifg=#98c379
    highlight default qfGitStatusUnstaged ctermfg=red   guifg=#e06c75
    highlight default qfGitStatusClean    ctermfg=green guifg=#98c379
    highlight default qfGitStatusHint     ctermfg=gray  guifg=#5c6370

    " Branch
    highlight default qfGitBranchCurrent  ctermfg=green   guifg=#98c379 cterm=bold gui=bold
    highlight default qfGitBranchHead     ctermfg=yellow  guifg=#e5c07b cterm=bold gui=bold
    highlight default qfGitBranchLocal    ctermfg=cyan    guifg=#56b6c2
    highlight default qfGitBranchRemote   ctermfg=magenta guifg=#c678dd
    highlight default qfGitBranchTracking ctermfg=yellow  guifg=#e5c07b
    highlight default qfGitBranchGone     ctermfg=red     guifg=#e06c75
    highlight default qfGitBranchAhead    ctermfg=green   guifg=#98c379
    highlight default qfGitBranchBehind   ctermfg=red     guifg=#e06c75
    highlight default qfGitBranchHash     ctermfg=yellow  guifg=#e5c07b
    highlight default qfGitBranchMessage  ctermfg=white   guifg=#abb2bf
    highlight default qfGitBranchInfo     ctermfg=gray    guifg=#5c6370

    " git diff --check：错误说明及对应的新增行
    highlight default qfGitCheckError    ctermfg=red    guifg=#e06c75
    highlight default qfGitCheckLocation ctermfg=yellow guifg=#e5c07b
    highlight default qfGitCheckWhitespace guibg=#e06c75 ctermbg=red

    if a:cmd =~# '^Async git diff\%(\s\|$\)' && a:cmd =~# '\%(^\|\s\)--check\%(\s\|$\)'
        " 例如 file.cpp:12: trailing whitespace.
        call add(w:async_highlight_ids, matchadd('qfGitCheckError', prefix . '.\+:\d\+:.*'))
        call add(w:async_highlight_ids, matchadd('qfGitCheckLocation', prefix . '.\+:\d\+:', 20))

        " 例如 +some text   ：先将新增行染绿
        call add(w:async_highlight_ids, matchadd('qfDiffAdd', prefix . '+.*'))

        " 再用更高优先级把行尾空格或 Tab 染红；
        " \zs 确保只给空白本身上色。
        call add(w:async_highlight_ids, matchadd('qfGitCheckWhitespace', prefix . '+.\{-}\zs[ \t]\+$', 30))
        return
    endif

    if a:cmd =~# '^Async git status\%(\s\|$\)'
        let section = ''

        for lnum in range(1, line('$'))
            let textline = getline(lnum)
            if textline !~# '^||'
                continue
            endif

            let text = trim(strpart(textline, 2))
            let group = ''

            if text =~# '^Changes to be committed:'
                let section = 'staged'
                let group = 'qfGitStatusHeader'
            elseif text =~# '^\%(Changes not staged for commit:\|Unmerged paths:\)'
                let section = 'unstaged'
                let group = 'qfGitStatusHeader'
            elseif text =~# '^Untracked files:'
                let section = 'untracked'
                let group = 'qfGitStatusHeader'
            elseif text =~# '^\%(On branch \|Your branch \)'
                let section = ''
                let group = 'qfGitStatusBranch'
            elseif text =~# '^\%(nothing to commit\|working tree clean\)'
                let section = ''
                let group = 'qfGitStatusClean'
            elseif text =~# '^(\?use '
                let group = 'qfGitStatusHint'
            elseif text !=# ''
                if section ==# 'staged'
                    let group = 'qfGitStatusStaged'
                elseif section ==# 'unstaged' || section ==# 'untracked'
                    let group = 'qfGitStatusUnstaged'
                endif
            endif

            if group !=# ''
                call add(w:async_highlight_ids,
                    \ matchaddpos(group, [[lnum, 1, strlen(textline)]]))
            endif
        endfor
        return
    endif

    if a:cmd =~# '^Async git branch\%(\s\|$\)'
        " --show-current：只有一行分支名
        if a:cmd =~# '\%(^\|\s\)--show-current\%(\s\|$\)'
            call add(w:async_highlight_ids, matchadd('qfGitBranchCurrent', prefix . '\zs\S\+', 35))
            return
        endif

        " 当前分支：* main；detached HEAD：(HEAD detached at ...)
        call add(w:async_highlight_ids, matchadd('qfGitBranchHead',
            \ prefix . '\* \zs(\%(HEAD detached\|no branch\).*)', 40))
        call add(w:async_highlight_ids, matchadd('qfGitBranchCurrent',
            \ prefix . '\* \zs\S\+', 35))

        " 远端分支：git branch -a 显示 remotes/...；git branch -r 显示 origin/...
        call add(w:async_highlight_ids, matchadd('qfGitBranchRemote',
            \ prefix . '\zsremotes/\S\+', 20))
        if a:cmd =~# '\%(^\|\s\)-\%(-remotes\|r\)\%(\s\|$\)'
            call add(w:async_highlight_ids, matchadd('qfGitBranchRemote',
                \ prefix . '\zs\S\+', 18))
        endif

        " 本地分支：排除当前的 * 行和 remotes/ 行
        call add(w:async_highlight_ids, matchadd('qfGitBranchLocal',
            \ prefix . '\zs\%(\* \|remotes/\)\@!\S\+', 10))

        " -vv：短哈希、tracking 信息、ahead/behind/gone、提交说明
        call add(w:async_highlight_ids, matchadd('qfGitBranchHash',
            \ prefix . '\%(\* \)\?\S\+\s\+\zs\x\{7,64\}\ze\s', 22))
        call add(w:async_highlight_ids, matchadd('qfGitBranchGone',
            \ prefix . '\%(\* \)\?\S\+\s\+\x\{7,64\}\s\+\zs\[[^]]*gone[^]]*\]', 32))
        call add(w:async_highlight_ids, matchadd('qfGitBranchBehind',
            \ prefix . '\%(\* \)\?\S\+\s\+\x\{7,64\}\s\+\zs\[[^]]*behind[^]]*\]', 31))
        call add(w:async_highlight_ids, matchadd('qfGitBranchAhead',
            \ prefix . '\%(\* \)\?\S\+\s\+\x\{7,64\}\s\+\zs\[[^]]*ahead[^]]*\]', 30))
        call add(w:async_highlight_ids, matchadd('qfGitBranchTracking',
            \ prefix . '\%(\* \)\?\S\+\s\+\x\{7,64\}\s\+\zs\[[^]]*\]', 25))

        " remotes/origin/HEAD -> origin/main 的箭头与目标
        call add(w:async_highlight_ids, matchadd('qfGitBranchInfo',
            \ prefix . '.\{-}\zs->\ze\s\+\S\+', 24))
        call add(w:async_highlight_ids, matchadd('qfGitBranchRemote',
            \ prefix . '.\{-}->\s\+\zs\S\+', 24))

        " -vv 的提交说明（-v/--verbose 都会出现短哈希）
        call add(w:async_highlight_ids, matchadd('qfGitBranchMessage',
            \ prefix . '\%(\* \)\?\S\+\s\+\x\{7,64\}\s\+\zs\S.*', 5))
        return
    endif

    " 普通及合并提交的 diff 头
    call add(w:async_highlight_ids, matchadd('qfDiffText',
        \ prefix . 'diff --\%(git\|cc\|combined\) .*'))

    " 补丁增删行、hunk 头（同时涵盖 @@ 和 @@@）
    call add(w:async_highlight_ids, matchadd('qfDiffAdd',
        \ prefix . '+.*'))
    call add(w:async_highlight_ids, matchadd('qfDiffDelete',
        \ prefix . '-.*'))
    call add(w:async_highlight_ids, matchadd('qfDiffChange',
        \ prefix . '@@.*'))

    " 文件头优先级高于普通 +/- 行
    call add(w:async_highlight_ids, matchadd('qfDiffTitle',
        \ prefix . '\%(---\|+++\) .*', 20))

    " 文件模式、重命名、复制、二进制补丁等信息
    call add(w:async_highlight_ids, matchadd('qfDiffComment',
        \ prefix . '\%(index \|new file mode \|deleted file mode \|old mode \|new mode \|similarity index \|dissimilarity index \|rename from \|rename to \|copy from \|copy to \|Binary files \|Binary file \|GIT binary patch\|literal \d\+\|delta \d\+\|Submodule \).*'))

    " 文件末尾没有换行符
    call add(w:async_highlight_ids, matchadd('qfDiffComment',
        \ prefix . '\\ No newline at end of file'))

    " git log / git show：提交头和元信息
    call add(w:async_highlight_ids, matchadd('qfGitCommit',
        \ prefix . 'commit \x\{7,64\}.*'))
    call add(w:async_highlight_ids, matchadd('qfGitMeta',
        \ prefix . '\%(Author:\|Date:\|Merge:\|Commit:\|CommitDate:\|AuthorDate:\).*'))

    " --oneline：仅高亮开头的短哈希
    call add(w:async_highlight_ids, matchadd('qfGitCommit',
        \ prefix . '\x\{7,64\}\ze\s'))

    " --decorate：高亮提交头或 oneline 中的引用
    call add(w:async_highlight_ids, matchadd('qfGitRef',
        \ prefix . 'commit \x\{7,64\}\s\+\zs([^)]*)', 20))
    call add(w:async_highlight_ids, matchadd('qfGitRef',
        \ prefix . '\x\{7,64\}\s\+\zs([^)]*)', 20))

    " 默认 git log 格式中缩进四格的提交说明
    call add(w:async_highlight_ids, matchadd('qfGitMessage',
        \ prefix . ' \{4}\S.*'))

    " --stat / --shortstat：整行灰色
    call add(w:async_highlight_ids, matchadd('qfGitStat',
        \ prefix . '.\{-} |\s*\%(\d\+\|Bin\).*'))
    call add(w:async_highlight_ids, matchadd('qfGitStat',
        \ prefix . '\d\+ files\? changed.*'))
endfunction
" }}}
" }}}

" ==========timer tick进度状态========== {{{
function! s:UpdateTickCtr() abort
    " 更新最大最小值
    let ids = map(values(s:S_async_jobs), 'v:val.id')
    let s:S_async_tick_ctr.min_id = min(ids)
    let s:S_async_tick_ctr.max_id = max(ids)
    " 限制范围
    if s:S_async_tick_ctr.loop_id < min(ids)
        let s:S_async_tick_ctr.loop_id = min(ids)
    endif
    if s:S_async_tick_ctr.loop_id > max(ids)
        let s:S_async_tick_ctr.loop_id = max(ids)
    endif
    " 如果当前loop_id不等于任何一个任务id就更新它
    if index(ids, s:S_async_tick_ctr.loop_id) < 0
        let s:S_async_tick_ctr.loop_id = ids[0]
    endif
endfunction

function! s:PauseAsyncTick(timems) abort
    let s:S_async_tick_ctr.timeout = a:timems
    let s:S_async_tick_ctr.start_time = string(reltime())
endfunction

function! s:AsyncTickFillQuickfixWithBatch(key, timer) abort
    if !has_key(s:S_async_jobs, a:key)
        return
    endif

    " mode() ==# 'c' 表示正在命令行模式
    " 或者 getcmdline() 非空表示已经在输入内容
    if mode() ==# 'c' || !empty(getcmdline())
        return
    endif

    " 暂停控制
    if s:S_async_tick_ctr.timeout > 0
        return
    endif

    " 如果指定了分批填充
    if s:GetCurrSubjob(a:key).bat != '0'
        call s:AsyncOutputProcessBatch(a:key, 0)
    endif
endfunction

function! s:AsyncTick(key, timer) abort
    " stop and remove后可能仍然收到回调
    if !has_key(s:S_async_jobs, a:key)
        return
    endif

    " screen has scrolled for messages
    if state('s') != ''
        return
    endif

    " mode() ==# 'c' 表示正在命令行模式
    " 或者 getcmdline() 非空表示已经在输入内容
    if mode() ==# 'c' || !empty(getcmdline())
        return
    endif

    " 暂停控制
    if s:S_async_tick_ctr.timeout > 0
        let st_list = eval(s:S_async_tick_ctr.start_time)
        let time_ms = float2nr(reltimefloat(reltime(st_list)) * 1000)
        if time_ms < s:S_async_tick_ctr.timeout
            return
        else
            let s:S_async_tick_ctr.timeout = 0
        endif
    endif

    " ==================================================================
    " 每个job都有一个timer，如果不加控制地更新状态
    " 不同job的信息会在命令快速交替显示，效果很差
    " 引入轮询循环控制，每个job完成一个循环显示后才切换到下一个job的显示
    " S_async_tick_ctr做的就是这件事
    " ------------------------------------------------------------------
    " echom "min_id: " .. S_async_tick_ctr.min_id
    "              \ .. " max_id: " .. S_async_tick_ctr.max_id
    "              \ .. " loop_id:" .. S_async_tick_ctr.loop_id
    "              \ .. " max_loop_times:" .. S_async_tick_ctr.max_loop_times
    "              \ .. " curr_loop_times:" .. S_async_tick_ctr.curr_loop_times
    "              \ .. " static_count:" .. S_async_tick_ctr.static_count

    " 如果不是当前循环id
    " TODO 多测下，似乎有卡住的bug!!!
    if s:S_async_tick_ctr.loop_id != s:S_async_jobs[a:key].id
        let s:S_async_tick_ctr.static_count += 1
        if s:S_async_tick_ctr.static_count > len(s:S_async_jobs)
            " 如何很久没有变化了，更新一下防止其中一个退出导致无法驱动loop
            call s:UpdateTickCtr()
        endif
        return
    endif

    " 驱动一次更新
    let s:S_async_tick_ctr.static_count = 0
    call s:UpdateTickCtr()

    " 当前id循环结束，切换到下一个循环id
    let s:S_async_tick_ctr.curr_loop_times += 1
    if s:S_async_tick_ctr.curr_loop_times == s:S_async_tick_ctr.max_loop_times - 1
        let s:S_async_tick_ctr.curr_loop_times = 0
        let s:S_async_tick_ctr.loop_id += 1
        if s:S_async_tick_ctr.loop_id > s:S_async_tick_ctr.max_id
            let s:S_async_tick_ctr.loop_id = s:S_async_tick_ctr.min_id
        endif
    endif
    " ==================================================================

    " 执行一次状态更新
    let chars = ['|', '/', '-', '\']

    " S_async_jobs[key].prog_idx = (S_async_jobs[key].prog_idx + 1) % len(chars)
    " 在timer的回调中，echo后面不要有任何代码，否则光标会闪烁!!!
    " if GetCurrSubjob(key).m
    "     echo 'Async-' .. GetCurrSubjobProgram(key) .. ' running ... ' .. chars[S_async_jobs[key].prog_idx]
    " endif

    let s:S_async_tick_ctr.index = (s:S_async_tick_ctr.index + 1) % len(chars)
    " 在timer的回调中，echo后面不要有任何代码，否则光标会闪烁!!!

    let extra_msg = s:GetCurrSubjob(a:key).m == '2' ? s:GetLastItemOfOutput(a:key, ' | ') : ""
    if s:GetCurrSubjob(a:key).m != '1'
        let msg = 'Async-' . s:GetCurrSubjobProgram(a:key) . ' running ... ' . chars[s:S_async_tick_ctr.index] . extra_msg
        " 限制进度消息在一行内，消息过长时 Vim/Neovim 会弹出 Press ENTER 提示
        " showcmd 会占用命令行右侧约11列（Neovim 实测），宽度需要预留这部分空间
        let maxwidth = &columns - (&showcmd ? 12 : 2)
        echo s:TruncateDisplay(msg, max([1, maxwidth]))
    endif
endfunction

function! s:GetLastItemOfOutput(key, prefix) abort
    let last = get(s:S_async_jobs[a:key], 'last_output', '')
    if empty(last)
        return ''
    endif
    return a:prefix . last
endfunction

" 限制消息显示宽度：保留开头（程序名前缀 + last_output 开头），裁掉超长末尾
" 避免 echo 整行超过终端宽度时 Vim/Neovim 触发 hit-enter 提示
function! s:TruncateDisplay(text, maxwidth) abort
    if a:maxwidth <= 0 || strdisplaywidth(a:text) <= a:maxwidth
        return a:text
    endif

    " 先按字符数截断，再按显示宽度收紧，以正确处理中文等宽字符
    let shown = strcharpart(a:text, 0, a:maxwidth)
    while !empty(shown) && strdisplaywidth(shown) > a:maxwidth
        let shown = strcharpart(shown, 0, strchars(shown) - 1)
    endwhile
    return shown
endfunction
" }}}

" ==========async的停止========== {{{
function! s:StopTimer(timer, stop_way) abort
    " 1. 检查 timer 是否存在且有效
    if a:timer == -1
        return
    endif

    " 2. 检查 timer 是否还在运行, 停止它
    try
        call timer_stop(a:timer)
    catch
        echohl ErrorMsg
        echomsg v:exception
        echohl None
    endtry
endfunction

function! s:StopJob(job, stop_way) abort
    " 1. 检查 job 是否存在且有效
    if a:job is v:null
        return
    endif

    " 2. 检查 job 是否还在运行, 停止它
    try
        if has('nvim')
            " Neovim 没有 job_status/job_stop，jobstop 对已退出 job 会报错，静默忽略
            silent! call jobstop(a:job)
        elseif job_status(a:job) ==# 'run'
            call job_stop(a:job, a:stop_way)
        endif
    catch
        echohl ErrorMsg
        echomsg v:exception
        echohl None
    endtry
endfunction

function! s:StopAsyncJob(async_job, stop_way) abort
    if empty(a:async_job)
        return
    endif

    let a:async_job.state = 'stopping'

    " 停止timer
    let timer = get(a:async_job, 'timer', -1)
    call s:StopTimer(timer, a:stop_way)
    let a:async_job.timer = -1

    let timer2 = get(a:async_job, 'timer2', -1)
    call s:StopTimer(timer2, a:stop_way)
    let a:async_job.timer2 = -1

    " 停止job
    let job = get(a:async_job, 'job', v:null)
    call s:StopJob(job, a:stop_way)
    let a:async_job.job = v:null

    " 清理字典条目, 不需要在这里清理，exit callback通常会执行，哪怕是kill
    " call remove(S_async_jobs, key)
endfunction

function! s:FindAsyncJobById(id) abort
    for [key, data] in items(s:S_async_jobs)
        if data.id ==# a:id
            return data
        endif
    endfor
    return {}
endfunction

function! s:StopAsyncJobAll(stop_way) abort
    for [key, data] in items(s:S_async_jobs)
        call s:StopAsyncJob(data, a:stop_way)
    endfor
endfunction

function! s:StopAsyncJobWithId(id, stop_way) abort
    let async_job = s:FindAsyncJobById(a:id)
    call s:StopAsyncJob(async_job, a:stop_way)
endfunction

function! s:StopAsyncJobWithKey(key, stop_way) abort
    if !has_key(s:S_async_jobs, a:key)
        echom 'key: ' . a:key . ' not found'
        return
    endif
    call s:StopAsyncJob(s:S_async_jobs[a:key], a:stop_way)
endfunction

function! s:StopAsyncJobWithName(name, stop_way) abort
    for [key, data] in items(s:S_async_jobs)
        let program = s:GetCurrSubjobProgram(key)
        if program ==# a:name
            call s:StopAsyncJob(data, a:stop_way)
        endif
    endfor
endfunction

function! s:ExtractStopKey(args) abort
  let key = ''
  let rest = a:args

  " 双引号：支持 \" 和 \\，其余反斜杠原样
  let dpat = '\%(^\|\s\)--key="\(\%(\\.\|[^"\\]\)*\)"'
  let m = matchlist(a:args, dpat)
  if !empty(m)
      let key = substitute(m[1], '\\\(["\\]\)', '\1', 'g')
      return {'key': key, 'rest': substitute(a:args, dpat, '', ''), 'quoted': v:true}
  endif

  " 单引号：内容原样
  let spat = '\%(^\|\s\)--key=''\([^'']*\)'''
  let m = matchlist(a:args, spat)
  if !empty(m)
      return {'key': m[1], 'rest': substitute(a:args, spat, '', ''), 'quoted': v:true}
  endif

  " 可选：兼容单词裸值（不舍空格的旧写法）
  let bpat = '\%(^\|\s\)--key=\(\S\+\)'
  let m = matchlist(a:args, bpat)
  if !empty(m)
      return {'key': m[1], 'rest': substitute(a:args, bpat, '', ''), 'quoted': v:false}
  endif

  return {'key': '', 'rest': rest, 'quoted': v:false}
endfunction

function! s:AsyncStop(args) abort
    let t = s:ExtractStopKey(a:args)
    let key = t.key
    let rest = t.rest

    let id = matchstr(rest, '\%(^\|\s\)--id=\zs\S\+')
    let name = matchstr(rest, '\%(^\|\s\)--name=\zs\S\+')
    let stop_way = matchstr(rest, '\%(^\|\s\)--stop-way=\zs\S\+')

    if empty(stop_way)
        let stop_way = 'term'
    endif

    if !empty(id)
        call s:StopAsyncJobWithId(str2nr(id), stop_way)
    endif

    if !empty(key)
        call s:StopAsyncJobWithKey(key, stop_way)
    endif

    if !empty(name)
        call s:StopAsyncJobWithName(name, stop_way)
    endif

    if index(split(rest), '--all') >= 0
        call s:StopAsyncJobAll(stop_way)
    endif
endfunction

" 定义补全函数
function! s:AsyncStopComplete(arglead, cmdline, cursorpos) abort
    " 检查是否正在补全 --stop-way= 的值
    if a:arglead =~# '^--stop-way='
        " 提取 = 后面的部分（用户已经输入的值前缀，比如 'k'）
        let prefix = substitute(a:arglead, '^--stop-way=', '', '')
        let stop_ways = ['term', 'hup', 'int', 'quit', 'kill']
        " 过滤出匹配的项
        let matches = filter(copy(stop_ways), {_, v -> stridx(v, prefix) == 0})
        " 【关键】把前缀拼回去，返回完整的参数
        return map(matches, '"--stop-way=" . v:val')
    endif
    " 否则补全选项名
    let options = ['--all', '--id=', '--key=', '--name=', '--stop-way=']
    return filter(copy(options), {_, v -> stridx(v, a:arglead) == 0})
endfunction
" }}}

" ==========async 命令参数处理========== {{{
" 根据命令获取默认参数的subjob
function! s:GetDefaultSubJob(cmd, last) abort
    let default_job = {
        \ 'org': '',
        \ 'cmd': a:cmd,
        \ 'len': string(strchars(a:cmd)),
        \ 'fmt': '',
        \ 'fil': 'all',
        \ 'bat': '0',
        \ 'fol': '0',
        \ 'env': '',
        \ 'mod': 'nl',
        \ 'o': '0',
        \ 'm': '2',
        \ 'nr': '1',
        \ 'ts': '',
        \ 'te': '',
        \ 'nouts': 0,
        \ 'nerrs': 0,
        \ 'sts': 'uninit'
        \ }

    let program = split(a:cmd)[0]
    if program ==# 'grep'
        let default_job.fmt = '%f:%l:%m'
        let default_job.fil = 'out'
        let default_job.o = a:last ? '1' : default_job.o
    elseif program ==# 'rg'
        let default_job.fmt = '%f:%l:%c:%m'
        let default_job.fil = 'out'
        let default_job.o = a:last ? '1' : default_job.o
    elseif program ==# 'git'
        if a:cmd ==# 'git diff --check'
            let default_job.fmt = '%f:%l:%m'
        endif
        if a:cmd =~# '--progress'
            let default_job.m = '2'
            let default_job.mod = 'raw'
            let default_job.bat = '-1'
            let default_job.fol = '1'
        endif
        if a:cmd ==# 'git --version'
            let default_job.m = a:last ? '1' : default_job.m
        else
            let default_job.o = a:last ? '1' : default_job.o
        endif
    endif

    return default_job
endfunction

" 将async命令的参数解析成subjobs
function! s:ParseAsyncArgs(args, subcmd) abort
    let nospr = a:subcmd ==# 'Asyncx'
    let cmdlist = s:SplitAsyncArgs(a:args, nospr)
    let subjobs = []

    for i in range(len(cmdlist))
        let last = (i == len(cmdlist) - 1)
        let cmd = cmdlist[i]
        " 获取默认参数的subjob
        let subjob = s:GetDefaultSubJob(cmd.cmd, last)

        " 从设置的命令更新参数
        let org = empty(cmd.pre_cmd) ? cmd.cmd : cmd.pre_cmd . ' ' . cmd.cmd
        let cmd_ctr = s:GetCtrFromPrecmd(cmd.pre_cmd)
        " ---------------------------------------------
        let subjob.org = org
        let subjob.cmd = cmd.cmd
        let subjob.len = string(strchars(cmd.cmd))
        if !empty(cmd_ctr.fmt)
            let subjob.fmt = cmd_ctr.fmt
        endif
        if !empty(cmd_ctr.fil)
            let subjob.fil = cmd_ctr.fil
            if cmd_ctr.fil !=# 'none'
                \ && cmd_ctr.fil !=# 'out'
                \ && cmd_ctr.fil !=# 'err'
                \ && cmd_ctr.fil !=# 'all'
                \ && cmd_ctr.fil !=# 'asp'
                echom "Warning: only support fil=[none/out/err/all/asp], but is " . subjob.fil
            endif
        endif
        if !empty(cmd_ctr.env)
            let subjob.env = cmd_ctr.env
        endif
        if !empty(cmd_ctr.mod)
            let subjob.mod = cmd_ctr.mod
            if cmd_ctr.mod !=# 'nl' && cmd_ctr.mod !=# 'raw'
                echom "Warning: only support mod=[nl/raw], but is " . subjob.mod
            endif
        endif
        if !empty(cmd_ctr.o)
            let subjob.o = cmd_ctr.o
        endif
        if !empty(cmd_ctr.m)
            let subjob.m = cmd_ctr.m
        endif
        if !empty(cmd_ctr.nr)
            let subjob.nr = cmd_ctr.nr
        endif
        if !empty(cmd_ctr.bat)
            let subjob.bat = cmd_ctr.bat
        endif
        if !empty(cmd_ctr.fol)
            let subjob.fol = cmd_ctr.fol
            if cmd_ctr.fol !=# '0' && cmd_ctr.fol !=# '1'
                echom "Warning: only support fol=[0/1], but is " . subjob.fol
            endif
        endif

        " 分批填充size约束
        if subjob.bat == '-1'
            let subjob.bat = string(s:S_async_batch_size)
        endif
        if str2nr(subjob.bat) > s:S_async_max_fill_first_time
            let subjob.bat = string(s:S_async_max_fill_first_time)
        endif

        " 加入到列表
        call add(subjobs, subjob)
    endfor

    return subjobs
endfunction

" 从<...|...>中解析出fmt、o等参数
function! s:GetCtrFromPrecmd(pre_cmd) abort
    let cmd_ctr = {'fmt': '', 'fil': '', 'bat': '', 'fol': '', 'env': '', 'mod': '', 'o': '', 'm': '', 'nr': '', 'len': ''}

    if a:pre_cmd !~# '^<.*>$'
        return cmd_ctr
    endif

    " 去掉首尾的 < >
    let content = strcharpart(a:pre_cmd, 1, strchars(a:pre_cmd) - 2)

    for field in split(content, '|', 1)
        if field =~# '^fmt='
            let cmd_ctr.fmt = strpart(field, strlen('fmt='))
        elseif field =~# '^fil='
            let cmd_ctr.fil = strpart(field, strlen('fil='))
        elseif field =~# '^bat='
            let cmd_ctr.bat = strpart(field, strlen('bat='))
        elseif field =~# '^fol='
            let cmd_ctr.fol = strpart(field, strlen('fol='))
        elseif field =~# '^env='
            let cmd_ctr.env = strpart(field, strlen('env='))
        elseif field =~# '^mod='
            let cmd_ctr.mod = strpart(field, strlen('mod='))
        elseif field =~# '^o='
            let cmd_ctr.o = strpart(field, strlen('o='))
        elseif field =~# '^m='
            let cmd_ctr.m = strpart(field, strlen('m='))
        elseif field =~# '^nr='
            let cmd_ctr.nr = strpart(field, strlen('nr='))
        elseif field =~# '^len='
            let cmd_ctr.len = strpart(field, strlen('len='))
        endif
    endfor

    return cmd_ctr
endfunction

function! s:FindNextSpr(str, i, total, spr) abort
    let e = a:i
    while e < a:total && strcharpart(a:str, e, 1) !=# a:spr
        let e += 1
    endwhile
    let len = e - a:i

    if len <= 0 || a:i + len > a:total
        throw 'FindNextSpr: len 无效或命令长度不足'
    endif

    let content = strcharpart(a:str, a:i, len)
    let steps = len + 1
    let content = trim(content)

    return {'c': content, 'l': strchars(content), 'n': steps}
endfunction

" 分割async命令参数 [{pre_cmd=<...> cmd=...}]
" 如: Async <len=42> find . -name "*.cpp" -print > cscope.files | <len=31|fmt=%f:%l:%m,%f:%l:%c:%m|o=1> cscope -b -q -k -i cscope.files
" 当len <= 0时: 认为cmd中不含分割符|，则当前命令的长度按查找到下一个|的长度
" nospr参数为true时则是显示指明cmd中没有分隔符|
function! s:SplitAsyncArgs(args, nospr) abort
    let s = a:args
    let total = strchars(s)
    let i = 0
    let result = []

    while i < total
        " 1. 找到第一个非空字符
        while i < total && strcharpart(s, i, 1) =~# '^\s$'
            let i += 1
        endwhile
        if i >= total
            break
        endif

        " 不以 < 开头, 即没有<...>命令前缀
        let cmd_len = 0
        if strcharpart(s, i, 1) !=# '<'
            if a:nospr
                " 如果显示指明了cmd中没有分隔符|, 则按分隔符|获取一个命令
                let cmdinfo = s:FindNextSpr(s, i, total, '|')
                if !empty(cmdinfo.c)
                    call add(result, {
                        \ 'pre_cmd': '',
                        \ 'cmd': cmdinfo.c
                        \ })
                endif

                " i前进到找到的分隔符|之后, 然后进行下个循环
                let i += cmdinfo.n
                continue
            else
                " 如果没有显示指明cmd中没有分隔符|, 从当前位置到末尾，整体作为 cmd
                call add(result, {
                    \ 'pre_cmd': '',
                    \ 'cmd': strcharpart(s, i)
                    \ })
                break
            endif
        endif

        " 2. 读取整个 <...>，作为 pre_cmd
        let pre_start = i
        while i < total && strcharpart(s, i, 1) !=# '>'
            let i += 1
        endwhile
        if i >= total
            throw 'SplitAsyncArgs: 缺少 >'
        endif

        let pre_cmd = strcharpart(s, pre_start, i - pre_start + 1)
        let options = strcharpart(s, pre_start + 1, i - pre_start - 1)
        let i += 1

        " | 分割 <...> 的内容，查找 len=数字
        let len_text = ''
        for field in split(options, '|', 1)
            let value = matchstr(field, '^len=\zs[0-9]\+$')
            if !empty(value)
                let len_text = value
                break
            endif
        endfor

        " 3. 找到 <...> 之后 cmd 的第一个非空字符
        while i < total && strcharpart(s, i, 1) =~# '^\s$'
            let i += 1
        endwhile
        if i >= total
            throw 'SplitAsyncArgs: <...> 之后缺少命令'
        endif

        " <...>中没有指定len
        if empty(len_text)
            if a:nospr
                " 如果显示指明了cmd中没有分隔符|, 则按分隔符|获取一个命令
                let cmdinfo = s:FindNextSpr(s, i, total, '|')
                if !empty(cmdinfo.c)
                    call add(result, {
                        \ 'pre_cmd': pre_cmd,
                        \ 'cmd': cmdinfo.c
                        \ })
                endif

                " i前进到找到的分隔符|之后, 然后进行下个循环
                let i += cmdinfo.n
                continue
            else
                " 如果没有显示指明cmd中没有分隔符|, 从当前位置到末尾，整体作为 cmd
                call add(result, {
                    \ 'pre_cmd': pre_cmd,
                    \ 'cmd': strcharpart(s, i)
                \ })
                break
            endif
        endif

        " len：按指定字符数截取 cmd
        let cmd_len = str2nr(len_text)
        " 防越界处理
        if i + cmd_len > total
            let cmd_len = total - i
        endif
        " 如果len指定的长度小于等于0，把它当作一种特殊情况：
        " 即当前命令中没有分隔符|，因此cmd的长度等于直到下个|的长度，
        " 这样在明确cmd中不存在分隔符|的情况下用<len=0>比数数方便得多
        if cmd_len <= 0
            let cmdinfo = s:FindNextSpr(s, i, total, '|')
            let cmd_len = cmdinfo.l
        endif
        if cmd_len <= 0 || i + cmd_len > total
            throw 'SplitAsyncArgs: len 无效或命令长度不足'
        endif
        call add(result, {
            \ 'pre_cmd': pre_cmd,
            \ 'cmd': strcharpart(s, i, cmd_len)
            \ })
        let i += cmd_len

        " 4. 截取完 cmd 后，跳过空白并查找分隔符 |
        while i < total && strcharpart(s, i, 1) =~# '^\s$'
            let i += 1
        endwhile
        if i >= total
            break
        endif
        if strcharpart(s, i, 1) !=# '|'
            throw 'SplitAsyncArgs: 命令之后缺少分隔符 |'
        endif
        let i += 1

        " 分隔符后不能只有空白
        let next = i
        while next < total && strcharpart(s, next, 1) =~# '^\s$'
            let next += 1
        endwhile
        if next >= total
            throw 'SplitAsyncArgs: 分隔符 | 之后缺少命令'
        endif
    endwhile

    return result
endfunction

" 将多条命令合并成一条
" 完整的async命令格式: Async <...> cmd1 [...] | <...> cmd2 [...]
" 如: Async <len=42> find . -name "*.cpp" -print > cscope.files | <len=31|fmt=%f:%l:%m,%f:%l:%c:%m|o=1> cscope -b -q -k -i cscope.files
" <...>是命令前缀，'<...> '后跟具体命令, 多条命令用|隔开
" 命令前缀用来指定命令额外的一些行为，多个行为也用|隔开, 其中:
" len: 指定了命令的长度, 多条命令拼接时需要
" fmt: 指定命令输出的格式
" o  : 指定命令结束后是否打开quickfix
function! s:MergeAsyncCmd(cmds) abort
    if len(a:cmds) == 0
        return ''
    elseif len(a:cmds) == 1
        return a:cmds[0]
    endif

    let merge_cmd = 'Async '

    for i in range(len(a:cmds))
        let cmd = a:cmds[i]

        " 去掉前面的Async
        let rcmd = trim(substitute(cmd, '^\s*\S\+', '', ''))
        " 注意这里必须用strchars, 如果用len则不等于字符数
        let opt_len = '<len=' . strchars(rcmd) . '> '

        if i == len(a:cmds) - 1
            " 最后一项
            let merge_cmd = merge_cmd . rcmd
        else
            let merge_cmd = merge_cmd . opt_len . rcmd . ' | '
        endif

    endfor

    return merge_cmd
endfunction
" }}}

" ==========async 任务查询========== {{{
function! s:AsyncQuery(args) abort
    let time = 1000
    let time_str = matchstr(a:args, '\%(^\|\s\)--time=\zs\S\+')
    if !empty(time_str)
        let time = str2nr(time_str)
    endif

    if index(split(a:args), '--table') >= 0 || index(split(a:args), '--tab') >= 0
        call s:OpenCustomScheduleWindow('Async jobs', 's:ScheduleAsyncQuery', time)
    else
        " simple模式
        let msg = ''
        for [key, data] in items(s:S_async_jobs)
            let msg = msg . data.id . '-' . s:GetCurrSubjobProgram(key) . ' '
        endfor
        if !empty(msg)
            call s:PauseAsyncTick(5000)
            echom 'Async jobs [id-name]: ' . msg
        else
            echom 'No async job running!'
        endif
    endif
endfunction

" command! -nargs=0 AsyncQ call OpenCustomScheduleWindow('Async jobs', 's:ScheduleAsyncQuery', 200)
" 查询Async异步任务
function! s:ScheduleAsyncQuery(bufnr, timer) abort
    " 如果 buffer 已经不存在了，停掉 timer
    if !bufexists(a:bufnr)
        call timer_stop(a:timer)
        return
    endif

    " 如果 buffer 不在任何窗口显示了，也可以停掉 timer
    if empty(win_findbuf(a:bufnr))
        call timer_stop(a:timer)
        return
    endif

    " if empty(S_async_jobs)
    "   return
    " endif

    let async_job_msg = []
    let msg = printf("id  subjob-id   name        state       time(s)     outs    errs    cmd")
    call add(async_job_msg, msg)
    for [key, data] in items(s:S_async_jobs)

        " 注意：ScheduleAsyncQuery是在Timer中的定时任务
        " 获取到的job有可能尚未初始化
        if data.state ==# 'uninit'
            continue
        endif

        for i in range(len(data.subjobs))
            " 这里的subjob可能是正在排队的任务
            let subjob = data.subjobs[i]
            let time = subjob.te
            if empty(time)
                if empty(subjob.ts)
                    let time = '0.0'
                else
                    let ts_list = eval(subjob.ts)
                    let time = printf('%.1f', reltimefloat(reltime(ts_list)))
                endif
            endif

            let nouts = subjob.nouts
            let nerrs = subjob.nerrs
            let msg = printf("%-2d\t\t%-2d\t\t%-8s\t%-8s\t%-5s\t\t%-7d\t%-7d\t%s",
                        \ data.id, i, split(subjob.cmd)[0], subjob.sts, time, nouts, nerrs, subjob.cmd)

            call add(async_job_msg, msg)
        endfor
    endfor
    call sort(async_job_msg, 's:SortByIdStr')

    " 临时解除不可修改状态，填入内容
    call setbufvar(a:bufnr, '&modifiable', 1)

    " 清空并写入新内容
    silent call deletebufline(a:bufnr, 1, '$')
    call setbufline(a:bufnr, 1, async_job_msg)

    " 恢复不可修改状态
    call setbufvar(a:bufnr, '&modifiable', 0)
endfunction

function! s:SortByIdStr(item1, item2) abort
    " 提取第一段作为 id，转成数字比较
    let id1 = str2nr(split(a:item1)[0])
    let id2 = str2nr(split(a:item2)[0])
    return id1 - id2
endfunction
" }}}
" }}}
" }}}

" ==========nocore settings========== {{{
" ==========format settings========== {{{
function! s:SetClangFormatPrg() abort
    " 如果有.clang-format就优先使用，否则使用--fallback-style
    let name = expand('%:t')
    let &l:formatprg = 'clang-format --style=file --fallback-style=Mozilla'
        \ . ' --assume-filename='
        \ . shellescape(empty(name) ? (&l:filetype ==# 'cpp' ? 'stdin.cpp' : 'stdin.c') : name)
endfunction

augroup doc_format
    autocmd!
    autocmd FileType c,cpp call <SID>SetClangFormatPrg()
augroup END

" style: LLVM Google Chromium Mozilla WebKit Microsoft GNU None
let s:S_formatters = [
    \ 'LLVM',
    \ 'Google',
    \ 'Chromium',
    \ 'Mozilla',
    \ 'WebKit',
    \ 'Microsoft',
    \ 'GNU',
    \ 'None',
    \ ]

" 格式化, 缩进依赖于 tabstop shiftwidth expandtab
function! s:DocumentFormat(firstl, lastl, style) abort
    let saved_fp = &l:formatprg

    if !empty(a:style)
        let base_style = ''
        let brace_style = ''

        if a:style ==? 'linux'
            let base_style = 'LLVM'
            let brace_style = 'BreakBeforeBraces: Linux'
        elseif index(s:S_formatters, a:style) >= 0
            let base_style = a:style
            let brace_style = ''
        else
            echo 'Unknown format style: ' . a:style
            return
        endif

        " shiftwidth 为 0 时，使用 tabstop
        let indent_width = &l:shiftwidth > 0 ? &l:shiftwidth : &l:tabstop

        let use_tab = &l:expandtab ? 'Never' : 'ForIndentation'

        let style_str = printf('{BasedOnStyle: %s, IndentWidth: %d, TabWidth: %d, UseTab: %s%s}',
              \ base_style,
              \ indent_width,
              \ &l:tabstop,
              \ use_tab,
              \ empty(brace_style) ? '' : ', ' . brace_style)

        let cmd = 'clang-format --style=' . shellescape(style_str)

        let filename = expand('%:t')
        if empty(filename)
            let filename = &l:filetype ==# 'cpp' ? 'stdin.cpp' : 'stdin.c'
        endif

        let cmd .= ' --assume-filename=' . shellescape(filename)
        let &l:formatprg = cmd
    endif

    try
        execute 'normal! ' . a:firstl . 'Ggq' . a:lastl . 'G'
    finally
        let &l:formatprg = saved_fp
    endtry
endfunction


" 命令补全函数
function! s:FormatComplete(ArgLead, CmdLine, CursorPos) abort
    let styles = ['Linux'] + s:S_formatters
    let result = []

    for style in styles
        if strpart(style, 0, strlen(a:ArgLead)) ==# a:ArgLead
            call add(result, style)
        endif
    endfor

    return result
endfunction

" 格式化命令映射, 不带参数则使用doc_format中的默认设置,
" 这将使.clang-format成为第一优先级
" :Format [linux/Mozilla/...]           格式化整个文件
" :'<,'>Format [linux/Mozilla/...]      格式化选中的行
" command! -range=% -nargs=? Format call <SID>DocumentFormat(<line1>, <line2>, <q-args>)
command! -range=% -nargs=? -complete=customlist,<SID>FormatComplete Format
      \ call <SID>DocumentFormat(<line1>, <line2>, <q-args>)
" }}}

" ==========fold settings========== {{{
" no fold when open file
set foldlevelstart=99

" vim fold setting
augroup fold_filetype_vim
    autocmd!
    autocmd FileType vim setlocal foldmethod=marker
augroup END

" # cpp fold setting
" augroup fold_filetype_cpp
"     autocmd!
"     autocmd FileType c,cpp setlocal foldmethod=manual "手动折叠，性能最好
"     " autocmd FileType c,cpp setlocal foldmethod=indent "缩进折叠
"     " autocmd FileType c,cpp setlocal foldmethod=syntax "一些版本的vim可能造成无法忍受的卡顿!!!
" augroup END

" syntax模式下计算并更新fold然后切回manual
" 在需要时手动更新，这样既获得了syntax的折叠功能又兼顾了manual的速度
function! s:BuildFolds() abort
    setlocal foldmethod=syntax
    normal! zx
    setlocal foldmethod=manual
endfunction

command! BuildFolds call <SID>BuildFolds()

" toggle foldcolumn
nnoremap <leader>n :call <SID>FoldColumnToggle()<CR>
function! s:FoldColumnToggle() abort
    if &foldcolumn > 0
        setlocal foldcolumn=0
    else
        setlocal foldcolumn=4
    endif
endfunction
" }}}

" ==========abbreviations settings========== {{{
" 缩略句abbreviations类似map, 插入模式下输入@g<space>可以快速替换为对应邮箱
" 不用担心所有@g都被替换，因为有iskeyword保护
" iabbrev @g xxxxxx@gmail.com
" }}}

" ==========more operator-pending mappings for markdown========== {{{
" more operator-pending mappings
" for markdown "change inside/around heading"
" for example in markdown:
" Topic one
" =========
" run normal command: cih
" Topic one will be deleted and change to insert mode
" what does the map do? seperate as heres:
" ?^==\+$
" :nohlsearch
" kvg_
augroup markdown_group
    autocmd!
    autocmd FileType markdown onoremap <buffer> ih :<c-u>execute "normal! ?\\(^==\\+$\\\|^--\\+$\\)\r:nohlsearch\rkvg_"<CR>
    autocmd FileType markdown onoremap <buffer> ah :<c-u>execute "normal! ?\\(^==\\+$\\\|^--\\+$\\)\r:nohlsearch\rg_vk0"<CR>
augroup END
" }}}

" ==========toggle settings========== {{{
" toggle number
nnoremap <leader>N :setlocal number!<CR>

" toggle open/close quickfix window
" learn what is wincmd w、winnr()
" TODO bug: when use command 'copen' s:quickfix_is_open cannot be updated
nnoremap <silent> <leader>q :call <SID>QuickfixToggle()<cr>
let s:S_quickfix_is_open = v:false
let s:S_quickfix_return_to_window = 0
function! s:QuickfixToggle() abort
    if s:S_quickfix_is_open
        cclose
        let s:S_quickfix_is_open = v:false
        execute ":" . s:S_quickfix_return_to_window . "wincmd w"
    else
        let s:S_quickfix_return_to_window = winnr()
        botright copen
        let s:S_quickfix_is_open = v:true
    endif
endfunction
" }}}

" ==========hex format========== {{{
command! Hex :%!xxd
command! Uhex :%!xxd -r
" }}}

" ==========ctags/cscope========== {{{
command! -nargs=* GenTags call <SID>GenTagsAsync(<q-args>)
command! -nargs=* GenCscope call <SID>GenCscopeAsync(<q-args>)

function! s:GenTagsAsync(args) abort
    let lang = matchstr(a:args, '\%(^\|\s\)--lang=\zs\S\+')

    " language
    if empty(lang) || lang ==? 'auto'
        if &l:filetype ==# 'cpp' || &l:filetype ==# 'c'
            let lang = '--languages=C,C++ '
        elseif &l:filetype ==# 'python'
            let lang = '--languages=Python '
        else
            let lang = ''
        endif
    else
        let lang = '--languages=' . lang . ' '
    endif

    " exclude dirs
    let exc =
        \ "--exclude='.git' "
        \ . "--exclude='build' "

    " build ctags command
    let cmd = 'Async ctags -R ' . lang . exc

    " 有--no_run命令
    " if match(args, '\%(^\|\s\)--no_run\%(\s\|$\)') >= 0
    if index(split(a:args), '--no_run') >= 0
        return cmd
    endif

    " 有--f命令
    " if match(args, '\%(^\|\s\)--f\%(\s\|$\)') >= 0
    if index(split(a:args), '--f') >= 0
        call feedkeys(':' . cmd . "\<C-f>", 'n')
    else
        execute ':' . cmd
    endif

    return cmd
endfunction

function! s:GenCscopeAsync(args) abort
    " 如果指定了path直接用GenCscopeFromFilesAsync的命令, 否则组合命令
    let path = s:ExtractPath(a:args)
    let cmd = ''
    if !empty(path)
        let cmd = s:GenCscopeFromFilesAsync(a:args . " --no_run")
    else
        let cmd_genf = s:GenCscopeFilesAsync(a:args . " --no_run")
        let cmd_genc = s:GenCscopeFromFilesAsync(a:args . " --no_run")
        let cmd = s:MergeAsyncCmd([cmd_genf, cmd_genc])
    endif

    " 有--no_run命令
    " if match(args, '\%(^\|\s\)--no_run\%(\s\|$\)') >= 0
    if index(split(a:args), '--no_run') >= 0
        return cmd
    endif

    " 有--f命令
    " if match(args, '\%(^\|\s\)--f\%(\s\|$\)') >= 0
    if index(split(a:args), '--f') >= 0
        call feedkeys(':' . cmd . "\<C-f>", 'n')
    else
        execute ':' . cmd
    endif

    return cmd
endfunction

function! s:GenCscopeFromFilesAsync(args) abort
    let cmd = 'Async cscope -b -q -k -i '
    let path = s:ExtractPath(a:args)
    if !empty(path)
        let cmd = cmd . shellescape(s:ExtractPath(a:args))
    else
        let cmd = cmd . 'cscope.files'
    endif

    " 有--no_run命令
    " if match(args, '\%(^\|\s\)--no_run\%(\s\|$\)') >= 0
    if index(split(a:args), '--no_run') >= 0
        return cmd
    endif

    " 有--f命令
    " if match(args, '\%(^\|\s\)--f\%(\s\|$\)') >= 0
    if index(split(a:args), '--f') >= 0
        call feedkeys(':' . cmd . "\<C-f>", 'n')
    else
        execute ':' . cmd
    endif

    return cmd
endfunction

function! s:GenCscopeFilesAsync(args) abort
    let lang = matchstr(a:args, '\%(^\|\s\)--lang=\zs\S\+')

    " language
    if empty(lang) || lang ==? 'auto'
        if &l:filetype ==# 'cpp' || &l:filetype ==# 'c'
            let lang = 'c,c++'
        elseif &l:filetype ==# 'python'
            let lang = 'python'
        else
            echom 'GenCscope: no support filetype=' . &l:filetype . ', index all files'
            let lang = ''
        endif
    endif

    " include
    let inc = ''
    if lang =~? '^\(c\|c++\|c,c++\)$'
        let inc = '-type f "(" -name "*.c" -o -name "*.cc" -o -name "*.cpp" -o -name "*.h" -o -name "*.hpp" ")" '
    elseif lang ==? 'python'
        let inc = '-type f "(" -name "*.py" ")" '
    endif

    " exclude dirs
    let exc =
        \ '"(" -type d "(" '
        \ . '-name ".git" '
        \ . '-o -name "build" '
        \ . '")" ")" -prune -o '

    " build ctags command
    let cmd =
        \ 'Async find . -mindepth 1 '
        \ . exc
        \ . inc
        \ . '-type f -print > cscope.files'

    " 有--no_run命令
    " if match(args, '\%(^\|\s\)--no_run\%(\s\|$\)') >= 0
    if index(split(a:args), '--no_run') >= 0
        return cmd
    endif

    " 有--f命令
    " if match(args, '\%(^\|\s\)--f\%(\s\|$\)') >= 0
    if index(split(a:args), '--f') >= 0
        call feedkeys(':' . cmd . "\<C-f>", 'n')
    else
        execute ':' . cmd
    endif

    return cmd
endfunction

function! s:ExtractPath(s) abort
    " 1. 双引号包裹
    let path = matchstr(a:s, '--path="\zs[^"]\+')
    if !empty(path)
        return path
    endif

    " 2. 单引号包裹
    let path = matchstr(a:s, "--path='\\zs[^']\\+")
    if !empty(path)
        return path
    endif

    " 3. 无引号（到空格或结尾）
    let path = matchstr(a:s, '--path=\zs\S\+')
    return path
endfunction
" }}}

" ==========convenient map for grep searching========== {{{
" ==========vim grep========== {{{
" command completement of search
" g: 一行如果有多个匹配所有
" j: 不跳转到第一个匹配
" botright cwindow: 如果结果不为空最底部打开quickfix window
" <S-Left>/<Left>: 用于修改光标位置
nnoremap <leader>vw :vimgrep /\<<C-r><C-w>\>/gj % \| botright cwindow<S-Left><S-Left><S-Left><S-Left><Left><Left><Left><Left><Left><Left>
nnoremap <leader>vW :vimgrep /\<<C-r><C-a>\>/gj % \| botright cwindow<S-Left><S-Left><S-Left><S-Left><Left><Left><Left><Left><Left><Left>
" ------------------------------------------------------------------------------------------------------------------------
nnoremap <leader>Vw :vimgrep /<C-r><C-w>/gj % \| botright cwindow<S-Left><S-Left><S-Left><S-Left><Left><Left><Left><Left>
nnoremap <leader>VW :vimgrep /<C-r><C-a>/gj % \| botright cwindow<S-Left><S-Left><S-Left><S-Left><Left><Left><Left><Left>

" command completement of grep
nnoremap <leader>vc :silent! vimgrep /\<<C-r><C-w>\>/gj ./**/*.{c,cc,cpp,h,hpp} \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>vh :silent! vimgrep /\<<C-r><C-w>\>/gj ./**/*.{h,hpp} \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>v% :silent! vimgrep /\<<C-r><C-w>\>/gj % \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>vv :silent! vimgrep /\<<C-r><C-w>\>/gj ./**/* \| botright cwindow<C-f>BBBh
" -----------------------------------------------------------------------------------------------------------
nnoremap <leader>vC :silent! vimgrep /\<<C-r><C-a>\>/gj ./**/*.{c,cc,cpp,h,hpp} \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>vH :silent! vimgrep /\<<C-r><C-a>\>/gj ./**/*.{h,hpp} \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>v# :silent! vimgrep /\<<C-r><C-a>\>/gj % \| botright cwindow<C-f>BBBBhhhhhh
nnoremap <leader>vV :silent! vimgrep /\<<C-r><C-a>\>/gj ./**/* \| botright cwindow<C-f>BBBh
" -----------------------------------------------------------------------------------------------------------
" -----------------------------------------------------------------------------------------------------------
nnoremap <leader>Vc :silent! vimgrep /<C-r><C-w>/gj ./**/*.{c,cc,cpp,h,hpp} \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>Vh :silent! vimgrep /<C-r><C-w>/gj ./**/*.{h,hpp} \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>V% :silent! vimgrep /<C-r><C-w>/gj % \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>Vv :silent! vimgrep /<C-r><C-w>/gj ./**/* \| botright cwindow<C-f>BBBh
" -----------------------------------------------------------------------------------------------------------
nnoremap <leader>VC :silent! vimgrep /<C-r><C-a>/gj ./**/*.{c,cc,cpp,h,hpp} \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>VH :silent! vimgrep /<C-r><C-a>/gj ./**/*.{h,hpp} \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>V# :silent! vimgrep /<C-r><C-a>/gj % \| botright cwindow<C-f>BBBBhhhh
nnoremap <leader>VV :silent! vimgrep /<C-r><C-a>/gj ./**/* \| botright cwindow<C-f>BBBh
" }}}

" ==========async grep========== {{{
" g@: call the function set by the 'operatorfunc'
" <SID>: use for function namespace
" <c-u>: clear the command line to the begin
" visualmode(): vim inside function to get the last visual mode type: v, V, <C-v>
" the two map below are for nomal mode, visual mode
" how to use: <localleader>giw, viw<localleader>g ...
nnoremap <silent> <leader>g :set operatorfunc=<SID>GrepOperatorR<CR>g@
xnoremap <silent> <leader>g :<c-u>call <SID>GrepOperatorR(visualmode())<CR>
nnoremap <silent> <leader>G :set operatorfunc=<SID>GrepOperatorNR<CR>g@
xnoremap <silent> <leader>G :<c-u>call <SID>GrepOperatorNR(visualmode())<CR>
" better use than <leader>G
" nnoremap <silent> <leader><leader>g :set operatorfunc=<SID>GrepOperatorNR<CR>g@
" xnoremap <silent> <leader><leader>g :<c-u>call <SID>GrepOperatorNR(visualmode())<CR>

function! s:GrepOperatorR(type) abort
    call s:GrepOperatorAsync(a:type, 1)
endfunction

function! s:GrepOperatorNR(type) abort
    call s:GrepOperatorAsync(a:type, 0)
endfunction

function! s:GrepDetect() abort
    for i in range(len(s:S_grep_tools))
        let tool = s:S_grep_tools[i]
        if executable(tool)
            let s:S_grep_tool = tool
            return
        endif
    endfor
endfunction

function! g:SetGrep(name) abort
    for i in range(len(s:S_grep_tools))
        let tool = s:S_grep_tools[i]
        if tool ==# a:name && executable(tool)
            let s:S_grep_tool = tool
            break
        endif
    endfor
    echo 'grep_tool = ' . s:S_grep_tool
endfunction
" --------------------------------------------------
let s:S_grep_tools = ['rg', 'grep']
let s:S_grep_tool = 'grep'
call s:GrepDetect()

" ==========grep 路由========== {{{
" 增强异步版本的grep，预填基础信息允许用户修改, 尤其是填充exclude信息
function! s:GrepOperatorAsync(type, recursion) abort
    " save unnamed register
    let saved_unnamed_register = getreg('"', 0, 1)
    let saved_register_type = getregtype('"')

    try
        " yank selected text
        if a:type ==# 'v'
            normal! `<v`>y
        elseif a:type ==# 'char'
            normal! `[v`]y
        else
            return
        endif

        let grep_cmd = ''
        if s:S_grep_tool ==# 'rg'
            let grep_cmd = s:BuildCmdRipGrep(shellescape(getreg('"')), a:recursion)
        elseif s:S_grep_tool ==# 'grep'
            let grep_cmd = s:BuildCmdGnuGrep(shellescape(getreg('"')), a:recursion)
        else
            echo "Unsupported grep tool: " . s:S_grep_tool
            return
        endif

        " open command-line window with editable command
        call feedkeys(':' . grep_cmd . "\<C-f>", 'n')

    finally
        " restore unnamed register
        call setreg('"', saved_unnamed_register, saved_register_type)
    endtry
endfunction

function! s:BuildCmdGnuGrep(pattern, recursion) abort
    " include filters
    let inc = ''
    if &l:filetype ==# 'cpp' || &l:filetype ==# 'c'
        let inc =
            \ "--include='*.c' "
            \ . "--include='*.cc' "
            \ . "--include='*.cpp' "
            \ . "--include='*.h' "
            \ . "--include='*.hpp' "
    elseif &l:filetype ==# 'python'
        let inc = "--include='*.py' "
    endif

    " exclude dirs
    let exc =
        \ "--exclude-dir='.git' "
        \ . "--exclude-dir='build' "

    " build grep command
    let grep_cmd = ''
    if a:recursion
        let grep_cmd =
            \ 'Async grep -Rn '
            \ . inc
            \ . exc
            \ . a:pattern
            \ . ' .'
    else
        let grep_cmd =
            \ 'Async grep -Hn '
            \ . a:pattern
            \ . ' ' . shellescape(expand('%:p'))
    endif

    return grep_cmd
endfunction

function! s:BuildCmdRipGrep(pattern, recursion) abort
    " include filters
    let inc = ''
    if &l:filetype ==# 'cpp' || &l:filetype ==# 'c'
        let inc =
            \ "-g '*.c' "
            \ . "-g '*.cc' "
            \ . "-g '*.cpp' "
            \ . "-g '*.h' "
            \ . "-g '*.hpp' "
    elseif &l:filetype ==# 'python'
        let inc = "-g '*.py' "
    endif

    " exclude dirs
    let exc =
        \ "-g '!.git' "
        \ . "-g '!build' "

    " build grep command
    let grep_cmd = ''
    if a:recursion
        let grep_cmd =
            \ 'Async rg --vimgrep -H -n '
            \ . inc
            \ . exc
            \ . a:pattern
            \ . ' .'
    else
        let grep_cmd =
            \ 'Async rg --vimgrep -H -n '
            \ . a:pattern
            \ . ' ' . shellescape(expand('%:p'))
    endif

    return grep_cmd
endfunction
" }}}
" }}}
" }}}

" ==========register macro record========== {{{
" 非常有用的宏保存到寄存器中，在开发时方便使用，就像工具箱一样
" [经典寄存器内容追加]，用于统计查找模式后的数据，比如有如下log日志：
" xxx
" time diff: 123
" xxx
" time diff: -23
" xxx
" time diff: 37
" ...
" 首先执行查找模式： '/time diff: '
" 然后串行执行宏：100@u
" 数据将保存到寄存器z中: '123 -23 37 '
let @u = 'gnl"ZyaW'
" --------------------------------------------------------------------
" [相邻数据差值计算]，与@u类似
" 首先执行查找模式： '/time diff: '
" 然后串行执行宏：100@v
" 数据将保存到寄存器z中: '-146 60 '
let @v = 'gnl"jyEgnl"kyE:let @j = string(g:RemoveLeftZero(@j)):let @k = string(g:RemoveLeftZero(@k)):let g:t = str2nr(@k) - str2nr(@j):let @z = @z . g:t . " "Nh'
" --------------------------------------------------------------------
" [相邻时间差值计算]，时间格式应该形如: xxx时:分:秒.毫秒 例: I:time [17:12:39.638 11-03-2022]
" 首先执行查找模式： '/I:time ['
" 然后串行执行宏：100@w
" 一毫秒为单位的时间差数据将保存到寄存器z中
let @w = 'gnl"jyEgnl"kyE:let @j = string(g:TimeToMillisecond(@j)):let @k = string(g:TimeToMillisecond(@k)):let g:t = str2nr(@k) - str2nr(@j):let @z = @z . t . " "Nh'
" --------------------------------------------------------------------
" [以空格作为间隔符拼接所有行]
" 即把所有行以空格为间隔拼接到一行，或者将所有行的换行符替换为空格
" 直接串行执行宏：100@x
let @x = '"Zy$:let @z = @z . " "j'
" --------------------------------------------------------------------
" [拷贝整行数据] 在查看日志时使用grep，有时会显示很长的文件名前缀,
" 使用整行数据拷贝可以避免这种麻烦
" 先执行查找模式：'/[message]:'
" 执行宏一次: @y
" 数据将保存到寄存器z中，在一个缓冲区粘贴出来':put z'
let @y = ':global//yank Z'
" --------------------------------------------------------------------
" [长行后半部分截取] 是上面@y的加强版, 在一行很长的文本中截取后半部分有用的内容,
" 这在日志分析中当前缀内容太长时非常有用
" 先执行查找模式：'/message: '
" 然后串行执行宏：100@o
" 数据将保存到寄存器z中，在一个缓冲区粘贴出来':put z'
let @o = 'gnmm"ty$:let @t = @t . "\n":let @z = @z . @t`ml'
" 提示：运行宏之前应该先清空寄存器z -> qzq

" ==========tool functions========== {{{
" remove left zero: 050 -> 50
function! g:RemoveLeftZero(number) abort
    " echom 'input: ' .. number
    let length = strlen(a:number)
    if length == 0
        return 0
    endif
    let i = 0
    for n in split(a:number, '\zs')
        if n != '0'
            break
        endif
        let i += 1
    endfor
    if i == length
        return str2nr(a:number)
    else
        return str2nr(a:number[i : length - 1])
    endif
endfunction

" time to millisecond, input format: 23:03:55.998 or 03:55.998
function! g:TimeToMillisecond(time) abort
    " echom 'input: ' .. time
    let length = len(a:time)
    if length == 0
        return 0
    endif
    let time_list = split(a:time, '\.')
    let front_time_list = split(time_list[0], ":")
    if len(front_time_list) == 2
        return g:RemoveLeftZero(front_time_list[0]) * 60 * 1000 + g:RemoveLeftZero(front_time_list[1]) * 1000 + g:RemoveLeftZero(time_list[1])
    elseif len(front_time_list) == 3
        return g:RemoveLeftZero(front_time_list[0]) * 60 * 60 * 1000 + g:RemoveLeftZero(front_time_list[1]) * 60 * 1000 + g:RemoveLeftZero(front_time_list[2]) * 1000 + g:RemoveLeftZero(time_list[1])
    else
        echo 'error time format!'
        return 0
    endif
endfunction
" }}}
" }}}
" }}}



" ==========plugin settings========== {{{
" ==========vim plugin manager========== {{{
" any issues see github!!!
call plug#begin()
" The default plugin directory will be as follows:
"   - Vim (Linux/macOS): '~/.vim/plugged'
"   - Vim (Windows): '~/vimfiles/plugged'
"   - Neovim (Linux/macOS/Windows): stdpath('data') . '/plugged'
" You can specify a custom plugin directory by passing it as the argument
"   - e.g. `call plug#begin('~/.vim/plugged')`
"   - Avoid using standard Vim directory names like 'plugin'
Plug 'rhysd/vim-healthcheck'                      " plugin helth check
" ------------------------------------------------------------
Plug 'tpope/vim-surround'                         " 可使块surroud, 如给word -> {word}
Plug 'tpope/vim-unimpaired'                       " 缓冲区、参数、quickfix、位置、标签列表的遍历快捷键
Plug 'tpope/vim-commentary'                       " 代码注释gc
" ------------------------------------------------------------
Plug 'octol/vim-cpp-enhanced-highlight'           " cpp语法高亮
Plug 'tikhomirov/vim-glsl'                        " opengl着色器语言语法高亮
Plug 'plasticboy/vim-markdown'                    " markdown语法高亮
Plug 'aklt/plantuml-syntax'                       " plantuml语法高亮
" ------------------------------------------------------------
Plug 'mhinz/vim-signify'                          " git工具
Plug 'voldikss/vim-translator'                    " vim翻译工具
" ------------------------------------------------------------
Plug 'prabirshrestha/vim-lsp'                     " LSP core
" Plug 'mattn/vim-lsp-settings'                     # LSP语言服务配置
Plug 'prabirshrestha/asyncomplete.vim'            " lsp自动补全
Plug 'prabirshrestha/asyncomplete-lsp.vim'        " lsp自动补全
" ------------------------------------------------------------
" Plug 'easymotion/vim-easymotion'                  "跳转
" ------------------------------------------------------------
" Plug 'iamcco/markdown-preview.nvim', { 'do': 'cd app && npx --yes yarn install' }
" ------------------------------------------------------------
" Plug 'weirongxu/plantuml-previewer.vim'           #plantuml预览, need sudo apt-get install graphviz
" Plug 'tyru/open-browser.vim'                      #浏览器预览渲染图, plantuml用
call plug#end()
" }}}


" 插件特性设置: >>>

" ==========vim-cpp-enhanced-highlight settings========== {{{
let g:cpp_class_scope_highlight = 1
let g:cpp_member_variable_highlight = 1
let g:cpp_class_decl_highlight = 1
let g:cpp_posix_standard = 1
let g:cpp_experimental_simple_template_highlight = 0    " 性能太差
let g:cpp_concepts_highlight = 1
let g:cpp_no_function_highlight = 0                     " Disable highlighting of user defined functions
" }}}

" ==========vim-signify settings========== {{{
" 默认禁用, 使用:SignifyEnable手动开启
let g:signify_disable_by_default = 1
" }}}

" ==========vim-translator settings========== {{{
" translator variable
" let g:translator_proxy_url = 'socks5://127.0.0.1:1080'
" let g:translator_default_engines = ['bing', 'haici']
" let g:translator_default_engines = ['bing', 'haici', 'youdao']
" convenient map for translating
" Echo translation in the cmdline
nnoremap <leader>tt :Translate <C-r><C-w>
xnoremap <leader>tt :Translate
nnoremap <leader>Tt :Translate!
xnoremap <leader>Tt :Translate!
" -----------------------------------------
" Display translation in a window
nnoremap <leader>tw :TranslateW <C-r><C-w>
xnoremap <leader>tw :TranslateW
nnoremap <leader>Tw :TranslateW!
xnoremap <leader>Tw :TranslateW!
" -----------------------------------------
" Replace the text with translation
nnoremap <leader>tr :TranslateR <C-r><C-w>
xnoremap <leader>tr :TranslateR
nnoremap <leader>Tr :TranslateR!
xnoremap <leader>Tr :TranslateR!
" -----------------------------------------
" Translate the text in clipboard
nnoremap <leader>tx :TranslateX <C-r><C-w>
xnoremap <leader>tx :TranslateX
nnoremap <leader>Tx :TranslateX!
xnoremap <leader>Tx :TranslateX!
" }}}

" ==========vim-lsp settings========== {{{
" 设置c++查找路径，若WSL下无法识别std，请打开该设置
" g:lsp_settings = {
"     'clangd': {
"     'args': ['--query-driver=/usr/bin/c++*,/usr/bin/g++*'],
"     }
" }

" PYTHON LSP
" 若无法忍受vim-lsp-settings插件在打开文件时的卡顿
" 手动配置LSP语言服务, 请注释: Plug 'mattn/vim-lsp-settings'
function! s:RegisterPython() abort
    call lsp#register_server({
        \ 'name': 'ty',
        \ 'cmd': {server_info -> ['ty', 'server']},
        \ 'allowlist': ['python'],
    \ })
endfunction
if executable('ty')
    " pip install ty
    au User lsp_setup call <SID>RegisterPython()
endif

" C/C++ LSP
" 若WSL下无法识别std，加入下面这条命令
" '--query-driver=/usr/bin/c++*,/usr/bin/g++*',
function! s:RegisterC() abort
    call lsp#register_server({
        \ 'name': 'clangd',
        \ 'cmd': {server_info -> [
            \ 'clangd',
            \ '--background-index',
            \ '--clang-tidy',
        \ ]},
        \ 'allowlist': ['c', 'cpp'],
    \ })
endfunction
if executable('clangd')
    " sudo apt install clangd
    au User lsp_setup call <SID>RegisterC()
endif


" 启用原生LSP
let g:lsp_use_native_client = 1

" 启动时禁用lsp
let g:lsp_auto_enable = 0

" 语义高亮, 速度有些慢
let g:lsp_semantic_enabled = 0
let g:lsp_semantic_delay = 500

" 禁止光标停留自动高亮
let g:lsp_document_highlight_enabled = 0

" 禁止函数签名提示自动弹出在输入模式下
let g:lsp_signature_help_enabled = 0

" 补全额外信息显示
let g:lsp_completion_documentation_enabled = 1

" 诊断信息
let g:lsp_diagnostics_enabled = 1                           " 启用诊断信息
let g:lsp_diagnostics_echo_cursor = 1                       " 命令行中输出错误信息
let g:lsp_diagnostics_echo_delay  = 0                       " 延迟显示
let g:lsp_diagnostics_float_cursor = 0                      " 悬浮窗口显示诊断信息
let g:lsp_diagnostics_float_delay = 500                     " 延迟显示
let g:lsp_diagnostics_float_insert_mode_enabled = 0         " 插入模式关闭悬浮
let g:lsp_diagnostics_highlights_enabled = 1                " 错误诊断高亮
let g:lsp_diagnostics_highlights_delay = 500                " 延迟高亮
let g:lsp_diagnostics_highlights_insert_mode_enabled = 1    " 插入模式高亮
let g:lsp_diagnostics_signs_enabled = 1                     " 启用侧边栏符号
let g:lsp_diagnostics_signs_delay = 500                     " 延迟符号显示
let g:lsp_diagnostics_signs_insert_mode_enabled = 1         " 插入模式侧边符号显示
" 设置符号样式
" g:lsp_diagnostics_signs_error = {'text': '✗', 'texthl': 'DiagnosticSignError'}
" g:lsp_diagnostics_signs_warning = {'text': '⚠', 'texthl': 'DiagnosticSignWarn'}
" 关闭错误诊断虚拟文本
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_diagnostics_virtual_text_insert_mode_enabled = 0

" 禁止补全弹窗自动弹出
let g:asyncomplete_auto_popup = 0

" allow modifying the completeopt variable, or it will
" be overridden all the time
" 不自动设置补全行为
let g:asyncomplete_auto_completeopt = 0

" lsp log
" g:lsp_log_verbose = 1
" g:lsp_log_file = expand('~/logs/vim/vim-lsp.log')
" g:asyncomplete_log_file = expand('~/logs/vim/asyncomplete.log')

" 设置手动开关命令
command! LspEnable call <SID>LspEnable()
command! LspEnableFast call <SID>LspEnableFast()
command! LspEnableHeavy call <SID>LspEnableHeavy()
command! LspDisable call <SID>LspDisable()
command! LspRestart call <SID>LspRestartServer()
" -----------------------------------
command! LspFast call <SID>LspFast()
command! LspHeavy call <SID>LspHeavy()

" 设置快捷键
function! s:OnLspBufferEnabled() abort
    setlocal omnifunc=lsp#complete
    " setlocal signcolumn=yes
    if exists('+tagfunc') | setlocal tagfunc=lsp#tagfunc | endif
    nmap <buffer> gF <plug>(lsp-definition)
    nmap <buffer> gD <plug>(lsp-definition)
    nmap <buffer> gT <plug>(lsp-type-definition)
    nmap <buffer> gI <plug>(lsp-implementation)
    nmap <buffer> gR <plug>(lsp-references)
    nmap <buffer> gC <plug>(lsp-call-hierarchy-incoming)
    nmap <buffer> gs <plug>(lsp-document-symbol-search)
    nmap <buffer> gS <plug>(lsp-workspace-symbol-search)
    nmap <buffer> gH <plug>(lsp-type-hierarchy)
    " ----------------------------------------------
    nmap <buffer> [g <plug>(lsp-previous-diagnostic)
    nmap <buffer> ]g <plug>(lsp-next-diagnostic)
    nmap <buffer> K <plug>(lsp-hover-float)
    nmap <buffer> gK <plug>(lsp-hover-preview)
    " ----------------------------------------------
    nmap <buffer> <leader>rn <plug>(lsp-rename)
    nmap <buffer> <leader>a <plug>(lsp-code-action-float)
    " refer to doc to add more commands
endfunction

augroup lsp_install
    au!
    " call OnLspBufferEnabled only for languages that has the server registered.
    autocmd User lsp_buffer_enabled call <SID>OnLspBufferEnabled()
augroup END

" 手动弹出，用<C-i>就可以了
" imap <c-space> <Plug>(asyncomplete_force_refresh)
" For Vim 8 (<c-@> corresponds to <c-space>):
" imap <c-@> <Plug>(asyncomplete_force_refresh)

" 补全弹窗列表选择
" inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
" inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <cr> pumvisible() ? asyncomplete#close_popup() : "\<cr>"

function! s:CheckBackspace() abort
    let col = col('.') - 1
    return !col || getline('.')[col - 1]  =~ '\s'
endfunction

inoremap <silent><expr> <TAB>
  \ pumvisible() ? "\<C-n>" :
  \ <SID>CheckBackspace() ? "\<TAB>" :
  \ asyncomplete#force_refresh()
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<C-h>"

" 使用<C-j>/<C-k>上下滚动popup window
let g:cj_cmd_nmap = maparg('<C-j>', 'n')
let g:ck_cmd_nmap = maparg('<C-k>', 'n')
if exists('*popup_list') && g:cj_cmd_nmap =~# '^<Plug>' && g:ck_cmd_nmap =~# '^<Plug>'
    " 如果 maparg 返回的是 <Plug>(...)，把它变成可执行的特殊键形式："\<Plug>(...)"
    let g:cj_cmd_nmap = "\<Plug>" . g:cj_cmd_nmap[6 : ]
    let g:ck_cmd_nmap = "\<Plug>" . g:ck_cmd_nmap[6 : ]
    nnoremap <silent><expr> <C-j>
        \ empty(popup_list())
        \ ? g:cj_cmd_nmap
        \ : lsp#scroll(+1)
    nnoremap <silent><expr> <C-k>
        \ empty(popup_list())
        \ ? g:ck_cmd_nmap
        \ : lsp#scroll(-1)
endif
" 使用<C-u>/<C-d>上下滚动popup window
if exists('*popup_list')
    nnoremap <silent><expr> <C-u>
            \ empty(popup_list())
            \ ? "<C-u>"
            \ : lsp#scroll(-4)
    nnoremap <silent><expr> <C-d>
            \ empty(popup_list())
            \ ? "<C-d>"
            \ : lsp#scroll(+4)
endif

" 重启服务
function! s:LspRestartServer() abort
    if &modified
        echo "No write since last change!"
    else
        LspStopServer
        sleep 100m
        let view = winsaveview()
        edit
        call winrestview(view)
    endif
endfunction

" 清理语义高亮, lsp#disable时不会自动清理
function! s:LspSemanticClear() abort
  if !exists('*prop_type_list') || !exists('*prop_remove')
    return
  endif
  for t in prop_type_list()
    if t =~ '^vim-lsp-semantic-'
      call prop_remove({'type': t, 'all': 1}, 1, line('$'))
    endif
  endfor
endfunction

let s:S_lsp_saved_signcolumn = &signcolumn
function! s:LspEnable() abort
    let s:S_lsp_saved_signcolumn = &signcolumn
    call lsp#enable()
    set signcolumn=yes
endfunction

function! s:LspDisable() abort
    call lsp#disable()
    let &signcolumn = s:S_lsp_saved_signcolumn
    call s:LspSemanticClear()
    LspStopServer
endfunction

function! s:LspEnableFast() abort
    call s:ConfigLspFast()
    call s:LspEnable()
endfunction

function! s:LspEnableHeavy() abort
    call s:ConfigLspHeavy()
    call s:LspEnable()
endfunction

function! s:LspFast() abort
    call s:ConfigLspFast()
    call s:LspRestartServer()
endfunction

function! s:LspHeavy() abort
    call s:ConfigLspHeavy()
    call s:LspRestartServer()
endfunction

" 这个设置有bug，在重启服务后会变得特别慢
" 如果想使用fast设置，启动时调用:LspEnableFast
function! s:ConfigLspFast() abort
    let g:lsp_semantic_enabled = 0                              " 语义高亮
    let g:lsp_diagnostics_highlights_delay = 0                  " 诊断信息-延迟高亮
    let g:lsp_diagnostics_highlights_insert_mode_enabled = 0    " 诊断信息-插入模式高亮
    let g:lsp_diagnostics_signs_delay = 0                       " 诊断信息-延迟符号显示
    let g:lsp_diagnostics_signs_insert_mode_enabled = 0         " 诊断信息-插入模式侧边符号显示
endfunction

function! s:ConfigLspHeavy() abort
    let g:lsp_semantic_enabled = 1                              " 语义高亮
    let g:lsp_diagnostics_highlights_delay = 500                " 诊断信息-延迟高亮
    let g:lsp_diagnostics_highlights_insert_mode_enabled = 1    " 诊断信息-插入模式高亮
    let g:lsp_diagnostics_signs_delay = 500                     " 诊断信息-延迟符号显示
    let g:lsp_diagnostics_signs_insert_mode_enabled = 1         " 诊断信息-插入模式侧边符号显示
endfunction
" }}}
" }}}



" ======================================================================================
let s:END_TIME = float2nr(reltimefloat(reltime(s:START_TIME)) * 1000)
augroup VimStartup
    autocmd!
    autocmd VimEnter * echom "My best vim == >^.^< ==" . ' ' . string(s:END_TIME) . 'ms'
    " autocmd VimEnter * echom "My best vim == >^.^< ==" .. ' ' .. string(END_TIME) .. 'ms' | echom ''
augroup END

command! Vim redraw <bar>
            \ echom "vim == >^.^< == vim" <bar>
            \ sleep 500m <bar>
            \ redraw <bar>
            \ echom "vim == >-.^< == vim" <bar>
            \ sleep 200m <bar>
            \ redraw <bar>
            \ echom "vim == >^.^< == vim"
" ======================================================================================
