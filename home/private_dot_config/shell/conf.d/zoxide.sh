# zoxide: `z` jumps to frequent directories.
dot_has zoxide || return 0

eval "$(zoxide init "$(dot_shell)")"
