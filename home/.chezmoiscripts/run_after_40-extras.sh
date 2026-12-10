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
}

install_herdr_gameskins() {
  command -v bun >/dev/null 2>&1 || return 0

  if ! command -v herdr-app >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/herdr-app" ] && command -v curl >/dev/null 2>&1; then
    curl -fsSL https://releases.herdr.dev/app/install.sh | sh
  fi

  app_home="${XDG_CONFIG_HOME:-$HOME/.config}/herdr-app"
  src="$app_home/mods/gameskins"
  [ -d "$src" ] || return 0

  needs_publish=0
  [ -f "$src/main.js" ] || needs_publish=1
  for skin in warcraft starcraft1 starcraft2 wow diablo2 dota2 atelier apollo corpops; do
    [ -f "$app_home/layouts/$skin.json" ] && [ -f "$app_home/themes/$skin.json" ] || needs_publish=1
  done
  [ "$needs_publish" -eq 1 ] || return 0
  (
    cd "$src"
    bun install --frozen-lockfile
    bun tools/build.ts --release --publish
  )
}

main() {
  install_omp_extensions
  install_herdr_gameskins
}

main "$@"
