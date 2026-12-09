" Export highlight settings to a csv for portability
" Function generated with gemini & modified
function! ExportColorschemeToCSV(filename)
  let l:lines = ['Group,LinksTo,guifg,guibg,guisp,gui,ctermfg,ctermbg,cterm,term']
  let l:groups = getcompletion('', 'highlight')

  for l:group in l:groups
    let l:id = hlID(l:group)
    let l:trans_id = synIDtrans(l:id)
    let l:links_to = (l:id != l:trans_id) ? synIDattr(l:trans_id, 'name') : ''

    let l:row = [
          \ l:group,
          \ l:links_to,
          \ synIDattr(l:trans_id, 'fg#', 'gui'),
          \ synIDattr(l:trans_id, 'bg#', 'gui'),
          \ synIDattr(l:trans_id, 'sp#', 'gui'),
          \ join(filter(['bold', 'italic', 'underline', 'undercurl', 'reverse', 'standout', 'strikethrough'], 'synIDattr(l:trans_id, v:val, "gui") ==# "1"'), '+'),
          \ synIDattr(l:trans_id, 'fg', 'cterm'),
          \ synIDattr(l:trans_id, 'bg', 'cterm'),
          \ join(filter(['bold', 'italic', 'underline', 'undercurl', 'reverse', 'standout', 'strikethrough'], 'synIDattr(l:trans_id, v:val, "cterm") ==# "1"'), '+'),
          \ join(filter(['bold', 'italic', 'underline', 'undercurl', 'reverse', 'standout', 'strikethrough'], 'synIDattr(l:trans_id, v:val, "term") ==# "1"'), '+')
          \ ]

    call add(l:lines, join(l:row, ','))
  endfor

  call writefile(l:lines, expand(a:filename))
  echo 'Exported ' . len(l:groups) . ' highlight groups to ' . a:filename
endfunction
