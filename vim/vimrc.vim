if exists('g:configpath') == 0
    let g:configpath = '~/dotfiles/vim/'
endif
 
exec 'source' g:configpath . '/set.vim'

set number   
":setlocal spell spelllang=ru_yo,en_us
syntax on 

let g:airline#extensions#tabline#enabled = 1
" open project (startify session) on the right of the top tabline; airline doesn't escape %, so %{} re-evaluates on every redraw
function! ProjectLabel(none) abort
  return filereadable(v:this_session) ? fnamemodify(resolve(v:this_session), ':t') : a:none
endfunction
" git branch next to it: of the current buffer's repo (a :Terminal's is where it started, mappings.vim), short hash when
" detached; fugitive caches HEAD by mtime. Then ↑ commits to push, ↓ to pull (to the upstream as of the last fetch)
function! BranchLabel() abort
  if !exists('*FugitiveHead') | return '' | endif
  let dir = FugitiveGitDir()
  " buffers fugitive finds no repo for (diffview://, files outside any repo): the cwd's
  if empty(dir) | let dir = FugitiveExtractGitDir(getcwd()) | endif
  let b = fugitive#Head(7, dir)
  return empty(b) ? '' : ' ⎇ ' . b . (has('nvim') ? s:AheadBehind(dir) : '')
endfunction
" the tabline asks on every redraw: git counts in the background, at most every 5 s per repo, the last count meanwhile
let s:ahead_behind = {}
function! s:AheadBehind(dir) abort
  let c = get(s:ahead_behind, a:dir, {'text': '', 'time': 0, 'job': 0})
  let s:ahead_behind[a:dir] = c
  if c.job <= 0 && localtime() - c.time >= 5
    let c.time = localtime()
    let c.job = jobstart(['git', '--git-dir', a:dir, 'rev-list', '--left-right', '--count', 'HEAD...@{upstream}'],
          \ {'stdout_buffered': v:true, 'on_stdout': {_, out -> extend(c, {'out': out})}, 'on_exit': {_, code -> s:AheadBehindDone(c, code)}})
  endif
  return c.text
endfunction
" no upstream, detached HEAD: git fails, nothing shown
function! s:AheadBehindDone(c, code) abort
  let a:c.job = 0
  let n = a:code ? [] : split(get(get(a:c, 'out', []), 0, ''))
  let [ahead, behind] = len(n) == 2 ? map(n, 'str2nr(v:val)') : [0, 0]
  let text = (ahead ? ' ↑' . ahead : '') . (behind ? ' ↓' . behind : '')
  if text !=# a:c.text | let a:c.text = text | redrawtabline | endif
endfunction
augroup ahead_behind
  autocmd!
  " :Git commit / pull / push: count again at once
  autocmd User FugitiveChanged call map(s:ahead_behind, 'extend(v:val, {"time": 0})') | redrawtabline
augroup END
" %@ProjectPick@...%X: clicking the name opens the project picker, like Space P (mappings.vim)
" the buffers label is the one on the right; with several tabs airline also puts the tabs label on the left
" the branch sits outside the name's block, in the bar's own colors (airline_tab's background is the fill's, so no
" branch leaves no trace); no %{%%}: airline evals %{} itself to measure the tabline and can't parse that
let g:airline#extensions#tabline#buffers_label = '%@ProjectPick@%{ProjectLabel("buffers")} %#airline_tab#%{BranchLabel()}%X'
let g:airline#extensions#tabline#tabs_label = '%@ProjectPick@%{ProjectLabel("tabs")}%X'
" VimR shows this tabline only with its own tab bar off (Preferences, uses-custom-tab = 0)
" VimR window title: open project — file; %( %) drops the dash when no project is open
let &titlestring = '%(%{ProjectLabel("")} — %)%t'
" VimR retitles the window with the bare file name on every buffer switch, and nvim resends only a changed title,
" so once VimR is done blank the title and set it back; g:gui_vimr appears after this file, so it is checked at run time
" shortcut: a fixed 100ms, raise it if the bare file name sometimes sticks after switching buffers
augroup vimr_title
  autocmd!
  autocmd VimEnter,BufEnter * call timer_start(100, {-> get(g:, 'gui_vimr') ? execute('set notitle | redraw | set title') : 0})
augroup END

set showcmd


call plug#begin('~/.vim/plugged')

"file explorers
Plug 'scrooloose/nerdtree', { 'on':  ['NERDTreeToggle', 'NERDTreeFind'] }
Plug 'vifm/vifm.vim', { 'on':  ['Vifm'] }

"theme
Plug 'tomasiser/vim-code-dark'
Plug 'morhetz/gruvbox'
Plug 'rakr/vim-one'
Plug 'NLKNguyen/papercolor-theme'
" nvim only (Lua); has an airline theme in ~/.config/nvim (copy of init.vim: nvim-init.vim)
Plug 'folke/tokyonight.nvim'
" base of colorscheme resharper-light / resharper-dark (~/.config/nvim/lua/resharper.lua): Rider's ReSharper schemes
Plug 'Mofiqul/vscode.nvim'

"surround 
Plug 'tpope/vim-surround'
"Plug 'jiangmiao/auto-pairs'
" gc comments: built in (below plug#end)

"git
Plug 'tpope/vim-fugitive'
Plug 'airblade/vim-gitgutter'
" maintained diffview fork recommended by gitlab.nvim (renames detected like GitLab)
Plug 'dlyongemallo/diffview-plus.nvim'
"gitlab MR review, needs Go to build its server on first use
Plug 'MunifTanjim/nui.nvim'
Plug 'harrisoncramer/gitlab.nvim'
" VS Code-like cmdline popup at the top (setup in the lua block below); nvim-notify is its notification view, needs nui.nvim above
Plug 'rcarriga/nvim-notify'
Plug 'folke/noice.nvim'
" parsers noice highlights the cmdline with: :TSInstall regex bash (needs brew install tree-sitter-cli)
Plug 'nvim-treesitter/nvim-treesitter', { 'branch': 'main', 'do': ':TSUpdate' }
" treesitter for C#, TS, Rust (setup in the lua block below); their parsers: :TSInstall c_sharp typescript tsx rust
" sticky header with the current function/class while scrolling, like VS Code's Sticky Scroll
Plug 'nvim-treesitter/nvim-treesitter-context'
" af/if function, aC/iC class, aa/ia argument, ]f/[f next/previous function
Plug 'nvim-treesitter/nvim-treesitter-textobjects', { 'branch': 'main' }
" file icons for diffview and gitlab.nvim, need a Nerd Font (MesloLGS NF in VimR and Terminal)
Plug 'nvim-tree/nvim-web-devicons'

"search
"Plug 'kien/ctrlp.vim'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

"moving 
Plug 'bkad/camelcasemotion'
Plug 'matze/vim-move'
Plug 'easymotion/vim-easymotion'

"syntax: json, log, Dockerfile, liquid, markdown... (polyglot has them all, so no separate plugins for them)
Plug 'sheerun/vim-polyglot'
"Plug 'vim-syntastic/syntastic'

"C#
Plug 'seblyng/roslyn.nvim'

" Claude Code IDE integration: claude sees the selection/open file, its edits come as diffs (setup in the lua block below)
Plug 'coder/claudecode.nvim'

" pause after a prefix (Space, g, z, Ctrl-w...): popup with the keys that can follow and their descriptions (mappings.vim)
Plug 'folke/which-key.nvim'

"Airline
Plug 'vim-airline/vim-airline' "lean & mean status/tabline for vim that's light as air

"marks
Plug 'kshenoy/vim-signature'

Plug 'tpope/vim-repeat'

"cursors
Plug 'terryma/vim-multiple-cursors'

"Tabular
Plug 'godlygeek/tabular'

"Markdown
Plug 'dhruvasagar/vim-table-mode'

" Recover
Plug 'chrisbra/Recover.vim'

" Russian
Plug 'Velesey/vim-plugin-ruscmd'
if has('win32')
    Plug 'lyokha/vim-xkbswitch'
endif

"paste: yank history, nvim only (Lua; setup and keys in mappings.vim)
Plug 'gbprod/yanky.nvim'

"code objects
Plug 'vim-scripts/argtextobj.vim'

Plug 'mhinz/vim-startify'
" projects = startify sessions; no g:startify_session_persistence: mappings.vim asks before saving on exit / switch
" NERDTree windows don't restore, so close it before saving; with 'equalalways' that close would even out
" every window and the session would save those sizes instead of yours.
" Space d's runs (mappings.vim) too: 'sessionoptions' has terminal (for :Terminal), so a load would run them again
function! s:SessionCloseTree() abort
  let ea = &equalalways
  set noequalalways
  silent! NERDTreeClose
  for w in getwininfo()
    if !empty(getbufvar(w.bufnr, 'project_cmd')) | silent! call win_execute(w.winid, 'close') | endif
  endfor
  let sizes = winrestcmd()
  " switching 'equalalways' back on evens the windows out too: put the sizes back
  let &equalalways = ea
  execute sizes
endfunction
let g:startify_session_before_save = ['call ' . expand('<SID>') . 'SessionCloseTree()']

call plug#end()

" built in instead of vim-commentary: gc comments (Neovim has it, Vim in its comment package); instead of
" vim-highlightedyank: a yank flashes, in Neovim by yanky.nvim (mappings.vim), in Vim by its hlyank package
if !has('nvim')
  silent! packadd! comment
  silent! packadd! hlyank
  let g:hlyank_duration = 1000
endif

if has('nvim')
    " noinsert: first item is pre-selected (not typed in), so Enter accepts it without Ctrl-n
    set completeopt=menuone,noinsert,popup
    " LSP loading (lsp_loading below) in airline's lsp_progress part, which section c already has but leaves empty in nvim
    call airline#parts#define_function('lsp_progress', 'v:lua.lsp_loading')
lua << EOF
-- roslyn.nvim only calls vim.lsp.enable() from setup()
pcall(function() require('roslyn').setup() end)
-- claudecode.nvim: only its server, which the claude CLI connects to; :Claude runs claude in tmux itself and hands it
-- the port (mappings.vim). log_level warn: info would notify "started on port" on every start
-- connection_timeout 30 s: Space a s opens a claude and queues the file until it connects, a cold start can pass 10 s
pcall(function() require('claudecode').setup({ terminal = { provider = 'none' }, log_level = 'warn', connection_timeout = 30000 }) end)
-- command_palette: ':' and its completion menu float at the top center, like VS Code
-- lsp.progress off: a server here sends $/progress without a token and noice's handler crashes on it (progress.lua:20)
pcall(function() require('noice').setup({ presets = { command_palette = true }, lsp = { progress = { enabled = false } } }) end)
-- treesitter for C#, TS, Rust: highlight, folds, textobjects. Files over 1 MB stay on polyglot's regex syntax: parsing them lags
local function ts_big(buf) return vim.fn.getfsize(vim.api.nvim_buf_get_name(buf)) > 1024 * 1024 end
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('ts_langs', {}),
  pattern = { 'cs', 'typescript', 'typescriptreact', 'rust' },
  callback = function(ev)
    if ts_big(ev.buf) or not pcall(vim.treesitter.start, ev.buf) then return end
    -- folds by code structure (zc/zo/za); foldlevel 99 opens files unfolded
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo[0][0].foldlevel = 99
    local function sel(lhs, capture, desc)
      vim.keymap.set({ 'x', 'o' }, lhs, function() require('nvim-treesitter-textobjects.select').select_textobject(capture, 'textobjects') end, { buffer = ev.buf, desc = desc })
    end
    sel('af', '@function.outer', 'Функция целиком'); sel('if', '@function.inner', 'Тело функции')
    sel('aC', '@class.outer', 'Класс целиком'); sel('iC', '@class.inner', 'Тело класса') -- ac/ic are gitgutter's hunk objects
    -- over argtextobj's here: it doesn't see generics or nested calls
    sel('aa', '@parameter.outer', 'Аргумент с запятой'); sel('ia', '@parameter.inner', 'Аргумент')
    local move = function(fn) return function() require('nvim-treesitter-textobjects.move')[fn]('@function.outer', 'textobjects') end end
    vim.keymap.set({ 'n', 'x', 'o' }, ']f', move('goto_next_start'), { buffer = ev.buf, desc = 'Следующая функция' })
    vim.keymap.set({ 'n', 'x', 'o' }, '[f', move('goto_previous_start'), { buffer = ev.buf, desc = 'Предыдущая функция' })
  end,
})
-- lookahead: daf before a function jumps forward to it, like targets.vim
pcall(function() require('nvim-treesitter-textobjects').setup({ select = { lookahead = true } }) end)
-- max_lines 5 like VS Code's Sticky Scroll
pcall(function() require('treesitter-context').setup({ max_lines = 5, on_attach = function(buf) return not ts_big(buf) end }) end)
-- vim.ui.select (Space m menu, code actions, Roslyn .sln) as an fzf quick pick: the default inputlist under noice
-- doesn't echo the typed number and needs Enter. shortcut: Esc never calls on_choice(nil), fine for these callers, add it if a plugin waits on cancel
vim.ui.select = function(items, opts, on_choice)
  opts = opts or {}
  local fmt = opts.format_item or tostring
  local lines = {}
  for i, item in ipairs(items) do lines[i] = i .. ': ' .. fmt(item) end
  vim.fn['fzf#run'](vim.fn['fzf#wrap']({
    source = lines,
    options = { '--prompt', (opts.prompt or 'Select'):gsub(':?%s*$', '') .. '> ', '--delimiter', ': ', '--with-nth', '2..' },
    sink = function(line)
      local i = tonumber(line:match('^(%d+):'))
      on_choice(items[i], i)
    end,
  }))
end
-- native LSP (nvim 0.11+), no lspconfig; servers: npm i -g typescript (7+ has built-in LSP); rustup component add rust-analyzer
-- zsh never adds ~/.cargo/bin to PATH, and GUI nvim (VimR) skips .zshrc where nvm (tsc, node) lives
local function path_add(dir) if vim.fn.isdirectory(dir) == 1 then vim.env.PATH = dir .. ':' .. vim.env.PATH end end
if vim.fn.executable('tsc') == 0 then
  local tsc = vim.fn.glob('~/.nvm/versions/node/*/bin/tsc', false, true)
  if #tsc > 0 then path_add(vim.fn.fnamemodify(tsc[#tsc], ':h')) end
end
if vim.fn.executable('rust-analyzer') == 0 then path_add(vim.fn.expand('~/.cargo/bin')) end
vim.lsp.config('tsgo', {
  cmd = { 'tsc', '--lsp', '--stdio' },
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
})
vim.lsp.config('rust_analyzer', {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  -- Cargo.lock first so workspace members share one server instead of one per crate
  root_dir = function(buf, on_dir) on_dir(vim.fs.root(buf, 'Cargo.lock') or vim.fs.root(buf, { 'Cargo.toml', '.git' })) end,
})
-- Copilot ghost text (nvim 0.12 inline completion, Tab accepts: mappings.vim); server from mason or
-- npm i -g @github/copilot-language-server, logged in by any Copilot client (shared ~/.config/github-copilot)
if vim.fn.executable('copilot-language-server') == 0 then path_add(vim.fn.stdpath('data') .. '/mason/bin') end
vim.lsp.config('copilot', {
  cmd = { 'copilot-language-server', '--stdio' },
  root_markers = { '.git' },
  init_options = { editorInfo = { name = 'Neovim', version = tostring(vim.version()) },
                   editorPluginInfo = { name = 'Neovim', version = tostring(vim.version()) } },
})
vim.lsp.enable({ 'tsgo', 'rust_analyzer', 'copilot' })
vim.lsp.inline_completion.enable()
-- built-in LSP autocomplete (pops up after '.', '(' etc.)
vim.api.nvim_create_autocmd('LspAttach', { group = vim.api.nvim_create_augroup('lsp_completion', {}), callback = function(ev)
  local c = vim.lsp.get_client_by_id(ev.data.client_id)
  if not (c and c.server_capabilities.completionProvider) then return end
  vim.lsp.completion.enable(true, c.id, ev.buf, { autotrigger = true })
  -- servers (Roslyn) ignore letters as trigger characters, so request it ourselves while typing a word
  vim.api.nvim_create_autocmd('InsertCharPre', {
    buffer = ev.buf,
    group = vim.api.nvim_create_augroup('lsp_autocomplete_' .. ev.buf, {}),
    callback = function()
      if vim.v.char:match('[%a_]') and vim.fn.pumvisible() == 0 then vim.schedule(vim.lsp.completion.get) end
    end,
  })
end })
-- LSP loading in the statusline: $/progress tasks (indexing…) and Roslyn's solution load until it reports
-- projectInitializationComplete. Own table: vim.lsp.status() pops the progress ring, so it empties after one redraw
local lsp_tasks, roslyn_ready = {}, {}
local lsp_status = vim.api.nvim_create_augroup('lsp_status', {})
local function redraw() vim.cmd('redrawstatus!') end
vim.api.nvim_create_autocmd('LspProgress', { group = lsp_status, callback = function(ev)
  local p = ev.data.params
  -- some server sends $/progress without a token (see noice above)
  if type(p.value) ~= 'table' or p.token == nil then return end
  local tasks = lsp_tasks[ev.data.client_id] or {}
  lsp_tasks[ev.data.client_id] = tasks
  tasks[p.token] = p.value.kind ~= 'end' and p.value or nil
  redraw()
end })
vim.api.nvim_create_autocmd('User', { group = lsp_status, pattern = 'RoslynInitialized', callback = function(ev)
  roslyn_ready[ev.data.client_id] = true
  redraw()
end })
function _G.lsp_loading()
  local out = {}
  for _, c in ipairs(vim.lsp.get_clients()) do  -- live clients only, so a stopped server's tasks vanish
    local parts = {}
    for _, v in pairs(lsp_tasks[c.id] or {}) do
      parts[#parts + 1] = (v.title or '') .. (v.message and ' ' .. v.message or '') .. (v.percentage and ' ' .. v.percentage .. '%' or '')
    end
    if #parts == 0 and c.name == 'roslyn' and not roslyn_ready[c.id] then parts[1] = 'загрузка решения' end
    if #parts > 0 then out[#out + 1] = c.name .. ': ' .. table.concat(parts, ', ') end
  end
  return table.concat(out, ' | ')
end
-- git blame of the cursor line at its end, like GitLens: author, date, commit summary; 300 ms after the cursor stops
-- (own timer, not CursorHold: that waits 'updatetime', 4 s). --contents blames the buffer as edited, so line numbers
-- match unsaved edits and new lines read as uncommitted; files outside git or untracked show nothing (blame fails)
local blame_ns, blame_timer = vim.api.nvim_create_namespace('line_blame'), vim.uv.new_timer()
local function blame_line()
  local buf, file, lnum = vim.api.nvim_get_current_buf(), vim.api.nvim_buf_get_name(0), vim.fn.line('.')
  if vim.bo[buf].buftype ~= '' or vim.fn.filereadable(file) == 0 then return end
  local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), '\n') .. '\n'
  vim.system({ 'git', 'blame', '--porcelain', '-L', lnum .. ',' .. lnum, '--contents', '-', '--', file },
    { cwd = vim.fs.dirname(file), stdin = text, text = true }, vim.schedule_wrap(function(r)
      -- the cursor may have moved on while git ran
      if r.code ~= 0 or vim.api.nvim_get_current_buf() ~= buf or vim.fn.line('.') ~= lnum then return end
      local msg = 'Не закоммичено'
      if not r.stdout:match('^0+ ') then
        msg = r.stdout:match('\nauthor (.-)\n') .. ', ' .. os.date('%d.%m.%Y', tonumber(r.stdout:match('\nauthor%-time (%d+)')))
          .. ' • ' .. r.stdout:match('\nsummary (.-)\n')
      end
      vim.api.nvim_buf_clear_namespace(buf, blame_ns, 0, -1)
      vim.api.nvim_buf_set_extmark(buf, blame_ns, lnum - 1, 0, { virt_text = { { '    ' .. msg, 'Comment' } }, hl_mode = 'combine' })
    end))
end
vim.api.nvim_create_autocmd({ 'CursorMoved', 'BufEnter', 'BufLeave', 'InsertEnter', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('line_blame', {}),
  callback = function(ev)
    vim.api.nvim_buf_clear_namespace(ev.buf, blame_ns, 0, -1)
    blame_timer:stop()
    if ev.event ~= 'InsertEnter' then blame_timer:start(300, 0, vim.schedule_wrap(blame_line)) end
  end,
})
EOF
endif


"themes
if  exists('g:beautytheme') || exists('g:GuiLoaded') || has("gui_running") || has ("gui")
   "colorscheme codedark
    colorscheme gruvbox
else
    set background=dark
endif
"let g:airline_theme = 'codedark'
let g:airline_theme = 'gruvbox'

"mappings
exec 'source' g:configpath . '/mappings.vim'
