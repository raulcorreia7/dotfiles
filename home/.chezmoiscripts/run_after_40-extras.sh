#!/bin/sh
# Installs local extensions/mods fetched by .chezmoiexternal.toml.tmpl (omp-extensions, herdr-gameskins).
set -eu

install_omp_extensions() {
  installer="${XDG_DATA_HOME:-$HOME/.local/share}/omp-extensions/install.sh"
  [ -x "$installer" ] || return 0
  if grep -q -- "--sync-keymap" "$installer" 2>/dev/null; then
    "$installer" --sync-keymap >/dev/null
  else
    "$installer" >/dev/null
  fi
  return 0
}

install_herdr_gameskins() {
  for tool in bun lame; do
    command -v "$tool" >/dev/null 2>&1 || return 0
  done

  if ! command -v herdr-app >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/herdr-app" ] && command -v curl >/dev/null 2>&1; then
    curl -fsSL https://releases.herdr.dev/app/install.sh | sh
  fi

  src="${XDG_CONFIG_HOME:-$HOME/.config}/herdr-app/mods/gameskins"
  [ -d "$src" ] || return 0
  missing=""
  for skin in warcraft starcraft ja2 diablo2 dota2 wow; do
    [ -f "$src/skins/$skin/manifest.json" ] || missing="$missing $skin"
  done
  [ -n "$missing" ] || return 0
  (
    cd "$src"
    bun install --frozen-lockfile
    for skin in $missing; do
      bun run setup "$skin"
    done
  )
}

main() {
  install_omp_extensions
  install_herdr_gameskins
}

main "$@"
