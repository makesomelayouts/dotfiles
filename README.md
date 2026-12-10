# dotfiles

Мои личные конфиги для Linux. Репозиторий один, ветка одна — `main`.
Разные дистрибутивы и окружения фиксируются **тегами-снимками**, а не ветками.

## Текущий стек

| Что | Чем |
| --- | --- |
| Дистрибутив | EndeavourOS (Arch-based) |
| DE | GNOME Shell 51 |
| Shell | zsh + zinit + powerlevel10k |
| Терминал | ghostty |
| Редактор | Neovim (LazyVim) |
| Мультиплексор | tmux + tpm |
| Мониторинг | fastfetch, btop, cava |
| Плеер | mpv |

## Структура

```
dotfiles/
├── .zshrc
├── .p10k.zsh
├── .tmux.conf
├── .config/
│   ├── fastfetch/config.jsonc
│   ├── mpv/mpv.conf
│   └── nvim/                 # git submodule
├── gnome/
│   ├── dconf/*.ini           # настройки GNOME
│   ├── dump-dconf.sh         # пересоздать дампы (с фильтром секретов)
│   └── extensions.txt        # список расширений
├── packages/
│   └── core.txt              # минимальный набор пакетов
├── install.sh
├── backup.sh
├── .stow-local-ignore
├── .gitignore
└── LICENSE
```

## Что здесь лежит

| Файл | Описание |
| --- | --- |
| `.zshrc` | zsh: zinit, p10k, алиасы, keybindings. Копия как есть, без правок. |
| `.p10k.zsh` | конфиг powerlevel10k |
| `.tmux.conf` | tmux: prefix `Ctrl+Space`, vim-навигация, tpm-плагины |
| `.config/fastfetch/config.jsonc` | fastfetch, логотип `auto` (лого дистрибутива) |
| `.config/mpv/mpv.conf` | настройки mpv |
| `.config/nvim/` | отдельный репозиторий [makesomelayouts/nvim](https://github.com/makesomelayouts/nvim), подключён как submodule |
| `gnome/dconf/*.ini` | дампы `dconf` для interface, wm, keybindings, mutter, shell, background, media-keys, peripherals |
| `gnome/dump-dconf.sh` | пересоздаёт дампы и вырезает токены/пароли/API-ключи |
| `gnome/extensions.txt` | включённые расширения GNOME (только ID, без бинарников) |
| `packages/core.txt` | пакеты, без которых dotfiles не заведутся |

### Что сознательно не хранится

- Секреты: `.ssh`, `.gnupg`, токены, `.zsh_history`.
- `.gitconfig` — настраивается отдельно на каждой машине.
- Ghostty, btop, cava — конфиги дефолтные/не используются.
- GTK-темы, иконки, шрифты, обои, `monitors.xml`.
- `opencode`, `lazygit`, данные приложений.
- Кэши: `~/.local/share/zinit`, `node_modules` и т.п.

## Установка

Зависимости: `git`, `zsh`, `stow`, `neovim`, `tmux`, `eza`, `bat`, `fzf`,
`fd`, `ripgrep`, `zoxide`, `fastfetch`, `mpv`, `btop`, `cava`.

На Arch-based системах `install.sh` поставит их сам.

```bash
git clone https://github.com/makesomelayouts/dotfiles.git ~/dotfiles
cd ~/dotfiles

./install.sh --dry-run   # посмотреть, что будет сделано
./install.sh             # бэкап + пакеты + stow + submodule + tpm
```

Полезные флаги:

```bash
./install.sh --no-packages   # не трогать pacman
./install.sh --gnome         # дополнительно загрузить dconf-настройки GNOME
./install.sh -y              # без вопросов
```

Скрипт:

1. Бэкапит конфликтующие файлы в `~/.dotfiles-backup/<дата>/`.
2. Инициализирует submodule nvim.
3. Ставит пакеты из `packages/core.txt` (только Arch).
4. Раскладывает симлинки через `stow` в `$HOME`.
5. Ставит tpm и плагины tmux.
6. С `--gnome` применяет `dconf`-дампы.

> Репозиторий может лежать где угодно: `install.sh` сам передаёт `stow`
> правильный `--target "$HOME"`. Не нужно клонировать именно в `~/dotfiles`.

### Вручную, без скрипта

```bash
cd /path/to/dotfiles
stow --target="$HOME" .
```

Откатить симлинки:

```bash
stow --delete --target="$HOME" .
```

### GNOME

Расширения бинарно не хранятся. Список — в `gnome/extensions.txt`.
Установить их можно через Extension Manager или `gnome-extensions install`.
Настройки применяются так:

```bash
./install.sh --gnome
# или точечно:
dconf load /org/gnome/desktop/interface/ < gnome/dconf/desktop__interface.ini
```

Пересоздать дампы после изменения настроек:

```bash
./gnome/dump-dconf.sh
```

Скрипт вырезает ключи, похожие на токены, пароли и API-ключи, чтобы они
не попали в публичный репозиторий. Всё равно проверяй diff перед коммитом.

### tmux

`.tmux.conf` использует [tpm](https://github.com/tmux-plugins/tpm).
`install.sh` клонирует его и ставит плагины. Вручную:

```bash
git clone --depth=1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source ~/.tmux.conf
# затем prefix + I
```

### zinit

`zinit` в репозиторий не входит. `.zshrc` сам скачает его при первом запуске
zsh (нужен интернет один раз).

## Обновление и теги

Ветка одна — `main`. Каждый удачный снимок помечается тегом
`<дистрибутив>-<de/wm>-<дд.мм.гггг>`:

```bash
git add -A
git commit -m "update fastfetch"
git tag -a endeavouros-gnome-11.12.2026 -m "EndeavourOS + GNOME, 11.12.2026"
git push origin main --tags
```

Посмотреть снимки:

```bash
git tag -l --sort=-creatordate
```

Вернуть отдельные файлы из старого снимка:

```bash
git restore --source=endeavouros-gnome-11.12.2026 -- .zshrc .config/fastfetch
```

Или временно переключиться на снимок целиком:

```bash
git switch --detach endeavouros-gnome-11.12.2026
```

## Смена дистрибутива / DE

1. Настроить систему.
2. Обновить файлы в репо (`./backup.sh` не нужен — исходники уже в репо).
3. Проверить `stow --simulate --target="$HOME" .`.
4. Закоммитить и поставить новый тег, например
   `cachyos-hyprland-01.03.2027`.
5. Запушить `git push origin main --tags`.

Старые теги остаются в истории — к ним всегда можно вернуться.

## Заметки

- `.zshrc` содержит личные абсолютные пути (`herd-lite`, `sourcecraft`).
  На машине с другим именем пользователя они просто не сработают.
- `fastfetch` использует `logo.type: auto`, поэтому не зависит от обоев.
- `dconf` может ссылаться на `~/.config/background`, которого нет в репо;
  GNOME просто покажет обои по умолчанию.
- Локальные правки, которые не должны попадать в репо, кладите в
  `~/.zshrc.local` (он в `.gitignore`).

## Лицензия

GPL-3.0. См. [LICENSE](LICENSE).
