" vim default color scheme
if exists("syntax_on")
    syntax reset
endif
highlight! clear
if has('nvim')
    colorscheme vim
else
    colorscheme default
endif

