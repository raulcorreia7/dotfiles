#!/bin/sh
set -eu

install_chezmoi() {
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm chezmoi
  elif command -v zb >/dev/null 2>&1; then
    zb install chezmoi
  elif command -v brew >/dev/null 2>&1; then
    brew install chezmoi
  else
    sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b "$HOME/.local/bin"
    PATH="$HOME/.local/bin:$PATH"
  fi
}

main() {
  case "${1:-}" in -h | --help)
    printf 'Usage: ./install.sh [chezmoi init args...]\n'
    return 0
    ;;
  esac
  command -v chezmoi >/dev/null 2>&1 || install_chezmoi
  src=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
  exec chezmoi init --apply --source "$src" "$@"
}

main "$@"
