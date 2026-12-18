" ============================================================
"  core/format.vim — safe formatting, pure Vimscript
" ============================================================
" :Format / <Leader>=   format the buffer with 'formatprg' (set per
"                       filetype in ftplugin/), else re-indent with =.
" :TrimWhitespace       strip trailing whitespace.
" The formatter output replaces the buffer ONLY if it exits cleanly and
" is non-empty, so a failing tool can never wipe or garble your text.
" ============================================================

function! s:Format() abort
  let l:view = winsaveview()
  if &formatprg ==# ''
    silent keepjumps normal! gg=G
    call winrestview(l:view)
    return
  endif
  let l:in  = getline(1, '$')
  let l:out = systemlist(&formatprg, l:in)
  if v:shell_error || empty(l:out)
    echohl ErrorMsg
    echom '[pure-vim] formatter failed (' . &formatprg . ')'
          \ . (empty(l:out) ? '' : ': ' . l:out[0])
    echohl None
    return
  endif
  if l:out !=# l:in
    call setline(1, l:out)
    if len(l:out) < line('$')
      silent execute (len(l:out) + 1) . ',$delete _'
    endif
  endif
  call winrestview(l:view)
endfunction

function! s:Trim() abort
  let l:view = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:view)
endfunction

command! -bar Format call s:Format()
command! -bar TrimWhitespace call s:Trim()
nnoremap <silent> <Leader>= :Format<CR>
