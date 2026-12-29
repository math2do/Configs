# eza (better ls)
# ------------------------------------------------------------------------------
if type eza &>/dev/null; then
  alias lt2="eza -lTg --level=2 --icons=always"
  alias lt3="eza -lTg --level=3 --icons=always"
  alias lt4="eza -lTg --level=4 --icons=always"
  alias lt="eza -lTg --icons=always"
  alias lta2="eza -lTag --level=2 --icons=always"
  alias lta3="eza -lTag --level=3 --icons=always"
  alias lta4="eza -lTag --level=4 --icons=always"
  alias lta="eza -lTag --icons=always"
fi

# fzf (fuzzy finder)
# ------------------------------------------------------------------------------
if type fzf &>/dev/null; then
  source <(fzf --zsh)

  export FZF_CTRL_R_OPTS="
  --color header:italic
  --height=80%
  --bind 'ctrl-y:execute-silent(echo -n {2..} | xclip)+abort'
  --header 'CTRL-Y: Copy command into clipboard, CTRL-/: Toggle line wrapping, CTRL-R: Toggle sorting by relevance'
  "

  export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'batcat -n --color=always {}'
  --height=80%
  --bind 'ctrl-/:change-preview-window(down|hidden|)'
  --header 'CTRL-/: Toggle preview window position'
  "

  export FZF_ALT_C_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'tree -C {}'
  --height=80%
  --bind 'ctrl-/:change-preview-window(down|hidden|)'
  --header 'CTRL-/: Toggle preview window position'
  "
fi

# Open buffer line in editor
# Open using shortcut Ctrl+X, Ctrl+E
autoload -Uz edit-command-line
zle -N edit-command-line

# enable vi mode in zsh
# NOTE: All the keybinding must be set after enabling vi mode, otherwise they won't work 
set -o vi

bindkey '^x^e' edit-command-line
# Same from vi normal mode: v (like bash vi mode, replaces visual select) or Ctrl+X, Ctrl+E
bindkey -M vicmd 'v' edit-command-line
bindkey -M vicmd '^x^e' edit-command-line

bindkey ' ' magic-space

bindkey '^f' autosuggest-accept

# sesh picker (widget defined in functions.zsh)
bindkey -M viins '\es' sesh-sessions
bindkey -M vicmd '\es' sesh-sessions

