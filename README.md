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
