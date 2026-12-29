
" --------------------------------------------------------------------------------------------------
" Functions (usable by project specific config files)
" --------------------------------------------------------------------------------------------------

" Indent using spaces (width = # spaces)
function IndentSpaces(width)
    let &tabstop=a:width                        " Size to render tab (\t)
    let &shiftwidth=a:width                     " Size of indentation
    let &softtabstop=a:width                    " Number of spaces a tab (\t) counts as
    set expandtab                               " Use spaces for tabs
endfunction

" Indent using tabs (width = columns to render tab as)
function IndentTabs(width)
    let &tabstop=a:width                        " Size to render tab (\t)
    let &shiftwidth=a:width                     " Size of indentation
    let &softtabstop=0                          " Don't mix tabs and spaces on indent
    set noexpandtab                             " Use tabs not spaces
endfunction

" Disable vim replacing the terminal's default bg. Allows transparency to
" still work in vim
function DefaultBg()
    hi! Normal guibg=NONE ctermbg=NONE
    hi! NormalNc guibg=NONE ctermbg=NONE
    hi! SignColumn guibg=NONE ctermbg=NONE
    hi! DiagnosticVirtualTextError guibg=NONE ctermbg=NONE
    hi! DiagnosticVirtualTextWarn guibg=NONE ctermbg=NONE
    hi! DiagnosticVirtualTextInfo guibg=NONE ctermbg=NONE
    hi! DiagnosticVirtualTextHint guibg=NONE ctermbg=NONE
    hi! VertSplit guibg=NONE ctermbg=NONE
    hi! WinSeparator guibg=NONE ctermbg=NONE
endfunction

command -nargs=1 IndentSpaces call IndentSpaces(<q-args>)
command -nargs=1 IndentTabs call IndentTabs(<q-args>)

" Add to vimrc_overrides when terminal uses transparent bg or if you want to
" use default terminal bg color instead of having vim replace
command UseDefaultBg call DefaultBg()

" Automatically make tcd silent to avoid dealing with hit enter prompts
if exists(":tcd")
    cnoreabbrev <expr> tcd getcmdtype() == ':' && getcmdline() ==# 'tcd' ? 'silent tcd' : 'tcd'
endif
cnoreabbrev <expr> lcd getcmdtype() == ':' && getcmdline() ==# 'lcd' ? 'silent lcd' : 'lcd'
cnoreabbrev <expr> cd getcmdtype() == ':' && getcmdline() ==# 'cd' ? 'silent cd' : 'cd'
" --------------------------------------------------------------------------------------------------


" --------------------------------------------------------------------------------------------------
" Configuration
" --------------------------------------------------------------------------------------------------

" Turn on syntax highlight BEFORE messing with colors
syntax enable 

" Fix termguicolors with normal vim in tmux
" Terminal emulator still must support 24-bit color and tmux must be aware of that fact 
" (in PuTTY this requires setting terminal to xterm-256color)
if !has('nvim') && (stridx($TERM, 'screen')==0 || stridx($TERM, 'tmux')==0)
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
endif

" Make undercurls work in vim
if !has('nvim')
    let &t_Cs = "\e[4:3m"
    let &t_Ce = "\e[4:0m"
    let &t_Us = "\e[4:2m"
    let &t_ds = "\e[4:4m"
    let &t_Ds = "\e[4:5m"
    let &t_8u = "\e[58:2::%lu:%lu:%lum"
endif

" Color scheme settings
if $TERM != 'linux'
    set termguicolors                           " Use GUI colors always (unless we know term can't)
                                                " Disable in overrides if terminal doesn't support
    " When using termguicolors, terminals inside vim use these colors
    " These match tango theme I typically use in terminal emulators
    let g:terminal_ansi_colors = [
      \ '#2e3436', '#cc0000', '#4e9a06', '#c4a000',
      \ '#3468a4', '#75507b', '#06989a', '#d3d7cf',
      \ '#555753', '#ef2929', '#8ae234', '#fce94f',
      \ '#729fcf', '#ad7fa8', '#34e2e2', '#eeeeec'
      \ ]
endif
if &t_Co < 16 && $TERM != 'linux'
    set t_Co=16                                 " Allow 16 ANSI colors unless we know the terminal can't
                                                " (only matters if notermguicolors; vim in PuTTY defaults to 8)
endif

" Color scheme settings
" Uses a custom function to load out of my cloned .vimconfig folder
" instead of normal colorschemes because it avoids needing to deal with
" symlinking or copying the colors folder. Which is a mess on windows
" This function can be called in vimrc overrides. Or after changing t_Co
" manually to re-apply the color scheme
function SourceCustomColors(scheme)
    execute 'source ' . $HOME . '/.vimconfig/colors/' . a:scheme . '.vim'
endfunction
command -nargs=1 CustomColors call SourceCustomColors(<q-args>)
CustomColors dark2026

" Editing options
set nowrap                                      " Disable line wrap
set number                                      " Show line numbers
set hidden                                      " Allow unsaved buffers to be hidden
set mouse=a                                     " Enable mouse
set clipboard=unnamedplus                       " System clipboard
                                                " On Linux requires xclip or wl-clipboard
set whichwrap+=<,>,h,l,[,]                      " Wrap between lines
set backspace=indent,eol,start                  " Fixes backspace (mostly on windows)
set cc=100                                      " Default color column (right margin)
set showcmd                                     " Shows counts of selection in visual mode
set laststatus=2                                " Always show status line
set timeout                                     " Enable timeout (match nvim defaults)
set timeoutlen=1000                             " Match nvim default timeoutlen
set ttimeout                                    " Enable ttimeout (match nvim defaults)
set ttimeoutlen=50                              " Match nvim default ttimeoutlen
set belloff=all                                 " No terminal bell
set nobackup                                    " Don't automatically make backup files
set splitright                                  " Split new window to the right
set splitbelow                                  " Split new window to the bottom

" Unmap F1 as help (too easy to hit next to Esc)
noremap <F1> <Nop>
inoremap <F1> <Nop>

" Due to bug in recent vim (9.1) on windows
" Both unnamed and unnamedplus are the same on windows anyway
" But only impacts unnamedplus. Only do this on windows b/c they differ
" elsewhere
if has('win32') || has('win64')
    set clipboard=unnamed
endif

" Indentation
call IndentSpaces(4)                            " Default to 4 space indentation
set smartindent                                 " Preserve indent

" Tab completion
" Only apply on vim (nvim has good defaults)
if !has('nvim')
    set wildignorecase                          " Case insensitive 
    set wildmode=list:longest,full              " Completion behavior
endif

" Look for ctags in the file's current directory and up
" ./ should refer to the file's directory not vim's cwd in a tags setting
set tags=./tags;,tags;

" Cursor settings
if $IN_PUTTY == '1'
    " Fallback that works in PuTTY which doesn't support DECSCUSR 
    " In PuTTY the only dyanmic cursor control which works is
    " \e[=1c -> normal cursor
    " \e[=2c -> big cursor
    " Normal cursor is whatever is selected in the GUI (I assume line cursor
    " in this vimrc)
    " Big cursor is always block. Thus if configured correctly, vim can
    " switch between block and line in PuTTY this way
    if has("nvim")
        set guicursor=
    else
        let &t_SI = ""
        let &t_EI = ""
    endif
  
    if has('nvim')
lua << EOF
        local function nvim_send_raw_cursor(str, do_redraw)
            vim.api.nvim_chan_send(2, str)
            if do_redraw then
                vim.cmd("mode")
                if vim.env.TMUX then
                    vim.defer_fn(function() vim.fn.system("tmux refresh-client") end, 100)
                end
            end
        end
        _G.NvimSendRawCursor = nvim_send_raw_cursor
EOF
    endif

    function! s:SendRawCursor(str, do_redraw)
        " Modify the given escape sequence in tmux to make tmux pass them up
        " tmux passes things it understands like DESCUSR sequences, but not
        " custom ones like are used for PuTTY here
        let l:mod_str = a:str
        if exists('$TMUX')
            let l:mod_str = "\<Esc>Ptmux;" . substitute(l:mod_str, "\<Esc>", "\<Esc>\<Esc>", 'g') . "\<Esc>\\"
        endif

        " Send the sequence to the terminal
        if exists('*echoraw')
            " Vim 8.2+ and this method should work on windows too
            call echoraw(l:mod_str)
            if a:do_redraw
                redraw!
                if exists('$TMUX')
                    call system('tmux refresh-client')
                endif
            endif
        elseif has('nvim')
            " nvim doesn't supoort echoraw
            " NOTE: deferred using vim.schedule due to order of operations
            " issues
            " NOTE: using mode not redraw in nvim b/c redraw is only internal
            " state in nvim, but mode will force full termainl redraw
            let l:esc = nr2char(27)
            let l:lua_str = substitute(l:mod_str, '<Esc>', l:esc, 'g')
            call luaeval('vim.schedule(function() NvimSendRawCursor(_A[1], _A[2]) end)', [l:lua_str, a:do_redraw])
        else
            " Non-windows fallback for vim before 8.0
            if has('unix') && filewritable('/dev/tty')
                call writefile([l:mod_str], '/dev/tty', 'b')
            endif
            if a:do_redraw
                redraw!
                if exists('$TMUX')
                    call system('tmux refresh-client')
                endif
            endif
        endif
    endfunction
    augroup CursorShapePutty
        " At startup (like t_ti)
        call s:SendRawCursor("\<Esc>[=2c\<Esc>[?25l\<Esc>[?25h", v:false)

        " Like t_SI
        autocmd InsertEnter * call s:SendRawCursor("\<Esc>[=1c\<Esc>[?25l\<Esc>[?25h", v:true)
        
        " Like t_EI
        autocmd InsertLeave * call s:SendRawCursor("\<Esc>[=2c\<Esc>[?25l\<Esc>[?25h", v:true)

        " At exit (like t_te)
        autocmd VimLeave * call s:SendRawCursor("\<Esc>[=2c\<Esc>[?25l\<Esc>[?25h", v:false)
    augroup END
else
    " Use standard DECSCUSR settings supported by almost all modern terminals
    if has("nvim")
        " nvim uses guicorsor not escapes to the terminal
        set guicursor=n-v-c-sm:block,i-ci-ve-r-cr-o:ver25
        if has('nvim-0.11')
            set guicursor+=t:block-blinkon500-blinkoff500-TermCursor
        endif
    else
        " vim uses escapes to the terminal
        let &t_SI = "\e[6 q"                        " Insert mode solid line
        let &t_EI = "\e[2 q"                        " Normal mode solid block
        let &t_te = &t_te . "\e[0 q"                " Restore to terminal's default cursor on exit
        let &t_ti = &t_ti . "\e[2 q"                " Same as normal mode on vim start
    endif
endif

" netrw settings
" Note: Do not disable banner because of nvim bug with wl-copy
" https://github.com/neovim/neovim/issues/23650
" On gnome, wl-copy also opens a GUI window, momentarily taking focus from
" vim. With banner disabled and tree style, this "spams" wl-copy
" making everything unusable
" let g:netrw_banner=0
let g:netrw_liststyle=3                         " Tree style
let g:netrw_sort_by = "name"                    " Sort by name
let g:netrw_sort_sequence = '[\/]$,*'           " Puts folders before files

" Custom & remapped commands
command Lex Lexplore 20                         " Lex will use width 20 by default
command CtagsRun execute 'silent !ctags -R --exclude=.git --exclude=venv --exclude=env --exclude=.venv --exclude=.env -R ' . shellescape(substitute(fnamemodify(getcwd(), ':p:h'), '\\', '/', 'g')) | redraw!
command CtagsShow execute 'echo tagfiles()'

" Custom keybinds
nnoremap <leader>l :ls<CR>:b<space>
nnoremap <C-f> :Lex<CR>

" Fix windows terminal being broken when exiting vim/nvim sometimes
" autocmd VimLeave * :redraw!

" --------------------------------------------------------------------------------------------------

