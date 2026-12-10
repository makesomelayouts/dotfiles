#!/usr/bin/env bash
#
# Back up the files managed by this repository before stowing.
# Backups go to ~/.dotfiles-backup/<timestamp>/.
#
set -euo pipefail

BACKUP_ROOT="${HOME}/.dotfiles-backup"
TIMESTAMP="$(date +%Y-%m-%d_%H-%M-%S)"
BACKUP_DIR="${BACKUP_ROOT}/${TIMESTAMP}"

TARGETS=(
  ".zshrc"
  ".p10k.zsh"
  ".tmux.conf"
  ".config/fastfetch"
  ".config/mpv"
  ".config/nvim"
)

created=false
for rel in "${TARGETS[@]}"; do
  abs="${HOME}/${rel}"
  [[ -e "$abs" || -L "$abs" ]] || continue

  if ! $created; then
    mkdir -p "$BACKUP_DIR"
    created=true
  fi

  mkdir -p "${BACKUP_DIR}/$(dirname "$rel")"
  cp -a "$abs" "${BACKUP_DIR}/${rel}"
  echo "backed up ~/${rel}"
done

if $created; then
  echo "Backup written to ${BACKUP_DIR}"
else
  echo "Nothing to back up."
fi
