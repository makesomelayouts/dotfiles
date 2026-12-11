# dotfiles

Dotfiles for EndeavourOS & GNOME, managed with GNU stow. There is one branch,
`main`. Snapshots are tags in the `endeavouros-gnome-11.12.2026` format
(day.month.year).

## Contents

- [What's inside](#whats-inside)
- [Installation](#installation)
- [After installation](#after-installation)
  - [Nerd Font](#nerd-font)
  - [SSH key and GitHub](#ssh-key-and-github)
  - [Git identity](#git-identity)
  - [Commit signing](#commit-signing)
  - [Extra packages for aliases](#extra-packages-for-aliases)
- [Update](#update)
- [Revert](#revert)

## What's inside

Everything below is symlinked into `$HOME` by stow. The Neovim config lives in
a separate repository and is pulled in as a git submodule.

| Path | Name |
| --- | --- |
| `.zshrc`, `.p10k.zsh` | zsh with zinit and powerlevel10k |
| `.tmux.conf` | tmux with tpm plugins |
| `.config/fastfetch/config.jsonc` | fastfetch |
| `.config/mpv/mpv.conf` | mpv |
| `.config/nvim` | [nvim](https://github.com/makesomelayouts/nvim), a [LazyVim](https://www.lazyvim.org/) config added as a submodule |
| `gnome/dconf` | GNOME settings |
| `gnome/extensions.txt` | enabled GNOME extensions |
| `packages/core.txt` | packages used by the configs |
| `install.sh` | installer |
| `backup.sh` | backs up configs that stow would replace |

## Installation

Run this on a fresh Arch or EndeavourOS install. The script backs up existing
configs to `~/.dotfiles-backup/`, installs the packages from `packages/core.txt`,
creates the stow symlinks, initialises the nvim submodule, installs tpm and its
plugins, offers to set zsh as the default shell, and optionally loads the GNOME
dconf dumps.

```bash
sudo pacman -S --needed git stow
git clone https://github.com/makesomelayouts/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --gnome
```

Log out and back in after the first run, then install the extensions listed in
`gnome/extensions.txt` with Extension Manager or `gnome-extensions install`.

On a non-Arch distro install the dependencies manually and run
`./install.sh --no-packages`.

## After installation

These things are personal or machine specific, so they are not in the repo.
Do them once after the first install.

### Nerd Font

p10k, tmux, eza, fastfetch and Neovim need a Nerd Font for icons. LazyVim uses
icons everywhere, so without it the editor looks broken. Pick any font from
[nerdfonts.com](https://www.nerdfonts.com), for example:

```bash
sudo pacman -S --needed ttf-jetbrains-mono-nerd
```

I use IntoneMono Nerd Font. After installing, select the font in your terminal
and in GNOME.

### SSH key and GitHub

An SSH key lets you push without typing a password and is used by git and `gh`.
Create a key, add the public part to GitHub, and log in:

```bash
ssh-keygen -t ed25519 -C "you@example.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```

Add the key on GitHub: Settings -> SSH and GPG keys -> New SSH key. Then check
the connection and authenticate `gh`:

```bash
ssh -T git@github.com
gh auth login
```

`github-cli` is already installed from `packages/core.txt`.

### Git identity

Every commit stores an author name and email. Set yours so commits are linked to
your GitHub account. This is not in the repo because it is personal.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

### Commit signing

A signature proves that a commit was made by you, and GitHub shows a Verified
badge next to it. Use either GPG or SSH, not both.

GPG:

```bash
gpg --full-generate-key
gpg --list-secret-keys --keyid-format=long
# take the ID after rsa4096/, for example 1291EFF4C4FD8C6D
git config --global user.signingkey <KEY_ID>
git config --global commit.gpgsign true
gpg --armor --export <KEY_ID>
```

Paste the output of the last command on GitHub: Settings -> SSH and GPG keys ->
New GPG key. If gpg does not ask for the passphrase inside tmux, add this to
`~/.zshrc`:

```bash
export GPG_TTY=$(tty)
```

SSH:

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
```

Add the same key on GitHub as a signing key: Settings -> SSH and GPG keys ->
New SSH key -> Key type: Signing Key.

Check the result:

```bash
git log --show-signature -1
```

### Extra packages for aliases

`.zshrc` has aliases for a few tools that are not in `core.txt`. Install them if
you want those aliases to work:

```bash
sudo pacman -S --needed nodejs npm lazygit elisa qt5ct
yay -S ani-cli unimatrix-git lavat
npm install -g live-server
```

`qt5ct` is needed because `.zshrc` sets `QT_QPA_PLATFORMTHEME=qt5ct`.

The Neovim config also needs `yarn` for markdown preview and `wl-clipboard` on
Wayland. See the [nvim readme](https://github.com/makesomelayouts/nvim) for the
full list.

`.zshrc` also contains absolute paths like `/home/makesomelayouts`, for example
for `herd-lite` and `sourcecraft`. Adjust or remove them for your system.

## Update

Use this after changing something tracked in this repo: `.zshrc`, `.p10k.zsh`,
`.tmux.conf`, fastfetch, mpv, or GNOME settings. `dump-dconf.sh` re-reads the
current GNOME settings and rewrites `gnome/dconf`, and also strips tokens,
passwords and API keys. The commit records the change, and the tag records the
full state so you can return to it on a new machine or after a broken
experiment. Installing apps or editing files outside the repo does not need an
update.

```bash
cd ~/dotfiles
./gnome/dump-dconf.sh
git add -A
git commit -m "feat(gnome): update settings"
git tag -a endeavouros-gnome-DD.MM.YYYY -m "chore(release): endeavouros-gnome-DD.MM.YYYY"
git push origin main --tags
```

## Revert

Use this when a change broke something, an experiment is not worth keeping, or
you need the setup from an older machine. Tags are read-only snapshots: check
out an old tag to inspect the whole setup, or restore a single file without
touching the rest of the repo.

```bash
git switch --detach endeavouros-gnome-11.12.2026
```

Or one file:

```bash
git restore --source=endeavouros-gnome-11.12.2026 -- .zshrc
```
