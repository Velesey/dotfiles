# UnityVimR — скрипты из Unity в VimR

Двойной клик по скрипту или ошибке в консоли Unity открывает файл в VimR, в проекте Space P с тем же именем,
что у папки Unity-проекта. Регистр и `-` `_` пробелы не важны: `Madout_V22` → проект `Madout-V22`.

- Проект открыт в окне VimR → это окно выходит вперёд, файл открывается на нужной строке.
- Проект есть, окна нет → новое окно VimR загружает проект и открывает файл.
- Проекта нет → новое окно VimR: cd в папку Unity-проекта, файл, проект сохраняется под именем папки.
- Assets → Open C# Project (без файла) → то же, только без файла.

## Установка

1. Unity → Settings → External Tools → External Script Editor → Browse… →
   `/Users/Shared/dotfiles/vim/unity-vimr/UnityVimR.app`.
2. External Script Editor Args: `$(ProjectPath) $(Line) $(File)`. Порядок не важен; без `$(ProjectPath)` проект — папка
   с `ProjectSettings` над файлом, но тогда Open C# Project ничего не откроет.
3. Перезапустить окна VimR, открытые до обновления конфига: в них нет функции `ProjectEdit`.

Нужны: `nvim` в `/opt/homebrew/bin`, `vimr` CLI, доступ VimR к Accessibility (переключение окон, как в Space P).

Проект называется не как папка (`Madout-MadEngine` для `Madout-Master-mad-engine`) → Unity заведёт новый.
Чтобы этого не было, переименовать старый: `:ProjectRename Madout-Master-mad-engine`.

Ошибки (нет папки, нет файла, окно VimR не ответило) — в окне-алерте.

Логи в консоли: двойной клик по строке лога не работает, если верхний кадр стека — код самой Unity. Так бывает, когда
логгер проекта помечен `[HideInCallstack]` (MadLogger). Тогда Unity пытается открыть свой `Debug.bindings.h`, которого в
проекте нет, и запускает приложение без файла. Кликать нужно по ссылке `(at Assets/….cs:строка)` в стеке под логом —
на свой код, ниже кадров Unity: `Logger.cs`, `Debug.bindings.cs` (путь `/Users/bokken/…`) — исходники самой Unity, их
на маке нет.

Unity запускает приложение двумя способами: с аргументами из настройки выше (двойной клик по скрипту) или событием
«открыть документ» без аргументов. Тогда приходит только файл, без строки. Что пришло на самом деле — в системном логе:
```sh
/usr/bin/log show --last 10m --style compact --predicate 'process == "UnityVimR" AND eventMessage CONTAINS ": "'
```

Проверить без Unity:
```sh
open -n /Users/Shared/dotfiles/vim/unity-vimr/UnityVimR.app --args ~/Documents/Projects/Madout_V22 10 ~/Documents/Projects/Madout_V22/Assets/Scripts/AGENTS.md
```

## Запуск игры (Space d)

В командах Space d Unity-проектов — `play.sh` («Запустить игру»): Unity с этим проектом открыта → её окно вперёд и
Play (Cmd-P; повторно — Stop). Не открыта → открывается Unity версии из `ProjectSettings/ProjectVersion.txt`, после
загрузки — запустить команду ещё раз. Новому Unity-проекту — Space d → Ctrl-o, взять из другого проекта.

## Файлы

- `UnityVimR.app` — то, что выбирается в Unity; запускает `open.lua` с тем, что прислала Unity
- `UnityVimR.swift` — его исходник; после правки: `swiftc -O -o UnityVimR.app/Contents/MacOS/UnityVimR UnityVimR.swift`
- `open.lua` — поиск проекта и окна, открытие файла (`nvim -l`)
- `play.sh` — запуск игры из Space d
- `../vimr-windows.lua` — проекты Space P и окна VimR, общее с `../chrome-mr/host.lua`
- `ProjectEdit` — в `../mappings.vim`
