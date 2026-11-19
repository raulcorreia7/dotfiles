# mise: shims keep non-interactive shells working; activate hooks interactive ones.
# Tools that mise installs (such as worktrunk) are on PATH only after this file.
dot_has mise || return 0

_shims="${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims"
[ -d "$_shims" ] && dot_path_add "$_shims"
unset _shims

dot_interactive && eval "$(mise activate "$(dot_shell)")"
