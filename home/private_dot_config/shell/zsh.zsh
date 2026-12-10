export ZIM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zim"
export ZIM_CONFIG_FILE="$SHELL_DIR/zimrc"

ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
POWERLEVEL9K_INSTANT_PROMPT=off

if [[ -r $ZIM_HOME/zimfw.zsh ]]; then
  [[ $ZIM_HOME/init.zsh -nt $ZIM_CONFIG_FILE ]] || source "$ZIM_HOME/zimfw.zsh" init -q
  [[ -r $ZIM_HOME/init.zsh ]] && source "$ZIM_HOME/init.zsh"

  if [[ -r $ZIM_HOME/modules/powerlevel10k/config/p10k-lean.zsh ]]; then
    source "$ZIM_HOME/modules/powerlevel10k/config/p10k-lean.zsh"
    unset POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_{CONTENT,VISUAL_IDENTIFIER}_EXPANSION
    POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(${POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS:#context})
    POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(context $POWERLEVEL9K_LEFT_PROMPT_ELEMENTS)
  fi
else
  print -u2 'zim: zimfw.zsh is missing; run: chezmoi apply'
fi

if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down
fi

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' menu select
