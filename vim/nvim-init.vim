" Copy of ~/.config/nvim/init.vim, which lives outside this repo: keep the two in sync.
" Install: cp nvim-init.vim ~/.config/nvim/init.vim. It also needs, from that dir (not in the repo either):
" lua/resharper.lua, colors/resharper-{light,dark}.lua, autoload/airline/themes/{resharper,tokyonight}.vim
" What it does: sources vimrc.vim; airline theme follows the colorscheme; colorscheme resharper-dark, and in VimR
" resharper-light/-dark following macOS appearance (polled every 3 s)

"let g:beatytheme=1
source /Users/Shared/dotfiles/vim/vimrc.vim
" airline theme follows the colorscheme (themes in ~/.config/nvim/autoload/airline/themes); at startup airline isn't loaded yet
function! s:airline_for(cs) abort
  let t = a:cs =~# '^tokyonight' ? 'tokyonight' : a:cs =~# '^resharper-' ? 'resharper' : ''
  if empty(t) | return | endif
  if exists(':AirlineTheme') | exe 'AirlineTheme' t | else | let g:airline_theme = t | endif
endfunction
augroup airline_follows_colorscheme
  autocmd!
  autocmd ColorScheme * call s:airline_for(expand('<amatch>'))
augroup END
" Rider's ReSharper Dark (resharper-light for ReSharper Light), see lua/resharper.lua; desert if vscode.nvim, its base, isn't installed
" In VimR (its nvim runs on the app's runtime) light/dark follows macOS, Auto too: VimR doesn't pass appearance changes
" to nvim, so ask defaults every 3 s (AppleInterfaceStyle exists only while dark, so the exit code says it).
" A scheme picked by hand (not resharper-*) is left alone
function! s:follow_system(job, code, ...) abort
  let cs = a:code == 0 ? 'resharper-dark' : 'resharper-light'
  if get(g:, 'colors_name', '') =~# '^resharper-' && g:colors_name !=# cs | exe 'colorscheme' cs | endif
endfunction
let s:dark = ['defaults', 'read', '-g', 'AppleInterfaceStyle']
let s:vimr = $VIMRUNTIME =~# '/VimR\.app/'
if s:vimr | call system(s:dark) | endif
try | exe 'colorscheme' s:vimr && v:shell_error ? 'resharper-light' : 'resharper-dark' | catch | colorscheme desert | endtry
" once: Space rr sources this file again
if s:vimr && !exists('s:timer')
  let s:timer = timer_start(3000, {-> jobstart(s:dark, {'on_exit': function('s:follow_system')})}, {'repeat': -1})
endif
