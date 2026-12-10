sta() {
  [ -n "${1:-}" ] || {
    echo "Usage: sta <host>" >&2
    return 1
  }
  ssh -t "$1" "tmux attach -d 2>/dev/null || tmux new-session -s main"
}

_tmux_name() {
  awk 'BEGIN {
    srand()
    na = split("bouncy breezy cheeky chirpy cozy crispy dizzy feral fizzy giddy goofy jazzy jolly loopy nimble peppy rowdy shiny sneaky spicy spry toasty turbo wily zesty", a, " ")
    nn = split("arcade bazaar beacon bunker burrow camp castle cavern citadel forge goblin hideout hoard kettle lair market meadow outpost palace portal workshop", n, " ")
    print a[int(rand() * na) + 1] "-" n[int(rand() * nn) + 1]
  }'
}

if dot_has tmux && [ "${DOTFILES_TMUX_AUTOSTART:-0}" = 1 ] &&
  [ -z "${TMUX:-}" ] && [ -z "${SSH_CONNECTION:-}${SSH_TTY:-}" ]; then
  tmux new-session -A -s "${DOTFILES_TMUX_SESSION:-$(_tmux_name)}"
fi
