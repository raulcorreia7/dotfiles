# nnn: `n` opens it and cds to its last directory on quit.
# Each setting is a default; set it in env.local to override it on one machine.
dot_has nnn || return 0

# detail view, text files open in an editor, show hidden files, a FIFO per nnn for preview-tui
: "${NNN_OPTS:=deHa}"
: "${NNN_TRASH:=2}" # delete moves files to the trash with gio
: "${NNN_BMS:=d:$HOME/Downloads;D:$HOME/Documents;p:$HOME/projects;c:$CONFIG_DIR}"
: "${NNN_TMPFILE:=$CONFIG_DIR/nnn/.lastd}"
# Plugins come from .chezmoiexternal.toml.tmpl; run one with `;` and its key. P picks any plugin.
# f open a file, c cd to a file's dir (both fuzzy), z zoxide jump, g git root,
# d diff the selection in nvim, p preview pane (a split inside tmux)
: "${NNN_PLUG:=f:fzopen;c:fzcd;z:autojump;g:gitroot;d:diffs;p:preview-tui;P:fzplug}"
export NNN_OPTS NNN_TRASH NNN_BMS NNN_TMPFILE NNN_PLUG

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
