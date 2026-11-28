# Vim / Neovim config

## Сочетания клавиш

- Все сочетания — в `mappings.vim`. Исключение: буферные, которые ставятся вместе с настройкой плагина
  (textobjects treesitter в `vimrc.vim`).
- У каждого сочетания — короткое описание на русском (2–5 слов, что делает: «Файлы проекта»). Его показывает
  which-key, когда после префикса (Space, g, z, Ctrl-w…) сделать паузу; без описания там виден сырой rhs.
  - Lua: `vim.keymap.set(mode, lhs, rhs, { desc = 'Описание' })`.
  - Vimscript: сразу после маппинга — `Desc {режимы} {lhs} {описание}` (команда в начале `mappings.vim`).
    Режимы — буквы `n x o i t`; для `map`/`noremap` — `nxo`, для `vmap`/`xnoremap` — `x`. lhs — как в маппинге:
    ```vim
    nnoremap <silent> <Leader>p :call <SID>FzfUp(0, getcwd(), '')<CR>
    Desc n <Leader>p Файлы проекта
    ```
    Буферный маппинг из autocmd — следующей строкой такой же autocmd с `Desc`.
  - Новый префикс на несколько сочетаний (Space g …) — группа в `spec` which-key в начале `mappings.vim`.
    Там же — `desc` для стандартных сочетаний плагинов, которые видны в which-key.
- Русские двойники (Space з для Space p) создаются сами и копируют описание; which-key их скрывает. Не описывать.
- Проверка: `Desc` предупреждает `Desc: no … mapping …`, если такого маппинга в этом режиме нет; после запуска
  nvim `:messages` должен быть пуст.
