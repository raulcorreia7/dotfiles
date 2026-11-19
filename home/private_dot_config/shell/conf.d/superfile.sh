# superfile: cd to its last directory on quit (cd_on_quit in its config.toml).
dot_has spf || return 0

spf() {
  export SPF_LAST_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir"
  command spf "$@"
  if [ -f "$SPF_LAST_DIR" ]; then
    # shellcheck source=/dev/null
    . "$SPF_LAST_DIR"
    rm -f "$SPF_LAST_DIR"
  fi
}
