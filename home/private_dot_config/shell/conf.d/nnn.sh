# nnn: `n` opens it and cds to its last directory on quit.
# Each setting is a default; set it in env.local to override it on one machine.
dot_has nnn || return 0

: "${NNN_OPTS:=deH}" # detail view, text files open in an editor, show hidden files
: "${NNN_TRASH:=2}"  # delete moves files to the trash with gio
: "${NNN_BMS:=d:$HOME/Downloads;D:$HOME/Documents;p:$HOME/projects;c:$CONFIG_DIR}"
: "${NNN_TMPFILE:=$CONFIG_DIR/nnn/.lastd}"
export NNN_OPTS NNN_TRASH NNN_BMS NNN_TMPFILE

n() {
  if [ "${NNNLVL:-0}" -ne 0 ]; then
    echo "nnn is already running"
    return
  fi
  # VISUAL is a GUI editor; edit from nnn in the terminal editor instead.
  VISUAL="$EDITOR" command nnn "$@"
  if [ -f "$NNN_TMPFILE" ]; then
    # shellcheck source=/dev/null
    . "$NNN_TMPFILE"
    rm -f "$NNN_TMPFILE"
  fi
}
