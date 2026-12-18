# AI command
# ------------------------------------------------------------------------------
ai() {
  if [ -p /dev/stdin ]; then
    claude -p "$(cat)" "$*" | glow
  else
    claude -p "$*" | glow
  fi
}

# sesh (tmux session manager)
# ------------------------------------------------------------------------------
# s        -> open the sesh picker
# s <name> -> connect to a session / dir directly
s() {
  if [ $# -eq 0 ]; then
    ~/.config/sesh/picker.sh --height 60%
  else
    sesh connect "$@"
  fi
}

# Alt-s -> sesh picker (works outside and inside tmux); bound in scripts.zsh
sesh-sessions() {
  zle push-input
  BUFFER='~/.config/sesh/picker.sh --height 60%'
  zle accept-line
}
zle -N sesh-sessions

# C++23 compile
# ------------------------------------------------------------------------------
com() {
  if [ $# -eq 0 ]; then
    echo "Usage: com <source.cpp>"
    return 1
  fi

  local source="$1"
  local output="${source%.*}"

  g++ "$source" -std=c++23 -O2 -o "$output" -Wall -Wextra -DLOCAL
}
