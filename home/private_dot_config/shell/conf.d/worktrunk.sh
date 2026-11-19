# Worktrunk: `wt switch` needs a shell function to change directory.
dot_interactive && dot_has wt || return 0

eval "$(command wt config shell init "$(dot_shell)")"
