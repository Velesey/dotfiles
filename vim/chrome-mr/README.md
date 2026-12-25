# VimR MR — расширение Chrome

Кнопка на странице MR в GitLab (ezhee.net): открывает проект в VimR (как Space P) и делает то же, что `:MR` —
спрашивает Stash/Reset при локальных изменениях, переключает на ветку MR, закрывает всё, что было открыто, и открывает ревью.

## Установка

1. Chrome → `chrome://extensions` → включить «Режим разработчика» → «Загрузить распакованное» →
   папка `/Users/Shared/dotfiles/vim/chrome-mr`. ID расширения всегда `imnjibndpokpaemcobpahhnmceobekai`
   (задан ключом в `manifest.json`).
2. Зарегистрировать хост (на этом маке уже сделано):
   ```sh
   ln -sf /Users/Shared/dotfiles/vim/chrome-mr/vimr.mr.json ~/Library/Application\ Support/Google/Chrome/NativeMessagingHosts/
   ```
3. Перезапустить окна VimR, открытые до обновления конфига: в них нет функции `ProjectMR`.

Нужны: `nvim` в `/opt/homebrew/bin`, `vimr` CLI, `glab` с логином в ezhee.net, доступ VimR к Accessibility
(System Settings → Privacy & Security; для переключения окон, как в Space P).

## Как пользоваться

На странице MR справа внизу — список проектов и кнопка «Открыть в VimR». В списке только проекты Space P
с `Review` в имени (Madout-Code-Review).

- Проект открыт в окне VimR → это окно выходит вперёд, в нём `:MR <ссылка>`.
- Не открыт → новое окно VimR, загружается проект, затем `:MR`.
- Выбранный проект запоминается для каждого проекта GitLab (madout-devs/madout2 → Madout-Master).
- MR не из репозитория выбранного проекта → ошибка в VimR, ничего не стэшится и не переключается.

Без браузера: `:MR https://ezhee.net/<группа>/<проект>/-/merge_requests/<номер>`.

## Если не работает

| Что видно | Причина |
|---|---|
| `VimR MR: Specified native messaging host not found.` | нет ссылки из шага 2 |
| `VimR MR: Access to the specified native messaging host is forbidden.` | ID расширения не совпал с `vimr.mr.json` |
| `… is not an MR of …` в VimR | выбран не тот проект |
| VimR вышел вперёд, но MR не открылся | окно не перезапущено (шаг 3) |
| Окно не переключилось | нет доступа к Accessibility у VimR |

Проверить хост из терминала (должен ответить списком проектов):
```sh
printf '\016\000\000\000{"cmd":"list"}' | /Users/Shared/dotfiles/vim/chrome-mr/host.lua | tail -c +5
```

## Файлы

- `content.js` — список и кнопка на странице MR
- `background.js` — передаёт запросы хосту (страница сама не может)
- `host.lua` — хост native messaging (`nvim -l`): список проектов, поиск окна VimR, запуск `:MR`
- `../vimr-windows.lua` — проекты Space P и окна VimR, общее с `../unity-vimr/open.lua`
- `vimr.mr.json` — регистрация хоста в Chrome
- `ProjectMR` и `:MR <url>` — в `../mappings.vim`
