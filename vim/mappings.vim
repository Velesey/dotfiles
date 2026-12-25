let mapleader=" "
" Every mapping has a Russian description (AGENTS.md): which-key shows it after a pause on a prefix (Space, g, z...).
" Lua: the desc option. Vimscript mappings have none: Desc {modes} {lhs} {описание} right after one adds it (Neovim only)
command! -nargs=+ Desc call <SID>Desc(<q-args>)
function! s:Desc(args) abort
  if !has('nvim') | return | endif
  let [modes, lhs, desc] = matchlist(a:args, '^\(\S\+\)\s\+\(\S\+\)\s\+\(.*\)')[1:3]
  for m in split(modes, '\zs')
    let d = maparg(lhs, m, 0, 1)
    if empty(d) | echohl WarningMsg | echom 'Desc: no ' . m . ' mapping ' . lhs | echohl None | continue | endif
    call mapset(m, 0, extend(d, {'desc': desc}))
  endfor
endfunction
if has('nvim')
lua << EOF
local ok, wk = pcall(require, 'which-key')
if ok then
  wk.setup({
    -- hide the Cyrillic twins (Russian layout below), they'd double every entry; typed in the popup they still work
    filter = function(m) return not m.lhs:find('[\208\209]') end,
    spec = {
      { '<leader>a', group = 'Claude' },
      { '<leader>g', group = 'Git' },
      { '<leader>i', group = 'Объекты camelCase' },
      { '<C-w>m', group = 'Переместить окно в соседнее' },
      -- plugins' own default mappings
      { '<leader>hp', desc = 'Показать изменение (hunk)' },
      { '<leader>hs', desc = 'Изменение в индекс (git add)', mode = { 'n', 'x' } },
      { '<leader>hu', desc = 'Откатить изменение' },
      { '<leader>tm', desc = 'Режим таблиц вкл/выкл' },
      { '<leader>tt', desc = 'Текст в таблицу', mode = { 'n', 'x' } },
      { '<leader>T', desc = 'Текст в таблицу по разделителю', mode = 'x' },
    },
  })
end
EOF
endif

" reload config without restarting nvim
nnoremap <leader>rr <Cmd>source $MYVIMRC<CR>
Desc n <leader>rr Перечитать конфиг

nmap <C-e> :NERDTreeToggle<CR>
Desc n <C-e> Дерево файлов
nmap <C-e><C-e> :NERDTreeFind<CR>
Desc n <C-e><C-e> Текущий файл в дереве

" easymotion ------------------
let g:EasyMotion_do_mapping = 0 " Disable default mappings
map <Leader>l <Plug>(easymotion-lineforward)
Desc nxo <Leader>l Прыжок вправо по строке
map <Leader>L <Plug>(easymotion-overwin-line)
Desc nxo <Leader>L Прыжок к строке в любом окне
map <Leader>j <Plug>(easymotion-j)
Desc nxo <Leader>j Прыжок к строке ниже
map <Leader>k <Plug>(easymotion-k)
Desc nxo <Leader>k Прыжок к строке выше
map <Leader>h <Plug>(easymotion-linebackward)
Desc nxo <Leader>h Прыжок влево по строке
map <Leader>s <Plug>(easymotion-s2)
Desc nxo <Leader>s Прыжок по двум символам
map <Leader>S <Plug>(easymotion-overwin-f2)
Desc nxo <Leader>S Прыжок по двум символам в любом окне
map <Leader>t <Plug>(easymotion-t2)
Desc nxo <Leader>t Прыжок до двух символов
" normal and visual Space f are rg search (fzf below)
map <Leader>f <Plug>(easymotion-bd-f)
Desc o <Leader>f Прыжок к символу
map <Leader>F <Plug>(easymotion-overwin-f)
Desc nxo <Leader>F Прыжок к символу в любом окне
" /easymotion ------------------

" /camelCase ------------------
map <Leader>w <Plug>CamelCaseMotion_w
Desc nxo <Leader>w Следующее слово camelCase
map <Leader>b <Plug>CamelCaseMotion_b
Desc nxo <Leader>b Предыдущее слово camelCase
map <Leader>e <Plug>CamelCaseMotion_e
Desc nxo <Leader>e Конец слова camelCase
map <Leader>ge <Plug>CamelCaseMotion_ge
Desc nxo <Leader>ge Конец предыдущего слова camelCase

map <Leader>iw <Plug>CamelCaseMotion_iw
Desc nxo <Leader>iw Слово camelCase
map <Leader>ib <Plug>CamelCaseMotion_ib
Desc nxo <Leader>ib Слово camelCase назад
map <Leader>ie <Plug>CamelCaseMotion_ie
Desc nxo <Leader>ie Слово camelCase до конца
" /camelCase ------------------

" windows-style ------------------
nmap <leader>c "*yy
Desc n <leader>c Копировать строку в системный буфер
vmap <leader>c "*y
Desc x <leader>c Копировать в системный буфер

map <leader>v "*p
Desc nxo <leader>v Вставить из системного буфера
" /windows-style ------------------

" copy / cut / delete ---------------------
" d c s (D C S) only delete: the last yank survives them. x cuts (x{motion}, xx line, X to end of line, visual x)
nnoremap d "_d
Desc n d Удалить (без копирования)
xnoremap d "_d
Desc x d Удалить (без копирования)
nnoremap D "_D
Desc n D Удалить до конца строки
nnoremap c "_c
Desc n c Заменить (без копирования)
xnoremap c "_c
Desc x c Заменить (без копирования)
nnoremap C "_C
Desc n C Заменить до конца строки
nnoremap s "_s
Desc n s Заменить символ
xnoremap s "_s
Desc x s Заменить выделение
nnoremap S "_S
Desc n S Заменить строку
nnoremap x d
Desc n x Вырезать
xnoremap x d
Desc x x Вырезать
" xx: x after x (operator pending) is d, so dd; not an nnoremap xx, which makes x wait and a slow xx fail
onoremap x d
Desc o x Вырезать строку (xx)
nnoremap X D
Desc n X Вырезать до конца строки
if has('nvim')
lua << EOF
-- yank history (yanky): p then Ctrl-p/Ctrl-n swaps the pasted text for an older/newer yank; Space y picks one in fzf
local ok_y, yanky = pcall(require, 'yanky')
if ok_y then
  yanky.setup({}) -- it also flashes yanks and pastes (Vim, without yanky, flashes yanks with hlyank: vimrc.vim)
  vim.keymap.set('n', 'p', '<Plug>(YankyPutAfter)', { desc = 'Вставить после' })
  vim.keymap.set('n', 'P', '<Plug>(YankyPutBefore)', { desc = 'Вставить перед' })
  -- visual p as P: the replaced text doesn't take the register
  vim.keymap.set('x', 'p', '<Plug>(YankyPutBefore)', { desc = 'Заменить выделение' })
  vim.keymap.set('x', 'P', '<Plug>(YankyPutBefore)', { desc = 'Заменить выделение' })
  vim.keymap.set({ 'n', 'x' }, 'gp', '<Plug>(YankyGPutAfter)', { desc = 'Вставить после, курсор за ней' })
  vim.keymap.set({ 'n', 'x' }, 'gP', '<Plug>(YankyGPutBefore)', { desc = 'Вставить перед, курсор за ней' })
  vim.keymap.set('n', '<C-p>', '<Plug>(YankyPreviousEntry)', { desc = 'Вставка: старее из истории' })
  -- Ctrl-n starts multi-cursors (g:multi_cursor_start_word_key below); right after p it cycles the history instead
  vim.keymap.set('n', '<C-n>', function() return yanky.can_cycle() and '<Plug>(YankyNextEntry)' or '<Plug>(mc-word)' end,
    { expr = true, remap = true, desc = 'Мультикурсор / вставка: новее из истории' })
  vim.keymap.set('x', '<C-n>', '<Plug>(mc-word)', { desc = 'Мультикурсор' })
  vim.keymap.set('n', '<Leader>y', '<Cmd>YankyRingHistory<CR>', { desc = 'История копирования' })
end
EOF
endif
" /copy / cut / delete ---------------------

map gn :bn<cr>
Desc nxo gn Следующий буфер
map gp :bp<cr>
Desc nxo gp Предыдущий буфер
" Space W — resize mode: h/l narrower/wider, j/k lower/taller, as many times as needed; any other key (Esc) leaves.
" Not Alt-hjkl: macOS terminals pass Option only with "Option as Meta" set. Space w is camelCase w
nnoremap <silent> <Leader>W :call <SID>ResizeMode()<CR>
Desc n <Leader>W Размер окна: hjkl, Esc — выход
let s:resize = {'h': 'vertical resize -5', 'l': 'vertical resize +5', 'j': 'resize -2', 'k': 'resize +2',
      \ 'р': 'vertical resize -5', 'д': 'vertical resize +5', 'о': 'resize -2', 'л': 'resize +2'}
function! s:ResizeMode() abort
  while 1
    redraw | echo '-- Размер окна -- h/l ширина, j/k высота, Esc выход'
    let c = getcharstr()
    if !has_key(s:resize, c) | break | endif
    execute s:resize[c]
  endwhile
  redraw | echo ''
endfunction
" Ctrl-w m hjkl — move the window into its neighbour: under the left/right one, right of the one below/above;
" no neighbour that way — same as Ctrl-w HJKL. Moving into a split needs nvim_win_set_config (Neovim 0.10+)
function! s:WinMoveInto(dir) abort
  let target = win_getid(winnr(a:dir))
  if target == win_getid()
    execute 'wincmd' toupper(a:dir)
  else
    call nvim_win_set_config(0, {'win': target, 'split': a:dir =~# '[hl]' ? 'below' : 'right'})
  endif
endfunction
if has('nvim')
  nnoremap <silent> <C-w>mh <Cmd>call <SID>WinMoveInto('h')<CR>
  Desc n <C-w>mh В окно слева
  nnoremap <silent> <C-w>mj <Cmd>call <SID>WinMoveInto('j')<CR>
  Desc n <C-w>mj В окно снизу
  nnoremap <silent> <C-w>mk <Cmd>call <SID>WinMoveInto('k')<CR>
  Desc n <C-w>mk В окно сверху
  nnoremap <silent> <C-w>ml <Cmd>call <SID>WinMoveInto('l')<CR>
  Desc n <C-w>ml В окно справа
endif

" Esc Esc leaves terminal mode, a single Esc goes to the program (e.g. claude) after timeoutlen
" VimR drops modifiers on Esc, so a Shift/Ctrl-Esc variant can't work
tnoremap <Esc><Esc> <C-\><C-n>
Desc t <Esc><Esc> Выйти из режима терминала
" so in terminal mode that wait is short; timeoutlen is global, hence set on enter and reset to default on leave
" (nvim's terminal-mode events: plain Vim has no TermEnter/TermLeave)
if exists('##TermEnter')
  augroup term_timeoutlen
    autocmd!
    autocmd TermEnter * set timeoutlen=300
    autocmd TermLeave * set timeoutlen&
  augroup END
endif
" fzf runs in a terminal buffer: its Esc closes it at once, without waiting for a second Esc
augroup fzf_esc
  autocmd!
  autocmd FileType fzf tnoremap <buffer> <nowait> <Esc> <Esc>
  autocmd FileType fzf Desc t <Esc> Закрыть fzf
  autocmd FileType fzf call s:FzfMouse()
augroup END
" mouse=r (set.vim) keeps terminal text selection while editing; inside fzf the mouse is on: click moves, double-click opens
function! s:FzfMouse() abort
  if &mouse !=# 'a' | let s:mouse = &mouse | set mouse=a | endif
  autocmd BufLeave <buffer> ++once if exists('s:mouse') | let &mouse = s:mouse | unlet s:mouse | endif
endfunction

" markdown table ------------------
noremap zn f\|
Desc nxo zn Следующая ячейка таблицы
noremap <C-l> f\|
Desc nxo <C-l> Следующая ячейка таблицы
noremap <C-h> F\|
Desc nxo <C-h> Предыдущая ячейка таблицы
noremap zN f\|a
Desc nxo zN Ввод в следующей ячейке
inoremap <C-z>n <ESC>f\|a
Desc i <C-z>n Ввод в следующей ячейке
noremap zp F\|
Desc nxo zp Предыдущая ячейка таблицы
noremap zP F\|i
Desc nxo zP Ввод в предыдущей ячейке
inoremap <C-z>p <ESC>F\|i
Desc i <C-z>p Ввод в предыдущей ячейке

noremap <C-f> :Tabularize /\|<CR>
Desc nxo <C-f> Выровнять таблицу по |
" /markdown table ------------------

" vim-multiple-cursors ---------------------
let g:multi_cursor_use_default_mapping=0
" Neovim: Ctrl-N is mapped to this <Plug> in copy / cut / delete (it also cycles yank history there)
let g:multi_cursor_start_word_key      = has('nvim') && luaeval("pcall(require, 'yanky')") ? '<Plug>(mc-word)' : '<C-N>'
let g:multi_cursor_select_all_word_key = '<A-n>'
let g:multi_cursor_start_key           = 'g<C-N>'
let g:multi_cursor_select_all_key      = 'g<A-n>'
let g:multi_cursor_next_key            = '<C-N>'
let g:multi_cursor_prev_key            = '<C-P>'
let g:multi_cursor_skip_key            = '<C-X>'
let g:multi_cursor_quit_key            = '<Esc>'
" the plugin sets its highlights once, only if missing; :colorscheme (also Space rr) leaves them cleared, not missing,
" and the extra cursors turn invisible: set them again after each colorscheme, as the plugin does
function! s:MultiCursorHl() abort
  highlight multiple_cursors_cursor term=reverse cterm=reverse gui=reverse
  highlight! link multiple_cursors_visual Visual
endfunction
augroup multi_cursor_hl
  autocmd!
  autocmd ColorScheme * call s:MultiCursorHl()
augroup END
call s:MultiCursorHl()
" /vim-multiple-cursors ---------------------

" spelling -------------------
map <Leader>z [sz=1<CR>``
Desc nxo <Leader>z Исправить предыдущую ошибку правописания
map <Leader>Z ]sz=1<CR>``
Desc nxo <Leader>Z Исправить следующую ошибку правописания
map <F3> :setlocal spell! spelllang=ru_yo,en_us<CR>
Desc nxo <F3> Проверка правописания вкл/выкл
" /spelling ------------------

" fzf ---------------------
" Space p — files, Space f — rg. In the popup Ctrl-O goes one directory up, Ctrl-D narrows to a subdirectory
" (picked with fzf, Esc goes back), Ctrl-R goes to the dir the last search ended in, query kept; the header says so.
" Ctrl-H — past searches of both (newest first, this nvim only): Enter reopens one in its dir with its query, Esc goes back
" Tab / Shift-Tab mark lines, Alt-A all, Alt-D none (same as fzf.vim :Rg), Ctrl-A all / none; Enter with several marked sends them to quickfix
function! s:FzfUp(rg, dir, query) abort
  let dir = fnamemodify(a:dir, ':p')
  let spec = {'dir': dir, 'sink*': function('s:FzfUpSink', [a:rg, dir]),
        \ 'options': ['--multi', '--bind', 'alt-a:select-all,alt-d:deselect-all,ctrl-a:toggle-all',
        \             '--print-query', '--expect', 'ctrl-o,ctrl-d,ctrl-r,ctrl-h,ctrl-t,ctrl-x,ctrl-v,esc',
        \             '--header', "Ctrl-O вверх · Ctrl-D подкаталог · Ctrl-R прошлый каталог\n"
        \                       . 'Ctrl-H прошлые поиски · Tab / Alt-A отметить, Enter — в quickfix',
        \             '--query', a:query, '--prompt', fnamemodify(dir, ':~')]}
  if a:rg
    let spec.source = 'rg --column --line-number --no-heading --color=always --smart-case -- ""'
    let spec.options += ['--ansi', '--delimiter', ':', '--nth', '4..', '--preview-window', '+{2}-/2']
  endif
  call fzf#run(fzf#wrap(fzf#vim#with_preview(spec)))
endfunction
function! s:FzfUpSink(rg, dir, lines) abort
  let [query, key] = a:lines[:1]
  " for Space R; Esc is in --expect only so that closing still lands here and is remembered
  let s:fzf_last = [a:rg, a:dir, query]
  if key =~# '^ctrl-[odrh]$'
    call s:FzfPopd()
    " direct call, not a timer: fzf.vim re-focuses a popup opened from a sink, a timer-opened one loses the next key
    if key ==# 'ctrl-o' | return s:FzfUp(a:rg, fnamemodify(a:dir, ':h:h'), query) | endif
    if key ==# 'ctrl-r' | return s:FzfUp(a:rg, get(s:, 'fzf_dir', a:dir), query) | endif
    if key ==# 'ctrl-h' | return s:FzfHist(s:fzf_last) | endif
    " fd: subdirectories without hidden and .gitignored ones (Unity Library/ etc.), each with a trailing /
    return fzf#run(fzf#wrap({'source': 'fd --type d', 'dir': a:dir,
          \ 'sink*': {l -> [s:FzfPopd(), s:FzfUp(a:rg, a:dir . (l[0] ==# 'esc' ? '' : get(l, 1, '')), query)]},
          \ 'options': ['--expect', 'esc', '--prompt', fnamemodify(a:dir, ':~') . ' dir> ']}))
  endif
  " for Ctrl-H: a search with a query, once (the latest first), at most 100
  if query !=# '' | let s:fzf_hist = ([s:fzf_last] + filter(get(s:, 'fzf_hist', []), 'v:val !=# s:fzf_last'))[:99] | endif
  " for Ctrl-R, unless it ended in the window's own cwd: a plain Space p then Esc keeps the narrowed dir
  if a:dir !=# fnamemodify(w:fzf_pushd.origin, ':p') | let s:fzf_dir = a:dir | endif
  if key ==# 'esc' | return | endif
  if len(a:lines) < 3 | return | endif
  if len(a:lines) > 3
    call setqflist(map(a:lines[2:], {_, l -> s:FzfUpQfItem(a:rg, a:dir, l)}))
    copen
    return
  endif
  let [file, lnum, col] = a:rg ? split(a:lines[2], ':')[:2] : [a:lines[2], 0, 0]
  execute get({'ctrl-t': 'tabedit', 'ctrl-x': 'split', 'ctrl-v': 'vsplit'}, key, 'edit') fnameescape(a:dir . file)
  if lnum | call cursor(lnum, col) | endif
endfunction
" back: [rg, dir, query] reopened on Esc
function! s:FzfHist(back) abort
  let hist = get(s:, 'fzf_hist', [])
  call fzf#run(fzf#wrap({'source': map(copy(hist), {i, h -> i . "\t" . (h[0] ? 'текст ' : 'файлы ') . "\t" . fnamemodify(h[1], ':~') . "\t" . h[2]}),
        \ 'sink*': {l -> [s:FzfPopd(), call('s:FzfUp', l[0] ==# 'esc' || len(l) < 2 ? a:back : hist[str2nr(l[1])])]},
        \ 'options': ['--expect', 'esc', '--delimiter', "\t", '--with-nth', '2..', '--tiebreak', 'index', '--prompt', 'Прошлые поиски> ']}))
endfunction
" fzf lcd's this window to the popup dir before the sink and would restore it in the next popup instead
function! s:FzfPopd() abort
  if exists('w:fzf_pushd') | execute w:fzf_pushd.command fnameescape(w:fzf_pushd.origin) | unlet w:fzf_pushd | endif
endfunction
function! s:FzfUpQfItem(rg, dir, line) abort
  if !a:rg | return {'filename': a:dir . a:line} | endif
  let m = matchlist(a:line, '^\(.\{-}\):\(\d\+\):\(\d\+\):\(.*\)')
  return {'filename': a:dir . m[1], 'lnum': m[2], 'col': m[3], 'text': m[4]}
endfunction
" Space R — reopen the last Space p / Space f in the same dir with the same query
function! s:FzfResume() abort
  call call('s:FzfUp', get(s:, 'fzf_last', [0, getcwd(), '']))
endfunction
nnoremap <silent> <Leader>R :call <SID>FzfResume()<CR>
Desc n <Leader>R Повторить последний поиск
nnoremap <silent> <Leader>p :call <SID>FzfUp(0, getcwd(), '')<CR>
Desc n <Leader>p Файлы проекта
nnoremap <silent> <Leader>r :Buffers<CR>
Desc n <Leader>r Открытые буферы
" Space q — close the buffer but keep its window and splits: show the previous buffer, then delete this one (by number, so a lone buffer works too)
" a tmux terminal (below) also ends its tmux session; closing it any other way (:bd!, quitting) only detaches
nnoremap <silent> <Leader>q :call <SID>BufClose()<CR>
Desc n <Leader>q Закрыть буфер, оставить окно
function! s:BufClose() abort
  let b = bufnr('%')
  if !empty(getbufvar(b, 'tmux_id')) | call system(s:tmux + ['kill-session', '-t', '=' . getbufvar(b, 'tmux_id')]) | endif
  exe 'bp | bd' . (getbufvar(b, '&buftype') ==# 'terminal' ? '!' : '') b
endfunction
" :Terminal [name] — terminal in this window, named so airline shows it (it hides unnamed term:// buffers)
" :TerminalClaude (:Claude) — the same with claude running in it; a taken name gets a number
" New... — the same in a new window; split, not :new, which would leave an empty [No Name] buffer behind
" A plain terminal, named <cwd>/term:<name>: it ends with VimR; a project (Space P) saves it and on load starts it afresh
" (a shell, claude when named so).
" :TmuxTerminal / :TmuxClaude (and New...) — the same in tmux (own server, tmux-vimr.conf), so quitting VimR only detaches
" them and what runs inside keeps going. Named <cwd>/tmux:<name>: opening that name (a project's load) reattaches to tmux
" session <dir>/<name>, else starts it; a claude reattached that way comes back unconnected (TerminalOpen)
" Full path: a project restores windows before their :lcd, so a cwd taken at load time would point at another session
let s:tmux = ['tmux', '-L', 'vimr', '-f', expand('<sfile>:p:h') . '/tmux-vimr.conf']
function! s:Terminal(new, cmd, name, tmux) abort
  let base = getcwd() . (a:tmux ? '/tmux:' : '/term:') . a:name
  let name = base | let n = 1
  while bufexists(name) | let n += 1 | let name = base . n | endwhile
  if a:new | split | endif
  " TerminalOpen starts it, with this command
  let s:cmd = a:cmd
  exe 'edit' fnameescape(name)
  let s:cmd = ''
  startinsert
endfunction
" claude started in a terminal connects to this nvim's claudecode.nvim server (vimrc.vim), the env its own terminals get
function! s:ClaudeEnv() abort
  let port = luaeval("package.loaded.claudecode and require('claudecode').state.port or 0")
  return port ? {'CLAUDE_CODE_SSE_PORT': string(port), 'ENABLE_IDE_INTEGRATION': 'true', 'FORCE_CODE_TERMINAL': 'true'} : {}
endfunction
function! s:TerminalOpen() abort
  let name = fnamemodify(expand('<afile>'), ':p')
  let dir = fnamemodify(name, ':h')
  let claude = fnamemodify(name, ':t') =~# '^t\%(mux\|erm\):claude\d*$'
  " :Terminal's command; on a project's load none: a shell, or claude by the name
  let cmd = !empty(get(s:, 'cmd')) ? s:cmd : claude ? 'claude' : ''
  let env = s:ClaudeEnv()
  if fnamemodify(name, ':t') =~# '^term:'
    call jobstart(empty(cmd) ? split(&shell) : cmd, {'term': v:true, 'env': env, 'cwd': isdirectory(dir) ? dir : getcwd()})
  else
    " tmux turns . and : in session names into _, and they'd break -t targets; [5:] drops tmux:
    let b:tmux_id = substitute(dir . '/' . fnamemodify(name, ':t')[5:], '[.:]', '_', 'g')
    " only a new session takes the env (-e): a claude reattached after a VimR restart keeps the old port and stays
    " unconnected. Say so: /ide in it connects it here, if this nvim's start cwd (lock file workspace) holds claude's,
    " else /exit, :TmuxClaude, /resume
    if !empty(env) && claude
      let old = matchstr(system(s:tmux + ['show-environment', '-t', '=' . b:tmux_id, 'CLAUDE_CODE_SSE_PORT']), '=\zs\d\+')
      if !empty(old) && old !=# env.CLAUDE_CODE_SSE_PORT
        call luaeval('vim.notify(_A, vim.log.levels.WARN)', 'Этот claude подключён к закрытому окну VimR: набери в нём /ide и выбери Neovim'
              \ . ' (нет в списке — /exit, затем :TmuxClaude и /resume)')
      endif
    endif
    let opts = flatten(map(items(env), {_, kv -> ['-e', kv[0] . '=' . kv[1]]}))
    " claude (fullscreen /tui) scrolls itself on the wheel, which reaches it only through a tmux with mouse on (else nvim
    " leaves terminal mode, and an outside terminal sends arrows: prompt history). Shells keep it off: the wheel scrolls
    " nvim's scrollback (tmux-vimr.conf). The command only starts a new session, -A attaches to a running one as it is
    call jobstart(s:tmux + ['new-session', '-A', '-s', b:tmux_id, '-c', dir] + opts + (empty(cmd) ? [] : [cmd])
          \ + (claude ? [';', 'set', 'mouse', 'on'] : []), {'term': v:true})
  endif
  " jobstart renamed the buffer to term://...: back to its own full name, so it can't clash with another buffer
  exe 'keepalt file' fnameescape(name)
  " fugitive takes a terminal's repo (git branch in the tabline, :Git) from the window's cwd, not where it was started;
  " after :file, whose BufFilePost unlets b:git_dir; '' falls back to the cwd
  if exists('*FugitiveExtractGitDir') | let b:git_dir = FugitiveExtractGitDir(dir) | endif
endfunction
augroup tmux_terminal
  autocmd!
  autocmd BufReadCmd tmux:*,term:* call s:TerminalOpen()
augroup END
command! -nargs=? Terminal call s:Terminal(0, '', empty(<q-args>) ? 'term' : <q-args>, 0)
command! -nargs=? NewTerminal call s:Terminal(1, '', empty(<q-args>) ? 'term' : <q-args>, 0)
command! TerminalClaude call s:Terminal(0, 'claude', 'claude', 0)
command! Claude TerminalClaude
command! NewTerminalClaude call s:Terminal(1, 'claude', 'claude', 0)
command! -nargs=? TmuxTerminal call s:Terminal(0, '', empty(<q-args>) ? 'term' : <q-args>, 1)
command! -nargs=? NewTmuxTerminal call s:Terminal(1, '', empty(<q-args>) ? 'term' : <q-args>, 1)
command! TmuxClaude call s:Terminal(0, 'claude', 'claude', 1)
command! NewTmuxClaude call s:Terminal(1, 'claude', 'claude', 1)
" Space a — claude: s puts the selection (visual) / this file (normal) into its prompt as an @-mention (claudecode.nvim,
" vimrc.vim); c jumps into this tab's claude window, else shows the last claude buffer / a new claude on the right,
" and from claude (Esc Esc first) jumps back
nnoremap <silent> <Leader>as :call <SID>ClaudeAdd()<CR>
Desc n <Leader>as Файл в Claude
" no claude connected: open one first, as Space a c; claudecode.nvim holds the file until it connects (connection_timeout)
function! s:ClaudeAdd() abort
  let file = expand('%:p')
  if !luaeval("package.loaded.claudecode ~= nil and require('claudecode').is_claude_connected()")
    call s:ClaudeFocus()
  endif
  execute 'ClaudeCodeAdd' fnameescape(file)
endfunction
xnoremap <silent> <Leader>as :ClaudeCodeSend<CR>
Desc x <Leader>as Выделение в Claude
nnoremap <silent> <Leader>ac :call <SID>ClaudeFocus()<CR>
Desc n <Leader>ac Перейти в Claude и обратно
function! s:ClaudeFocus() abort
  let pat = '/t\%(mux\|erm\):claude\d*$'
  if bufname() =~# pat | silent! wincmd p | return | endif
  let wins = filter(range(1, winnr('$')), {_, w -> bufname(winbufnr(w)) =~# pat})
  if !empty(wins) | execute wins[0] . 'wincmd w' | startinsert | return | endif
  let bufs = sort(filter(getbufinfo({'buflisted': 1}), {_, b -> b.name =~# pat}), {a, b -> b.lastused - a.lastused})
  botright vsplit
  if empty(bufs) | call s:Terminal(0, 'claude', 'claude', 0) | else | execute 'buffer' bufs[0].bufnr | startinsert | endif
endfunction
nnoremap <silent> <Leader>f :call <SID>FzfUp(1, getcwd(), '')<CR>
Desc n <Leader>f Поиск по тексту в проекте
" visual: the selection's first line as the query, exact (') and spaces escaped, else fzf matches each word fuzzily
xnoremap <silent> <Leader>f :<C-u>call <SID>FzfUp(1, getcwd(), "'" . escape(getregion(getpos("'<"), getpos("'>"), {'type': visualmode()})[0], ' '))<CR>
Desc x <Leader>f Искать выделенное в проекте
" Space o — file structure like Rider, in source order: LSP symbols in Neovim (roslyn), else ctags (:BTags)
if has('nvim')
lua << EOF
function _G.FzfLspSymbols()
  local res = vim.lsp.buf_request_sync(0, 'textDocument/documentSymbol',
    { textDocument = vim.lsp.util.make_text_document_params() }, 3000) or {}
  local items = {}
  for id, r in pairs(res) do
    vim.list_extend(items, vim.lsp.util.symbols_to_items(r.result or {}, 0, vim.lsp.get_client_by_id(id).offset_encoding))
  end
  table.sort(items, function(a, b) return a.lnum < b.lnum or (a.lnum == b.lnum and a.col < b.col) end)
  return vim.tbl_map(function(it) return it.lnum .. ':' .. it.col .. ':' .. it.text end, items)
end
EOF
endif
function! s:FileStructure() abort
  let items = has('nvim') ? luaeval('FzfLspSymbols()') : []
  if empty(items)
    return fzf#vim#buffer_tags('', 'ctags -f - --sort=no --excmd=number ' . fzf#shellescape(expand('%')),
          \ fzf#vim#with_preview({'placeholder': '{2}:{3..}'}))
  endif
  call fzf#run(fzf#wrap(fzf#vim#with_preview({'source': items, 'sink': function('s:FileStructureSink'),
        \ 'placeholder': fzf#shellescape(expand('%')) . ':{1}',
        \ 'options': ['--layout=reverse-list', '--delimiter', ':', '--with-nth', '3..', '--prompt', 'Symbols> ', '--preview-window', '+{1}-/2']})))
endfunction
function! s:FileStructureSink(line) abort
  normal! m'
  call call('cursor', map(split(a:line, ':')[:1], 'str2nr(v:val)'))
endfunction
nnoremap <silent> <Leader>o :call <SID>FileStructure()<CR>
Desc n <Leader>o Структура файла
" Space Space — every mapping with a description (the which-key names, this buffer's too) and the user commands
" (:MR, :Diffview…, no built-in Ex ones). Enter presses the keys; a command runs, or with arguments goes to the : line.
" palette-synonyms.txt: words searched too but not shown (theme finds :Colors), a command's description before them
" (... | words); a built-in Ex command there is listed
let s:palette_synonyms = expand('<sfile>:p:h') . '/palette-synonyms.txt'
function! s:Palette() abort
  let [syn, desc] = [{}, {}]
  for l in filter(readfile(s:palette_synonyms), 'v:val =~# "^[^# ]\\S*\\s\\+\\S"')
    let [k, desc[k], syn[k]] = matchlist(l, '^\(\S\+\)\s\+\%(\(.\{-}\)\s*|\s*\)\=\(.*\)')[1:3]
  endfor
  let seen = {}
  " buffer-local first: they shadow a global one with the same keys; non-ASCII lhs are the Cyrillic twins
  let maps = filter(nvim_buf_get_keymap(0, 'n') + nvim_get_keymap('n'),
        \ {_, m -> !empty(get(m, 'desc')) && m.lhs !~ '[^\x00-\x7f]' && !has_key(seen, m.lhs) && !empty(extend(seen, {m.lhs: 1}))})
  let s:palette = map(sort(maps, {a, b -> keytrans(a.lhsraw) ># keytrans(b.lhsraw) ? 1 : -1}),
        \ {_, m -> {'keys': m.lhsraw, 'name': keytrans(m.lhsraw), 'text': printf("%-40S \e[36m%s\e[0m", m.desc, keytrans(m.lhsraw))}})
  let cmds = extend(nvim_get_commands({}), nvim_buf_get_commands(0, {}))
  for k in filter(keys(syn), {_, k -> k[0] ==# ':' && !has_key(cmds, k[1:]) && exists(k) == 2})
    let cmds[k[1:]] = {'name': k[1:], 'nargs': '?', 'definition': ''}
  endfor
  " laid out like a mapping, the command where the keys are; with no description of ours its own (a Lua command's desc,
  " else its definition) dimmed and cut
  for c in sort(values(cmds), {a, b -> a.name ># b.name ? 1 : -1})
    let d = get(desc, ':' . c.name, '')
    call add(s:palette, {'cmd': c.name, 'name': ':' . c.name, 'nargs': c.nargs, 'text': printf("%s%-40.40S\e[0m \e[36m:%s\e[0m",
          \ empty(d) ? "\e[2m" : '', empty(d) ? c.definition : d, c.name)})
  endfor
  " git's commands as :Git {name} (fugitive runs it), git's description unless the file has one (key git-push)
  for [name, d] in s:GitCommands()
    let o = get(desc, 'git-' . name, '')
    call add(s:palette, {'cmd': 'Git ' . name, 'name': 'git-' . name, 'nargs': '+',
          \ 'text': printf("%-40.40S \e[36m:Git %s\e[0m", empty(o) ? d : o, name)})
  endfor
  " the synonyms sit after a tab wider than any screen; --no-hscroll keeps a line from scrolling to a match there,
  " no ellipsis: else every line with synonyms ends in ··
  call fzf#run(fzf#wrap({'source': map(copy(s:palette), {i, p -> i . "\t" . p.text . "\t" . get(syn, p.name, '')}),
        \ 'sink': function('s:PaletteSink'), 'options': ['--ansi', '--delimiter', "\t", '--with-nth', '2..', '--tabstop', '1000',
        \ '--no-hscroll', '--ellipsis', '', '--tiebreak', 'index', '--prompt', 'Команды> ']}))
endfunction
" git help -a without the low-level commands and the guides; aliases and external ones (lfs) kept. Once per session
function! s:GitCommands() abort
  if !exists('s:git_cmds')
    let [s:git_cmds, take] = [[], 0]
    for l in systemlist(['git', 'help', '-a'])
      if l !~# '^ ' | let take = l =~# 'Porcelain\|Ancillary\|Others\|External\|aliases' | continue | endif
      if take | call add(s:git_cmds, matchlist(l, '^\s\+\(\S\+\)\s*\(.*\)')[1:2]) | endif
    endfor
  endif
  return s:git_cmds
endfunction
function! s:PaletteSink(line) abort
  let p = s:palette[str2nr(a:line)]
  let [keys, mode] = has_key(p, 'keys') ? [p.keys, 'm'] : [':' . p.cmd . (p.nargs ==# '0' ? "\r" : ' '), 'n']
  " after what fzf.vim feeds a terminal window it returns to (<Plug>(fzf-normal)), else that hits a new popup / the : line
  call timer_start(0, {-> feedkeys(keys, mode)})
endfunction
if has('nvim')
  nnoremap <silent> <Leader><Leader> <Cmd>call <SID>Palette()<CR>
else
  nmap <Leader><Leader> :Commands<CR>
endif
Desc n <Leader><Leader> Команды и сочетания
" Space P — open a saved project (startify session: cwd + open files); :ProjectSave [name] saves it, default is the open project, else the cwd folder
command! -nargs=? -complete=customlist,startify#session_list ProjectSave call mkdir(startify#get_session_path(), 'p') | execute 'SSave!' (!empty(<q-args>) ? <q-args> : filereadable(v:this_session) ? fnamemodify(resolve(v:this_session), ':t') : fnamemodify(getcwd(), ':t')) | redrawtabline
" :ProjectDelete[!] [name] — default is the open project, ! skips the confirm
command! -nargs=? -bang -complete=customlist,startify#session_list ProjectDelete SDelete<bang> <args> | redrawtabline
" :ProjectRename new name — renames the open project
function! s:ProjectRename(name) abort
  let old = resolve(v:this_session) " resolve: loaded via __LAST__ symlink
  if !filereadable(old) | echo 'No project is open' | return | endif
  if index(startify#session_list(''), a:name) >= 0 | echo 'Project already exists: ' . a:name | return | endif
  " save under the new name instead of rename(): SSave also re-points startify's __LAST__ link
  execute 'SSave!' a:name
  call delete(old)
  call rename(s:CmdFile(fnamemodify(old, ':t')), s:CmdFile(a:name)) " its commands (Space d)
  redrawtabline " project name on top (ProjectLabel in vimrc.vim)
endfunction
command! -nargs=1 ProjectRename call s:ProjectRename(<q-args>)
" names of files with unsaved edits, for Space P and :MR, which close everything
" only real file buffers: NERDTree and other nofile/terminal buffers get 'modified' without holding edits
function! UnsavedFiles() abort
  let modified = filter(getbufinfo({'bufmodified': 1}), 'empty(getbufvar(v:val.bufnr, "&buftype"))')
  return map(modified, 'empty(v:val.name) ? "[No Name]" : fnamemodify(v:val.name, ":~:.")')
endfunction
" global and with ...: it is also the click handler of the project name in the tabline (vimrc.vim), which passes 4 args
function! ProjectPick(...) abort
  " from a click (runs on press): swallow its release first, landing outside the popup it takes fzf out of terminal mode
  if a:0
    for _ in range(50)
      if getchar(1) is 0 | sleep 10m | continue | endif
      let c = getchar()
      " after a double click it is <2-LeftRelease>
      if keytrans(c) !~# 'LeftRelease>$' | call feedkeys(type(c) == v:t_number ? nr2char(c) : c) | endif
      break
    endfor
  endif
  " another click (or a double click) while the picker is open would stack a second one: go back into the open one
  let open = filter(getwininfo(), 'getbufvar(v:val.bufnr, "&filetype") ==# "fzf"')
  if !empty(open) | call win_gotoid(open[0].winid) | startinsert | return | endif
  " startify closes every buffer with %bdelete! on load, which drops unsaved edits
  let modified = UnsavedFiles()
  if !empty(modified)
    echohl WarningMsg | echom 'Save first: ' . join(modified, ', ') | echohl None
    return
  endif
  call fzf#run(fzf#wrap({'source': startify#session_list(''), 'sink': function('s:ProjectOpenAfterFzf'), 'options': ['--prompt', 'Projects> ']}))
endfunction
" the sink (and a timer it starts) runs while fzf's terminal mode is still on, where the :normal of a project's terminal window
" fails mid-load and leaves windows half restored: load once that mode is left
function! s:ProjectOpenAfterFzf(name) abort
  if mode() !=# 't' | return s:ProjectOpen(a:name) | endif
  let s:open = a:name
  autocmd ModeChanged t:* ++once call timer_start(0, {-> s:ProjectOpen(s:open)})
endfunction
function! s:ProjectOpen(name) abort
  let cur = ProjectLabel('')
  " already open in another VimR window: switch to it, like Rider, instead of loading it twice
  if a:name !=# cur && s:ProjectFocus(a:name) | return | endif
  " a project is open here: like Rider, offer a new VimR window (vimr CLI passes -c to the new window's nvim); Esc cancels
  if get(g:, 'gui_vimr') && !empty(cur) && a:name !=# cur
    let c = confirm('Open "' . a:name . '" in', "&New window\n&This window", 1)
    if c == 1 | call jobstart(['vimr', '--nvim', '-c', 'call startify#session_load(0, ' . string(a:name) . ')']) | endif
    if c != 2 | return | endif
  endif
  call s:ProjectAskSave(1)
  call startify#session_load(0, a:name)
endfunction
" VimR titles windows 'project — file' (titlestring in vimrc.vim) and lists them in its Window menu; click the matching item
" System Events needs Accessibility for VimR (System Settings > Privacy & Security), macOS asks on first use
function! s:ProjectFocus(name) abort
  if !get(g:, 'gui_vimr') | return 0 | endif
  let out = trim(system(['osascript',
        \ '-e', 'on run argv',
        \ '-e', 'tell application "System Events" to tell process "VimR"',
        \ '-e', 'set ms to menu items of menu "Window" of menu bar 1 whose name starts with (item 1 of argv)',
        \ '-e', 'if ms is {} then return 0',
        \ '-e', 'click item 1 of ms',
        \ '-e', 'end tell',
        \ '-e', 'return 1',
        \ '-e', 'end run', a:name . ' — ']))
  if v:shell_error | echohl ErrorMsg | echom 'Window switch failed (Accessibility for VimR?): ' . out | echohl None | endif
  return out ==# '1'
endfunction
" the Chrome extension (chrome-mr/) runs it in the VimR window of the MR's project: that window to front, :MR url
function! ProjectMR(url) abort
  call s:ProjectFocus(ProjectLabel(''))
  execute 'MR' a:url
endfunction
" Unity (unity-vimr/) opens a script in the VimR window of its project: with focus, that window to front (not in a new
" window: in front already, and System Events can't see its menu bar yet); the file (if any) at the line
function! ProjectEdit(file, line, focus) abort
  if a:focus | call s:ProjectFocus(ProjectLabel('')) | endif
  if empty(a:file) | return | endif
  execute 'drop' fnameescape(a:file)
  if a:line > 0 | execute a:line | execute 'normal! zvzz' | endif
endfunction
" open project: save its files/windows, asking first when ask is set (on switching, and on vim exit outside VimR)
function! s:ProjectAskSave(ask) abort
  let cur = resolve(v:this_session)
  if filereadable(cur) && (!a:ask || confirm('Save project "' . fnamemodify(cur, ':t') . '"?', "&Yes\n&No", 1) == 1)
    call startify#session_write(fnameescape(cur))
  endif
endfunction
augroup project_save
  autocmd!
  " VimR quits with :qa! and doesn't wait for an answer (Cmd-Q), so there it saves without asking
  autocmd VimLeavePre * call s:ProjectAskSave(!get(g:, 'gui_vimr'))
augroup END
" a session restores the cwd it was saved with: ~ when VimR started there, or another one when saved from a window that
" had it (another project's) and so holding none of its files. Then cd to the git root (else the dir) of the file it
" opened (current window, else its first file or terminal), so Terminal/Claude and Space p start in the project;
" the next save records it. Terminals don't count as its files: they start in the cwd, so one opened in a wrong cwd is
" saved there too. The same for a file opened while the cwd is still ~ (VimR starts there; Vifm, :e); any other cwd was
" picked (nvim started in a terminal there)
function! s:ProjectCd(session) abort
  let cwd = getcwd(-1)
  let bufs = filter([bufnr('%')] + range(1, bufnr('$')), {_, b -> buflisted(b) && !empty(bufname(b))
        \ && getbufvar(b, '&buftype') =~# '^\%(terminal\)\=$'})
  " a session's terminals are files until opened: tell them by name (<cwd>/tmux:name, <cwd>/term:name)
  let files = filter(copy(bufs), {_, b -> empty(getbufvar(b, '&buftype')) && bufname(b) !~# '/t\%(mux\|erm\):[^/]*$'})
  let elsewhere = a:session && !empty(files)
        \ && empty(filter(copy(files), {_, b -> stridx(fnamemodify(bufname(b), ':p'), cwd . '/') == 0}))
  if cwd !=# expand('~') && !elsewhere | return | endif
  let dirs = map(files + bufs, {_, b -> fnamemodify(bufname(b), ':p:h')})
  let dir = get(filter(dirs, 'isdirectory(v:val)'), 0, '')
  if empty(dir) | return | endif
  let root = trim(system(['git', '-C', dir, 'rev-parse', '--show-toplevel']))
  execute 'cd' fnameescape(v:shell_error ? dir : root)
endfunction
augroup project_cwd
  autocmd!
  " sessions fire it via doautoall, once per buffer and in a temporary window: run once after, in the session's window
  autocmd SessionLoadPost * call timer_start(0, {-> s:ProjectCd(1)})
  autocmd BufReadPost * if !exists('g:SessionLoad') | call s:ProjectCd(0) | endif
augroup END
nnoremap <silent> <Leader>P :call ProjectPick()<CR>
Desc n <Leader>P Открыть проект
" Space d — the open project's commands (build, tests...): Enter runs one, Ctrl-e edits the list (a file, a command per
" line, its name, if any, after # at the end: dotnet build  # Сборка), Ctrl-o copies ones from other projects.
" Kept in ~/.local/share/nvim/project-commands/<project>
function! s:CmdFile(name) abort
  return stdpath('data') . '/project-commands/' . a:name
endfunction
function! s:CmdList(file) abort
  return filter(filereadable(a:file) ? readfile(a:file) : [], 'v:val =~# "\\S"')
endfunction
" [name, command]: the name is a shell comment, so the line runs as written; the last # (a quoted one before it is the command's)
function! s:CmdSplit(line) abort
  let m = matchlist(a:line, '^\s*\(.*\S\)\s\+#\s*\(.\{-}\)\s*$')
  return empty(m) ? ['', trim(a:line)] : [m[2], m[1]]
endfunction
" fzf entries for [project, line] pairs: the index (hidden, --with-nth 2..), then project, name, command in columns
function! s:CmdEntries(pairs) abort
  let rows = map(copy(a:pairs), {_, p -> [p[0]] + s:CmdSplit(p[1])})
  let wp = max(map(copy(rows), {_, r -> strdisplaywidth(r[0])}))
  let wn = max(map(copy(rows), {_, r -> strdisplaywidth(r[1])}))
  return map(rows, {i, r -> i . "\t" . s:CmdCol(r[0], wp, 35) . s:CmdCol(r[1], wn, 1) . r[2]})
endfunction
" a column padded to width, in an ANSI color (35 magenta, 1 bold); none when the whole column is empty
function! s:CmdCol(text, width, color) abort
  return a:width ? "\e[" . a:color . 'm' . a:text . repeat(' ', a:width - strdisplaywidth(a:text)) . "\e[0m  " : ''
endfunction
let s:cmd_fzf = ['--ansi', '--delimiter', "\t", '--with-nth', '2..']
function! s:Cmds() abort
  let name = ProjectLabel('')
  if empty(name) | echo 'No project is open' | return | endif
  let file = s:CmdFile(name)
  let list = s:CmdList(file)
  call fzf#run(fzf#wrap({'source': s:CmdEntries(map(copy(list), {_, l -> ['', l]})), 'sink*': function('s:CmdSink', [file, list]),
        \ 'options': s:cmd_fzf + ['--expect', 'ctrl-e,ctrl-o', '--prompt', name . '> ', '--header',
        \ "Enter — запустить, Ctrl-o — взять из других проектов\nCtrl-e — править: команда на строку, название в конце после #"]}))
endfunction
function! s:CmdSink(file, list, lines) abort
  if a:lines[0] ==# 'ctrl-e'
    call mkdir(fnamemodify(a:file, ':h'), 'p')
    execute 'botright 10split' fnameescape(a:file)
  elseif a:lines[0] ==# 'ctrl-o'
    let pairs = []
    for f in glob(fnamemodify(a:file, ':h') . '/*', 0, 1)
      if f !=# a:file | let pairs += map(s:CmdList(f), {_, l -> [fnamemodify(f, ':t'), l]}) | endif
    endfor
    call fzf#run(fzf#wrap({'source': s:CmdEntries(pairs), 'sink*': function('s:CmdCopy', [a:file, map(copy(pairs), 'v:val[1]')]),
          \ 'options': s:cmd_fzf + ['--multi', '--prompt', 'Copy> ', '--header', 'Tab — отметить, Enter — добавить в ' . fnamemodify(a:file, ':t')]}))
  elseif len(a:lines) > 1
    call s:CmdRun(a:list[str2nr(a:lines[1])])
  endif
endfunction
" appends the picked ones whose command it doesn't have yet (named or not), then back to the list
function! s:CmdCopy(file, list, lines) abort
  let have = map(s:CmdList(a:file), 's:CmdSplit(v:val)[1]')
  let add = []
  for l in map(copy(a:lines), {_, e -> a:list[str2nr(e)]})
    let c = s:CmdSplit(l)[1]
    if index(have, c) < 0 | call add(add, l) | call add(have, c) | endif
  endfor
  call mkdir(fnamemodify(a:file, ':h'), 'p')
  call writefile(add, a:file, 'a')
  call s:Cmds()
endfunction
" output in a terminal at the bottom, in the project root; the cursor stays put. A rerun restarts its command (its window
" if shown); another takes a finished run's window, or splits off beside the running ones
function! s:CmdRun(cmd) abort
  let back = win_getid()
  let wins = filter(getwininfo(), {_, w -> !empty(getbufvar(w.bufnr, 'project_cmd'))})
  let free = filter(copy(wins), {_, w -> getbufvar(w.bufnr, 'project_cmd') ==# a:cmd})
        \ + filter(copy(wins), {_, w -> jobwait([getbufvar(w.bufnr, '&channel')], 0)[0] != -1})
  if !empty(free) | call win_gotoid(free[0].winid)
  elseif !empty(wins) | call win_gotoid(wins[-1].winid) | rightbelow vsplit
  else | botright 15split | endif
  enew
  for b in getbufinfo()
    if get(b.variables, 'project_cmd', '') ==# a:cmd | execute 'bwipeout!' b.bufnr | endif
  endfor
  let buf = bufnr()
  call jobstart(a:cmd, {'term': v:true, 'cwd': getcwd(-1), 'on_exit': {... -> s:CmdDone(buf)}})
  " unlisted: kept out of the session (its windows are closed before a save, vimrc.vim) and of the buffer list
  setlocal nobuflisted
  let b:project_cmd = a:cmd
  call win_gotoid(back)
endfunction
" a finished run goes away with its window; hidden already: now
function! s:CmdDone(buf) abort
  if !bufexists(a:buf) | return | endif
  if empty(win_findbuf(a:buf)) | execute 'bwipeout!' a:buf | else | call setbufvar(a:buf, '&bufhidden', 'wipe') | endif
endfunction
nnoremap <silent> <Leader>d :call <SID>Cmds()<CR>
Desc n <Leader>d Команды проекта
" /fzf ---------------------

" change line with template
map <Leader>x _yiw"zPf$Plxj
Desc nxo <Leader>x Строка по шаблону из регистра z

" lsp ---------------------
" completion menu: Enter accepts the selected item (like Ctrl-y), otherwise a normal Enter
inoremap <expr> <CR> complete_info(['selected']).selected != -1 ? "\<C-y>" : "\<CR>"
Desc i <CR> Принять пункт автодополнения
if has('nvim')
lua << EOF
-- Tab accepts the Copilot ghost text (vimrc.vim), otherwise a normal Tab
vim.keymap.set('i', '<Tab>', function()
  if not vim.lsp.inline_completion.get() then return '<Tab>' end
end, { expr = true, desc = 'Принять подсказку Copilot' })
-- F8 — next error (LSP diagnostics) with its message, like VS Code; after the last one wraps to the first
vim.keymap.set('n', '<F8>', function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, float = true })
end, { desc = 'Следующая ошибка' })
-- :LspHighlight — LSP semantic highlight off/on in all buffers: Roslyn's paints over treesitter, e.g. in inactive #if code
vim.api.nvim_create_user_command('LspHighlight', function()
  local on = not vim.lsp.semantic_tokens.is_enabled()
  vim.lsp.semantic_tokens.enable(on)
  vim.notify('LSP-подсветка ' .. (on and 'вкл' or 'выкл'))
end, { desc = 'LSP-подсветка: выкл/вкл' })
-- gf / gF also open a path a hard wrap split over lines: claude's TUI (any terminal app) breaks a long path at the
-- window edge and indents the rest. The part under the cursor, if it touches its line's edge, joins the parts at the
-- edges of the next/previous lines (3 each way); the longest join that is a file wins. Else (or no join needed)
-- the built-in gf / gF
local function wrapped_file()
  local lnum, col = unpack(vim.api.nvim_win_get_cursor(0))
  local function part(l, pat) -- fname chars in line l: text, start, end (byte offsets, end exclusive)
    local m = vim.fn.matchstrpos(vim.fn.getline(l), pat)
    return m[1], m[2], m[3]
  end
  local cur, s, e = part(lnum, '\\f*\\%' .. (col + 1) .. 'c\\f\\+')
  if cur == '' then return end
  local before, after = {}, {}
  local l, edge = lnum, e
  while #after < 3 and edge >= #vim.fn.getline(l):gsub('%s+$', '') do
    local t, _, te = part(l + 1, '^\\s*\\zs\\f\\+')
    if t == '' then break end
    l, edge = l + 1, te
    after[#after + 1] = { t, l, te }
  end
  l, edge = lnum, s
  while #before < 3 and edge <= #vim.fn.getline(l):match('^%s*') do
    local t, ts = part(l - 1, '\\f\\+\\ze\\s*$')
    if t == '' then break end
    l, edge = l - 1, ts
    before[#before + 1] = t
  end
  local best
  for i = 0, #before do
    for j = 0, #after do
      local name = cur
      for k = 1, i do name = before[k] .. name end
      for k = 1, j do name = name .. after[k][1] end
      name = name:gsub('[.,:;!]+$', '') -- trailing punctuation, as gf drops it
      if (i + j > 0) and (not best or #name > #best.name) and vim.fn.findfile(name) ~= '' then
        best = { name = name, l = j == 0 and lnum or after[j][2], e = j == 0 and e or after[j][3] }
      end
    end
  end
  if not best then return end
  return vim.fn.findfile(best.name), vim.fn.getline(best.l):sub(best.e + 1):match('^[:(](%d+)')
end
-- open: edit / split / tabedit, as the built-in key does; line: jump to the number after the path (the F keys)
local function goto_file(keys, open, line)
  local f, nr = wrapped_file()
  if not f then
    local ok, err = pcall(vim.cmd, 'normal! ' .. vim.keycode(keys))
    if not ok then vim.api.nvim_echo({ { err:match('E%d+:.*') or err } }, true, { err = true }) end
    return
  end
  vim.cmd[open](vim.fn.fnameescape(f))
  if line and nr then vim.cmd(nr) end
end
for _, m in ipairs({
  { 'gf', 'edit', false, 'Открыть файл под курсором' },
  { 'gF', 'edit', true, 'Открыть файл на его строке' },
  { '<C-w>f', 'split', false, 'Файл под курсором в сплите' },
  { '<C-w>F', 'split', true, 'Файл на его строке в сплите' },
  { '<C-w>gf', 'tabedit', false, 'Файл под курсором во вкладке' },
  { '<C-w>gF', 'tabedit', true, 'Файл на его строке во вкладке' },
}) do
  vim.keymap.set('n', m[1], function() goto_file(m[1], m[2], m[3]) end, { desc = m[4] })
end
-- usages in fzf.vim with preview, Enter jumps to the selected one
local function usages()
  vim.lsp.buf.references(nil, { on_list = function(t)
    local lines = vim.tbl_map(function(it)
      return ('%s:%d:%d:%s'):format(vim.fn.fnamemodify(it.filename, ':.'), it.lnum, it.col, vim.trim(it.text))
    end, t.items)
    vim.fn['fzf#run'](vim.fn['fzf#wrap']('usages', vim.fn['fzf#vim#with_preview']({
      source = lines,
      options = { '--delimiter', ':', '--preview-window', '+{2}-/2', '--prompt', 'Usages> ' },
      sink = function(line)
        local f, l, c = line:match('^(.-):(%d+):(%d+):')
        vim.cmd("normal! m'")
        vim.cmd.edit(vim.fn.fnameescape(f))
        vim.api.nvim_win_set_cursor(0, { tonumber(l), tonumber(c) - 1 })
      end,
    })))
  end })
end

vim.api.nvim_create_autocmd('LspAttach', { group = vim.api.nvim_create_augroup('lsp_keymaps', {}), callback = function(ev)
  -- gd like IdeaVim: jump to the definition, or list usages when already on it
  vim.keymap.set('n', 'gd', function()
    local line, file = vim.fn.line('.'), vim.api.nvim_buf_get_name(0)
    vim.lsp.buf.definition({ on_list = function(t)
      local it = t.items[1]
      if #t.items == 1 and it.filename == file and it.lnum == line then
        return usages()
      end
      vim.fn.setqflist({}, ' ', t)
      vim.cmd(#t.items == 1 and 'cfirst' or 'copen')
    end })
  end, { buffer = ev.buf, desc = 'Определение (на нём самом — использования)' })
  vim.keymap.set('n', '<F12>', usages, { buffer = ev.buf, desc = 'Использования' })
  -- Space+m: menu of LSP commands, (key) is the direct shortcut
  vim.keymap.set('n', '<leader>m', function()
    local items = {
      { 'Code actions (gra)', vim.lsp.buf.code_action },
      { 'Rename (grn)', vim.lsp.buf.rename },
      { 'Definition (gd)', vim.lsp.buf.definition },
      { 'Usages (F12)', usages },
      { 'Implementations (gri)', vim.lsp.buf.implementation },
      { 'Type definition', vim.lsp.buf.type_definition },
      { 'Incoming calls', vim.lsp.buf.incoming_calls },
      { 'Hover docs (K)', vim.lsp.buf.hover },
      { 'File symbols (gO)', vim.lsp.buf.document_symbol },
      { 'Project symbols', vim.lsp.buf.workspace_symbol },
      { 'Format file', vim.lsp.buf.format },
      { 'File errors', vim.diagnostic.setloclist },
      { 'Project errors', vim.diagnostic.setqflist },
      { 'Roslyn: restart', function() vim.cmd('Roslyn restart') end },
      { 'Roslyn: choose .sln', function() vim.cmd('Roslyn target') end },
    }
    vim.ui.select(items, { prompt = 'LSP', format_item = function(i) return i[1] end },
      function(i) if i then i[2]() end end)
  end, { buffer = ev.buf, desc = 'Меню LSP' })
end })
EOF
endif
" /lsp ---------------------

" git changes (diffview) ---------------------
" Space gd — uncommitted changes, Space gm — branch vs origin default branch (like a MR),
" Space gh — current file history, Space gH — repo log. q closes, Tab/S-Tab next/prev file, g? help
if has('nvim')
lua << EOF
local ok, diffview = pcall(require, 'diffview')
if ok then
  local q = { { 'n', 'q', '<Cmd>DiffviewClose<CR>', { desc = 'Закрыть diffview' } } }
  diffview.setup({
    use_icons = pcall(require, 'nvim-web-devicons'), -- diffview errors on icons without it
    enhanced_diff_hl = true, -- deleted lines (left) red: vim paints lines missing in the other window as added on both sides
    -- a project reopening a gitlab.nvim review as a plain diffview leaves it without gitlab's keymaps: c gives E21
    restore_session = false,
    -- diffview's windows inherit the window's :lcd (a project may keep a subdir); gitlab.nvim runs git diff there with
    -- repo-relative paths, gets nothing and sends every line as unchanged: GitLab 400 "line_code can't be blank"
    hooks = { view_opened = function(view)
      local root = view.adapter and view.adapter.ctx.toplevel
      if not root then return end
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(view.tabpage)) do
        vim.api.nvim_win_call(win, function() vim.cmd.lcd(vim.fn.fnameescape(root)) end)
      end
    end },
    -- g Ctrl-x: side by side, top/bottom, one window (inline; a gitlab.nvim review can't comment deleted lines there)
    view = { cycle_layouts = { default = { 'diff2_horizontal', 'diff2_vertical', 'diff1_inline' } } },
    keymaps = { view = q, file_panel = q, file_history_panel = q },
  })
  -- desert paints filler lines (DiffDelete) bright purple: faint gray dashes in diffview instead.
  -- Not DiffDelete itself: gitgutter derives its sign colors from it. :colorscheme clears it, so reapply
  local function dim_filler() vim.api.nvim_set_hl(0, 'DiffviewDiffDeleteDim', { fg = '#4e4e4e', ctermfg = 239 }) end
  dim_filler()
  vim.api.nvim_create_autocmd('ColorScheme', { callback = dim_filler })
end

-- GitLab MR review, plugin's default keys: glc choose MR, glS review current branch, gld discussions,
-- glA approve, gls summary, glQ close, g? help. In the diff: c comment, s suggestion
local ok_gl, gitlab = pcall(require, 'gitlab')
if ok_gl then
  gitlab.setup({
    -- on the MR's branch with a clean tree the diff's right side is the real file: LSP, gd and edits work in the review
    reviewer_settings = { diffview = { imply_local = true } },
    -- token from glab's login for the origin host, so no token lives in dotfiles or env
    auth_provider = function()
      local remote = vim.trim(vim.fn.system({ 'git', 'remote', 'get-url', 'origin' }))
      local host = (remote:match('^%w+://([^/]+)') or remote:match('^[^@]+@([^:]+):') or ''):gsub('^.*@', ''):gsub(':%d+$', '')
      local token = vim.trim(vim.fn.system({ 'glab', 'config', 'get', 'token', '--host', host }))
      if vim.v.shell_error ~= 0 or token == '' then
        local err = 'gitlab.nvim: no glab token for "' .. host .. '", run: glab auth login --hostname ' .. host
        vim.notify(err, vim.log.levels.ERROR)
        return nil, nil, err
      end
      return token, 'https://' .. host, nil
    end,
  })
  -- shortcut: gitlab.nvim copies colors as gui hex, so without 'termguicolors' (tmux, old terminals) every :colorscheme
  -- errors; here it just leaves its tree uncolored. Drop once fixed upstream (lua/gitlab/colors.lua)
  for _, au in ipairs(vim.api.nvim_get_autocmds({ event = 'ColorScheme' })) do
    if au.desc == 'Set up highlight groups' and au.callback then
      vim.api.nvim_del_autocmd(au.id)
      vim.api.nvim_create_autocmd({ 'VimEnter', 'ColorScheme' }, { callback = function() pcall(au.callback) end })
    end
  end
  -- switching MRs restarts gitlab.nvim's server but its clear_data keeps the cache (ipairs over a keyed table): comments
  -- went out with the previous MR's SHAs, GitLab answered 500. Only what the new review doesn't refetch: the open
  -- discussions window reads the rest every 100 ms. Drop once fixed upstream (FIXME in lua/gitlab/state.lua)
  local gl_state = require('gitlab.state')
  local clear_data = gl_state.clear_data
  gl_state.clear_data = function()
    clear_data()
    gl_state.MR_REVISIONS, gl_state.MERGEABILITY = nil, nil
  end
  -- diffview's inline layout keeps the old side as a_file with no window; gitlab.nvim reads layout.a.file and errors.
  -- Give it that side: comments then work on new and unchanged lines (deleted ones are virtual lines, no cursor there)
  local reviewer = require('gitlab.reviewer')
  local get_layout = reviewer.get_layout
  reviewer.get_layout = function()
    local l = get_layout()
    if not (l and not l.a and l.a_file) then return l end
    return setmetatable({ a = { file = l.a_file, focus = function() l.b:focus() end } }, { __index = l })
  end
  -- a review (:MR, glc, glS) starts clean: every tab, window and buffer open before it is closed. One empty tab stays:
  -- glQ can't close the only one. bdelete without ! keeps a buffer with unsaved edits; a terminal needs !, it ends (a tmux
  -- one only detaches). Space d's runs are unlisted: they lose the window and finish in the background
  local open_review = reviewer.open
  reviewer.open = function()
    reviewer.tabid = nil -- else a review closed here is reported closed late, and the new one is taken for it
    vim.cmd('tabnew | tabonly!')
    for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if b.bufnr ~= vim.api.nvim_get_current_buf() then
        vim.cmd(('silent! bdelete%s %d'):format(vim.bo[b.bufnr].buftype == 'terminal' and '!' or '', b.bufnr))
      end
    end
    open_review()
  end
  -- :MR — pick an open MR; with local changes pick Stash or Reset; then in the background: stash or drop all changes,
  -- untracked too (Unity leaves .meta of folders the MR's branch tracks, and checkout refuses to overwrite them),
  -- fetch, check out its branch at origin's tip, open the review. glc does the same but blocks VimR for the checkout.
  -- Reset keeps ignored files (Library/ etc.: dropping them means a full Unity reimport).
  -- A stale local branch is moved to origin's tip before the checkout (fetch b:b, fast-forward only), so files are
  -- rewritten once, not checked out old and then fast-forwarded. Back: :Git checkout - | Git stash pop
  local mr_checkout = [[
    set -e
    if [ -n "$(git status --porcelain)" ]; then
      if [ "$2" = reset ]; then git reset -q --hard; git clean -q -fd; echo reset
      else git stash push -q -u -m 'before MR review'; echo stashed; fi
    fi
    git fetch -q origin
    if [ "$(git branch --show-current)" = "$1" ]; then git merge -q --ff-only '@{u}' || true
    else
      if git show-ref -q --verify "refs/heads/$1"; then git fetch -q origin "$1:$1" || true; fi
      git checkout -q "$1"
    fi
  ]]
  local function notify_err(msg) vim.notify(msg, vim.log.levels.ERROR) end
  local function open_mr(mr)
    if not mr then return end
    -- not on disk yet, so neither the stash nor the checkout below would see them
    local unsaved = vim.fn.UnsavedFiles()
    if #unsaved > 0 then return notify_err('Save first: ' .. table.concat(unsaved, ', ')) end
    local function switch(mode)
      if require('gitlab.reviewer').is_open then require('gitlab.reviewer').close() end
      vim.notify('MR !' .. mr.iid .. ': switching to ' .. mr.source_branch .. '...')
      vim.system({ 'sh', '-c', mr_checkout, 'sh', mr.source_branch, mode }, { text = true }, vim.schedule_wrap(function(r)
        if r.code ~= 0 then return notify_err('MR checkout: ' .. r.stderr) end
        if r.stdout:find('stashed') then vim.notify('Local changes stashed ("before MR review")') end
        if r.stdout:find('reset') then vim.notify('Local changes and untracked files deleted') end
        -- what glc does after its checkout; a running server still holds the previous branch's MR
        local state = require('gitlab.state')
        state.chosen_mr_iid = mr.iid
        if state.go_server_running then require('gitlab.server').restart(gitlab.review) else gitlab.review() end
      end))
    end
    local changes = vim.fn.systemlist({ 'git', 'status', '--porcelain' })
    if #changes == 0 then return switch('stash') end
    -- straight from the MR picker's sink: fzf.vim focuses a popup opened there
    local modes = { { 'stash', 'Stash: keep them in git stash' }, { 'reset', 'Reset: delete them and all untracked files' } }
    vim.ui.select(modes, { prompt = #changes .. ' local changes', format_item = function(m) return m[2] end },
      function(m) if m then switch(m[1]) end end)
  end
  -- :MR {url} — that MR, without the picker (the Chrome extension in chrome-mr/ passes the page's url)
  vim.api.nvim_create_user_command('MR', function(o)
    if o.args ~= '' then
      local iid = o.args:match('/merge_requests/(%d+)$')
      if not iid then return notify_err('Not an MR url: ' .. o.args) end
      return vim.system({ 'glab', 'mr', 'view', iid, '-F', 'json' }, { text = true }, vim.schedule_wrap(function(r)
        if r.code ~= 0 then return notify_err('glab mr view: ' .. r.stderr) end
        local mr = vim.json.decode(r.stdout)
        -- iids are per GitLab project: in another project's repo the same number is a different MR
        if mr.web_url:lower() ~= o.args:lower() then return notify_err(o.args .. ' is not an MR of ' .. vim.fn.getcwd()) end
        open_mr(mr)
      end))
    end
    vim.system({ 'glab', 'mr', 'list', '-F', 'json', '--per-page', '100' }, { text = true }, vim.schedule_wrap(function(list)
      if list.code ~= 0 then return notify_err('glab mr list: ' .. list.stderr) end
      vim.ui.select(vim.json.decode(list.stdout), { prompt = 'MR', format_item = function(m)
        return ('!%d %s [%s -> %s] (%s)'):format(m.iid, m.title, m.source_branch, m.target_branch, m.author.name)
      end }, open_mr)
    end))
  end, { nargs = '?' })
end
-- Space g p, :Git pull [args] (below) — git pull in a terminal split at the bottom, focused at once: its output shows as
-- it goes, VimR doesn't freeze on the network (fugitive's :Git pull waits for it); when it ends, open buffers reload
-- from disk and the tabline's ↑↓ count again. q closes it.
-- No prompts: one for a password would wait in normal mode unnoticed, so it fails instead
function _G.GitPull(args)
  vim.cmd('botright 12new')
  vim.bo.bufhidden = 'wipe'
  vim.fn.jobstart(vim.list_extend({ 'git' }, vim.split(args, '%s+', { trimempty = true })), { term = true,
    env = { GIT_TERMINAL_PROMPT = '0' }, on_exit = function() vim.cmd('checktime | call fugitive#DidChange()') end })
  vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buffer = true, desc = 'Закрыть вывод git pull' })
end
vim.keymap.set('n', '<leader>gp', function() GitPull('pull') end, { desc = 'Подтянуть изменения (git pull)' })
EOF
" :Git pull [args] goes to GitPull (above), other :Git to fugitive as before; set at VimEnter, as plugins load after this
" file and fugitive's own :Git would replace it
autocmd VimEnter * ++once command! -bang -nargs=? -range=-1 -complete=customlist,fugitive#Complete Git
      \ if <q-args> =~# '^\s*pull\%(\s\|$\)' | call v:lua.GitPull(<q-args>)
      \ | else | exe fugitive#Command(<line1>, <count>, +"<range>", <bang>0, "<mods>", <q-args>) | endif
nnoremap <leader>gd <Cmd>DiffviewOpen<CR>
Desc n <leader>gd Незакоммиченные изменения
nnoremap <leader>gm <Cmd>exe 'DiffviewOpen' get(systemlist('git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null'), 0, 'origin/master') . '...HEAD'<CR>
Desc n <leader>gm Ветка против основной (как MR)
nnoremap <leader>gh <Cmd>DiffviewFileHistory %<CR>
Desc n <leader>gh История файла
nnoremap <leader>gH <Cmd>DiffviewFileHistory<CR>
Desc n <leader>gH История репозитория
endif
" Space g s — changed files (git status) in fzf with their diff as the preview, like telescope's git_status
nnoremap <silent> <leader>gs :GFiles?<CR>
Desc n <leader>gs Изменённые файлы (git status)
" /git changes ---------------------

" Russian layout ---------------------
" ruscmd (vimrc.vim) remaps single Cyrillic keys and built-in combos, not other mappings: Space з never reaches Space p.
" So every mapping, buffer-local ones too, gets a Cyrillic twin: Space з, Ctrl-w ьд, пв (LSP gd).
" Ctrl/Alt + Cyrillic arrive as <C-ц>/<M-р> (VimR; Alt in a terminal too) and are remapped to their Latin keys
" Plain Vim (~/.vimrc) gets no twins (they're Lua), so it keeps the ones it needs by hand
if !has('nvim')
  nmap <leader>с "*yy
  vmap <leader>с "*y
  map <leader>м "*p
  inoremap <C-z>т <ESC>f\|a
  inoremap <C-z>з <ESC>F\|i
  nmap вы  <Plug>Dsurround
  nmap сы  <Plug>Csurround
  nmap сЫ  <Plug>CSurround
  nmap ны  <Plug>Ysurround
  nmap нЫ  <Plug>YSurround
  nmap ныы <Plug>Yssurround
  nmap нЫы <Plug>YSsurround
  nmap нЫЫ <Plug>YSsurround
  xmap пЫ  <Plug>VgSurround
  map <Leader>я [sz=1<CR>``
  map <Leader>Я ]sz=1<CR>``
endif
if has('nvim')
lua << EOF
local en = [[qwertyuiop[]asdfghjkl;'zxcvbnm,.QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>`~]]
local tr = {}
for i, c in ipairs(vim.fn.split([[йцукенгшщзхъфывапролджэячсмитьбюЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮёЁ]], [[\zs]])) do
  tr[en:sub(i, i)] = c
end
local modes = { 'n', 'x', 'o', 'i', 'c', 't' }

-- plain chars through tr, <keys> kept; with mods also <C-w>/<M-h> → <C-ц>/<M-р>
-- (both are needed: a terminal sends Ctrl + Cyrillic as plain Ctrl-W, VimR as <C-ц>)
local function twin(lhs, mods)
  local out, i = {}, 1
  while i <= #lhs do
    local key = lhs:match('^<[^<>]+>', i)
    if key then
      local mod, ch = key:match('^<([CMA])%-(%a)>$')
      local r = mods and mod and tr[mod == 'C' and ch:lower() or ch]
      out[#out + 1] = r and ('<' .. mod .. '-' .. r .. '>') or key
      i = i + #key
    else
      local c = lhs:sub(i, i)
      out[#out + 1] = tr[c] or c
      i = i + 1
    end
  end
  return table.concat(out)
end

local function add_twins(buf)
  for _, mode in ipairs(modes) do
    local maps = buf and vim.api.nvim_buf_get_keymap(buf, mode) or vim.api.nvim_get_keymap(mode)
    local have = {}
    for _, m in ipairs(maps) do have[m.lhs] = true end
    for _, m in ipairs(maps) do
      -- Insert/Cmdline/Terminal only after Ctrl/Alt: a plain-letter twin there would fire while typing Russian text
      if not m.lhs:find('^<Plug>') and not m.lhs:find('^<SNR>') and (mode:match('[nxo]') or m.lhs:find('^<[CMA]%-')) then
        for _, mods in ipairs({ false, true }) do
          local lhs = twin(m.lhs, mods)
          if not have[lhs] then
            have[lhs] = true
            local opts = { noremap = m.noremap == 1, silent = m.silent == 1, expr = m.expr == 1, nowait = m.nowait == 1,
                           script = m.script == 1, callback = m.callback, desc = m.desc,
                           replace_keycodes = m.expr == 1 and m.replace_keycodes == 1 or nil }
            if buf then pcall(vim.api.nvim_buf_set_keymap, buf, mode, lhs, m.rhs or '', opts)
            else pcall(vim.api.nvim_set_keymap, mode, lhs, m.rhs or '', opts) end
          end
        end
      end
    end
  end
end

-- built-in Ctrl/Alt commands (Ctrl-o, Ctrl-r, Ctrl-w w...) and mappings reached through them; Ctrl-х = Ctrl-[ = Esc
for c in ('abcdefghijklmnopqrstuvwxyz[]'):gmatch('.') do
  for _, mode in ipairs(modes) do vim.api.nvim_set_keymap(mode, '<C-' .. tr[c] .. '>', '<C-' .. c .. '>', {}) end
  if c:match('%a') then vim.keymap.set({ 'n', 'x', 'o' }, '<M-' .. tr[c] .. '>', '<M-' .. c .. '>', { remap = true }) end
end

local group = vim.api.nvim_create_augroup('ru_twins', {})
-- buffer-local mappings come from FileType/LspAttach handlers and plugin windows: twin them after those handlers ran
vim.api.nvim_create_autocmd({ 'BufEnter', 'FileType', 'LspAttach', 'TermOpen' }, { group = group, callback = function(ev)
  vim.schedule(function() if vim.api.nvim_buf_is_valid(ev.buf) then add_twins(ev.buf) end end)
end })
-- global ones once plugins have mapped theirs; right away on Space rr
if vim.v.vim_did_enter == 1 then add_twins() else
  vim.api.nvim_create_autocmd('VimEnter', { group = group, once = true, callback = function() vim.schedule(add_twins) end })
end
EOF
endif
" /Russian layout ---------------------
