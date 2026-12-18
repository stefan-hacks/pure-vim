" ============================================================
"  core/git.vim — tiny git helpers, pure Vimscript (needs git on $PATH)
" ============================================================
" <Leader>gs  status        <Leader>gd  diff buffer against HEAD (q closes)
" <Leader>gb  blame line    <Leader>gl  log of this file
" ============================================================

if !executable('git')
  finish
endif

function! s:Dir() abort
  let l:f = expand('%:p')
  return fnamemodify(l:f !=# '' ? resolve(l:f) : getcwd() . '/x', ':h')
endfunction

function! s:Git(args) abort
  let l:out = systemlist('git -C ' . shellescape(s:Dir()) . ' ' . a:args)
  return [v:shell_error, l:out]
endfunction

function! s:Scratch(name, lines, ft) abort
  botright new
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  setlocal nonumber norelativenumber nowrap
  let &l:filetype = a:ft
  call setline(1, a:lines)
  setlocal nomodifiable
  silent! execute 'file ' . fnameescape(a:name)
  nnoremap <buffer> <silent> q :close<CR>
endfunction

function! s:Status() abort
  let [l:err, l:out] = s:Git('status -sb')
  if l:err
    echo '[pure-vim] not a git repository'
    return
  endif
  call s:Scratch('[git status]', l:out, 'gitcommit')
endfunction

function! s:DiffHead() abort
  if expand('%') ==# ''
    return
  endif
  let [l:err, l:out] = s:Git('show ' . shellescape('HEAD:./' . expand('%:t')))
  if l:err
    echo '[pure-vim] no HEAD version of this file'
    return
  endif
  let l:ft = &filetype
  diffthis
  vertical new
  setlocal buftype=nofile bufhidden=wipe noswapfile
  let &l:filetype = l:ft
  call setline(1, l:out)
  setlocal nomodifiable
  diffthis
  nnoremap <buffer> <silent> q :diffoff!<Bar>close<CR>
endfunction

function! s:Blame() abort
  let [l:err, l:out] = s:Git('blame -L ' . line('.') . ',' . line('.')
        \ . ' -- ' . shellescape(expand('%:t')))
  echo l:err || empty(l:out) ? '[pure-vim] blame unavailable' : l:out[0]
endfunction

function! s:Log() abort
  let [l:err, l:out] = s:Git('log --oneline -n 200 -- ' . shellescape(expand('%:t')))
  if l:err || empty(l:out)
    echo '[pure-vim] no history for this file'
    return
  endif
  call s:Scratch('[git log]', l:out, 'git')
endfunction

command! GitStatus call s:Status()
command! GitDiff   call s:DiffHead()
command! GitBlame  call s:Blame()
command! GitLog    call s:Log()
nnoremap <silent> <Leader>gs :GitStatus<CR>
nnoremap <silent> <Leader>gd :GitDiff<CR>
nnoremap <silent> <Leader>gb :GitBlame<CR>
nnoremap <silent> <Leader>gl :GitLog<CR>
