[ -n "${_DOTFILES_INIT:-}" ] && return 0
_DOTFILES_INIT=1

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
SHELL_DIR="$CONFIG_DIR/shell"

dot_has() { command -v "$1" >/dev/null 2>&1; }
dot_interactive() { case "$-" in *i*) return 0 ;; *) return 1 ;; esac }
dot_shell() {
  if [ -n "${ZSH_VERSION:-}" ]; then echo zsh; elif [ -n "${BASH_VERSION:-}" ]; then echo bash; else echo sh; fi
}
dot_path_add() {
  case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac
}

[ -d /opt/homebrew/bin ] && dot_path_add /opt/homebrew/bin
[ -d /opt/homebrew/sbin ] && dot_path_add /opt/homebrew/sbin
[ -d /opt/zerobrew/prefix/bin ] && dot_path_add /opt/zerobrew/prefix/bin
[ -d "$DATA_DIR/zerobrew/prefix/bin" ] && dot_path_add "$DATA_DIR/zerobrew/prefix/bin"
dot_path_add "$HOME/.local/bin"
[ -d "$HOME/.opencode/bin" ] && dot_path_add "$HOME/.opencode/bin"
[ -d "$DATA_DIR/mise/shims" ] && dot_path_add "$DATA_DIR/mise/shims"

export EDITOR=nvim
export VISUAL=code
export LIGHTPANDA_DISABLE_TELEMETRY=true

[ -r "$SHELL_DIR/env.local" ] && . "$SHELL_DIR/env.local"

if [ -r "$CONFIG_DIR/homelab/ai.key" ]; then
  AI_API_KEY="$(cat "$CONFIG_DIR/homelab/ai.key")"
  export AI_API_KEY
fi

if dot_interactive; then
  _sh=$(dot_shell)
  [ -n "${ZSH_VERSION:-}" ] && . "$SHELL_DIR/zsh.zsh"
  [ -r "$HOME/.alias" ] && . "$HOME/.alias"
  [ -r "$HOME/.alias.local" ] && . "$HOME/.alias.local"

  dot_has mise && eval "$(mise activate "$_sh")"
  dot_has fzf && eval "$(fzf "--$_sh")"
  dot_has zoxide && eval "$(zoxide init "$_sh")"
  dot_has wt && eval "$(command wt config shell init "$_sh")"
  unset _sh

  . "$SHELL_DIR/tmux.sh"
fi

if [ -d "$SHELL_DIR/local.d" ]; then
  for _f in "$SHELL_DIR"/local.d/*.sh; do
    # shellcheck source=/dev/null
    [ -r "$_f" ] && . "$_f"
  done
  unset _f
fi
