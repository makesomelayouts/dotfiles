# dotfiles

Конфиги для EndeavourOS + GNOME. Ветка одна: `main`. Снимки состояния: теги
вида `endeavouros-gnome-11.12.2026`.

## Что внутри

| Путь | Что это |
| --- | --- |
| `.zshrc`, `.p10k.zsh` | zsh + zinit + powerlevel10k |
| `.tmux.conf` | tmux + tpm-плагины |
| `.config/fastfetch/config.jsonc` | fastfetch |
| `.config/mpv/mpv.conf` | mpv |
| `.config/nvim` | [nvim](https://github.com/makesomelayouts/nvim), подключён сабмодулем |
| `gnome/dconf` | настройки GNOME |
| `gnome/extensions.txt` | список расширений GNOME |
| `packages/core.txt` | пакеты |
| `install.sh` | установка |
| `backup.sh` | бэкап старых конфигов |

## Установка

Arch / EndeavourOS. Скопировать целиком:

```bash
sudo pacman -S --needed git stow
git clone https://github.com/makesomelayouts/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --gnome
chsh -s /usr/bin/zsh
```

`install.sh` сделает бэкап в `~/.dotfiles-backup/`, поставит пакеты, разложит
симлинки, подтянет nvim, поставит tpm и применит настройки GNOME. После этого
перезайти в систему и доставить расширения из `gnome/extensions.txt`.

Если не Arch: поставить зависимости руками и запустить `./install.sh --no-packages`.

## Что доставить самому

Эти вещи личные или зависят от железа, поэтому в репозитории их нет.

### Nerd Font

Без Nerd Font иконки в p10k, tmux, eza и fastfetch будут квадратами.
Подойдёт любой, например:

```bash
sudo pacman -S --needed ttf-jetbrains-mono-nerd
```

У автора стоит IntoneMono Nerd Font. После установки выбрать шрифт в терминале
и в GNOME.

### SSH-ключ и GitHub

```bash
ssh-keygen -t ed25519 -C "you@example.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```

Публичный ключ добавить на GitHub: Settings -> SSH and GPG keys -> New SSH key.
Проверить подключение и войти в `gh`:

```bash
ssh -T git@github.com
gh auth login
```

`github-cli` уже ставится из `packages/core.txt`.

### git identity

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

### Подпись коммитов

Любой из двух вариантов. В обоих случаях на GitHub появляется бейдж Verified.
Выбирать один, не оба.

GPG:

```bash
gpg --full-generate-key
gpg --list-secret-keys --keyid-format=long
# взять ID после rsa4096/, например 1291EFF4C4FD8C6D
git config --global user.signingkey <KEY_ID>
git config --global commit.gpgsign true
gpg --armor --export <KEY_ID>
```

Вывод последней команды вставить на GitHub: Settings -> SSH and GPG keys ->
New GPG key. Если gpg не спрашивает пароль в tmux, добавить в `~/.zshrc`:

```bash
export GPG_TTY=$(tty)
```

SSH:

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
```

Тот же ключ добавить на GitHub как Signing Key: Settings -> SSH and GPG keys ->
New SSH key, Key type: Signing Key.

Проверка:

```bash
git log --show-signature -1
```

### Пакеты под алиасы

В `.zshrc` есть алиасы на утилиты, которых нет в `core.txt`:

```bash
sudo pacman -S --needed nodejs npm lazygit elisa qt5ct
yay -S ani-cli unimatrix-git lavat
npm install -g live-server
```

`qt5ct` нужен, потому что `.zshrc` выставляет `QT_QPA_PLATFORMTHEME=qt5ct`.

В `.zshrc` также есть абсолютные пути `/home/makesomelayouts`, например
`herd-lite` и `sourcecraft`. Под свою систему их надо поправить или удалить.

## Обновить

```bash
cd ~/dotfiles
./gnome/dump-dconf.sh
git add -A
git commit -m "..."
git tag -a endeavouros-gnome-ДД.ММ.ГГГГ -m "..."
git push origin main --tags
```

## Откатить

```bash
git switch --detach endeavouros-gnome-11.12.2026
```

Или один файл:

```bash
git restore --source=endeavouros-gnome-11.12.2026 -- .zshrc
```
