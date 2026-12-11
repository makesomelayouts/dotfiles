#!/usr/bin/env bash
#
# Install these dotfiles with GNU stow.
#
# Usage:
#   ./install.sh                # backup, install packages, stow
#   ./install.sh --dry-run      # show what would happen
#   ./install.sh --no-packages  # skip pacman
#   ./install.sh --gnome        # also load GNOME dconf settings
#   ./install.sh -y             # don't ask questions
#
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${HOME}"
BACKUP_ROOT="${HOME}/.dotfiles-backup"

DRY_RUN=false
INSTALL_PACKAGES=true
APPLY_GNOME=false
ASSUME_YES=false

# Paths (relative to $HOME) that this repository stows.
TARGETS=(
  ".zshrc"
  ".p10k.zsh"
  ".tmux.conf"
  ".config/fastfetch"
  ".config/mpv"
  ".config/nvim"
)

usage() {
  sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --dry-run)     DRY_RUN=true ;;
    --no-packages) INSTALL_PACKAGES=false ;;
    --gnome)       APPLY_GNOME=true ;;
    -y|--yes)      ASSUME_YES=true ;;
    -h|--help)     usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

run() {
  if $DRY_RUN; then
    printf '[dry-run] '
    printf '%q ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

backup_targets() {
  local timestamp backup_dir backed_up=false rel abs link_target
  timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
  backup_dir="${BACKUP_ROOT}/${timestamp}"

  for rel in "${TARGETS[@]}"; do
    abs="${TARGET}/${rel}"
    [[ -e "$abs" || -L "$abs" ]] || continue

    if [[ -L "$abs" ]]; then
      link_target="$(readlink -f "$abs" 2>/dev/null || true)"
      case "$link_target" in
        "${REPO_DIR}"/*)
          echo "Already stowed: ~/${rel}"
          continue
          ;;
      esac
    fi

    if ! $backed_up; then
      echo "Backing up existing files to ${backup_dir}"
      run mkdir -p "$backup_dir"
      backed_up=true
    fi

    run mkdir -p "${backup_dir}/$(dirname "$rel")"
    run mv "$abs" "${backup_dir}/${rel}"
  done
}

install_packages() {
  local pkg_file="${REPO_DIR}/packages/core.txt"
  [[ -f "$pkg_file" ]] || return 0

  local -a pkgs=()
  mapfile -t pkgs < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$pkg_file")

  ((${#pkgs[@]})) || return 0

  if ! command -v pacman >/dev/null 2>&1; then
    echo "Not an Arch-based system. Install these packages manually:"
    printf '  %s\n' "${pkgs[@]}"
    return 0
  fi

  echo "Core packages: ${pkgs[*]}"
  if $DRY_RUN; then
    run sudo pacman -S --needed --noconfirm "${pkgs[@]}"
    return 0
  fi

  if $ASSUME_YES; then
    sudo pacman -S --needed --noconfirm "${pkgs[@]}"
    return 0
  fi

  local answer
  read -r -p "Install these with pacman? [Y/n] " answer
  case "${answer:-Y}" in
    [Nn]*) echo "Skipping packages." ;;
    *)     sudo pacman -S --needed "${pkgs[@]}" ;;
  esac
}

stow_dotfiles() {
  echo "Stowing into ${TARGET} ..."
  local -a args=(--verbose --target="$TARGET" .)
  if $DRY_RUN; then
    args=(--simulate "${args[@]}")
  fi
  ( cd "$REPO_DIR" && stow "${args[@]}" )
}

install_tpm() {
  local tpm_dir="${HOME}/.tmux/plugins/tpm"
  if [[ ! -d "$tpm_dir" ]]; then
    echo "Installing tmux plugin manager (tpm) ..."
    run git clone --depth=1 https://github.com/tmux-plugins/tpm "$tpm_dir"
  fi

  if $DRY_RUN; then
    return 0
  fi

  if command -v tmux >/dev/null 2>&1 && [[ -x "${tpm_dir}/bin/install_plugins" ]]; then
    echo "Installing tmux plugins ..."
    local had_server=false
    if tmux list-sessions >/dev/null 2>&1; then
      had_server=true
    else
      tmux new-session -d -s dotfiles-tpm
    fi
    # tpm needs a running server to read @plugin options.
    "${tpm_dir}/tpm" >/dev/null 2>&1 || true
    "${tpm_dir}/bin/install_plugins" || true
    if ! $had_server; then
      tmux kill-session -t dotfiles-tpm >/dev/null 2>&1 || true
      tmux kill-server >/dev/null 2>&1 || true
    fi
  fi
}

set_default_shell() {
  local user zsh_bin current answer
  user="$(id -un)"
  current="$(getent passwd "$user" | cut -d: -f7)"

  if [[ "$current" == */zsh ]]; then
    echo "Default shell is already zsh."
    return 0
  fi

  zsh_bin="$(command -v zsh || true)"
  if [[ -z "$zsh_bin" ]]; then
    echo "zsh not found; skipping the default shell change."
    return 0
  fi

  if $DRY_RUN; then
    echo "[dry-run] chsh -s ${zsh_bin} ${user}"
    return 0
  fi

  if ! $ASSUME_YES; then
    read -r -p "Set zsh as the default shell? [Y/n] " answer
    case "${answer:-Y}" in
      [Nn]*) echo "Keeping ${current}."; return 0 ;;
    esac
  fi

  if ! grep -qx "$zsh_bin" /etc/shells 2>/dev/null; then
    echo "${zsh_bin}" | sudo tee -a /etc/shells >/dev/null
  fi

  if chsh -s "$zsh_bin"; then
    echo "Default shell changed to ${zsh_bin}. Log out and back in."
    return 0
  fi

  echo "chsh failed, trying usermod ..."
  if sudo usermod -s "$zsh_bin" "$user"; then
    echo "Default shell changed to ${zsh_bin}. Log out and back in."
  else
    echo "Could not change the default shell. Run manually: chsh -s ${zsh_bin}"
  fi
}

apply_gnome() {
  local f name path
  command -v dconf >/dev/null 2>&1 || return 0

  for f in "${REPO_DIR}"/gnome/dconf/*.ini; do
    [[ -e "$f" ]] || continue
    name="$(basename "$f" .ini)"
    path="/org/gnome/${name//__//}/"
    echo "Loading dconf ${path}"
    if ! $DRY_RUN; then
      dconf load "$path" < "$f"
    fi
  done
}

main() {
  echo "Repository: ${REPO_DIR}"
  echo "Target:     ${TARGET}"

  backup_targets

  echo "Initialising nvim submodule ..."
  run git -C "$REPO_DIR" submodule update --init --recursive

  if $INSTALL_PACKAGES; then
    install_packages
  fi

  stow_dotfiles
  install_tpm
  set_default_shell

  if $APPLY_GNOME; then
    apply_gnome
  else
    echo "GNOME settings not applied (use --gnome to load dconf dumps)."
  fi

  echo
  echo "Done."
  echo "GNOME extensions list: ${REPO_DIR}/gnome/extensions.txt"
  echo "Install them with Extension Manager or gnome-extensions install."
  if $DRY_RUN; then
    echo "This was a dry run; nothing was changed."
  fi
}

main
