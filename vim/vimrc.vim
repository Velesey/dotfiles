if exists('g:configpath') == 0
    let g:configpath = '~/dotfiles/vim/'
endif
 
exec 'source' g:configpath . '/set.vim'

set number   
":setlocal spell spelllang=ru_yo,en_us
syntax on 

let g:airline#extensions#tabline#enabled = 1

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
" nvim only (Lua); colorscheme tokyonight-moon is set in ~/.config/nvim/init.vim
Plug 'folke/tokyonight.nvim'
" base of colorscheme resharper-light / resharper-dark (~/.config/nvim/lua/resharper.lua): Rider's ReSharper schemes
Plug 'Mofiqul/vscode.nvim'

"surround 
Plug 'tpope/vim-surround'
"Plug 'jiangmiao/auto-pairs'
Plug 'tpope/vim-commentary'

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

"json
Plug 'elzr/vim-json'

"log
Plug 'mtdl9/vim-log-highlighting'

"search
Plug 'majutsushi/tagbar'
"Plug 'kien/ctrlp.vim'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

"moving 
Plug 'bkad/camelcasemotion'
Plug 'matze/vim-move'
Plug 'easymotion/vim-easymotion'

"syntax
Plug 'sheerun/vim-polyglot'
"Plug 'vim-syntastic/syntastic'
Plug 'ekalinin/Dockerfile.vim'

"C#
Plug 'seblyng/roslyn.nvim'

"Airline
Plug 'vim-airline/vim-airline' "lean & mean status/tabline for vim that's light as air

"marks
Plug 'kshenoy/vim-signature'

Plug 'tpope/vim-repeat'

"cursors
" if exists('g:vscode')
    " Plug 'vscode-neovim/vscode-multi-cursor.nvim'
" else
    Plug 'terryma/vim-multiple-cursors'
" endif

"Tabular
Plug 'godlygeek/tabular'

"Markdown
Plug 'tpope/vim-markdown'
Plug 'iamcco/markdown-preview.nvim', { 'do': { -> mkdp#util#install() } }
Plug 'dhruvasagar/vim-table-mode'
Plug 'tpope/vim-liquid'

" Recover
Plug 'chrisbra/Recover.vim'

" Russian
Plug 'Velesey/vim-plugin-ruscmd'
if has('win32')
    Plug 'lyokha/vim-xkbswitch'
endif

"paste
Plug 'vim-scripts/ReplaceWithRegister'

"code objects
Plug 'vim-scripts/argtextobj.vim'

Plug 'mhinz/vim-startify'
" projects = startify sessions; no g:startify_session_persistence: mappings.vim asks before saving on exit / switch
" NERDTree windows don't restore
let g:startify_session_before_save = ['silent! NERDTreeClose']

" selection
Plug 'machakann/vim-highlightedyank'

call plug#end()

if has('nvim')
    set completeopt=menuone,noselect,popup
lua << EOF
-- roslyn.nvim only calls vim.lsp.enable() from setup()
pcall(function() require('roslyn').setup() end)
-- command_palette: ':' and its completion menu float at the top center, like VS Code
-- lsp.progress off: a server here sends $/progress without a token and noice's handler crashes on it (progress.lua:20)
pcall(function() require('noice').setup({ presets = { command_palette = true }, lsp = { progress = { enabled = false } } }) end)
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
vim.lsp.enable({ 'tsgo', 'rust_analyzer' })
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
