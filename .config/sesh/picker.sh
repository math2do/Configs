#!/usr/bin/env bash
# fzf-based sesh picker. Used by tmux (`prefix T`, in a popup) and zsh (`Alt-s` / `s`).
# Extra args are passed to fzf (e.g. --height 50%).

selected=$(
	sesh list --icons | fzf \
		--no-sort --ansi --reverse --border --border-label ' sesh ' --prompt '⚡  ' \
		--header '^a all  ^t tmux  ^g configs  ^x zoxide  ^f find  ^d kill' \
		--bind 'tab:down,btab:up' \
		--bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
		--bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
		--bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
		--bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
		--bind 'ctrl-f:change-prompt(🔎  )+reload(fdfind -H -d 3 -t d -E .git -E node_modules . ~/Projects)' \
		--bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
		--preview-window 'right:55%' \
		--preview 'sesh preview {}' \
		"$@"
)

[[ -n "$selected" ]] && exec sesh connect "$selected"
