# fzf: key bindings (Ctrl-R, Ctrl-T, Alt-C) and completion.
dot_has fzf || return 0

eval "$(fzf "--$(dot_shell)")"
