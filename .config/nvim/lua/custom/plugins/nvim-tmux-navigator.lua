-- Seamless <C-h/j/k/l> navigation across nvim splits and tmux panes (paired with .tmux.conf)
return {
	'christoomey/vim-tmux-navigator',
	cmd = { 'TmuxNavigateLeft', 'TmuxNavigateDown', 'TmuxNavigateUp', 'TmuxNavigateRight' },
	init = function()
		-- Disable default mappings so <C-\> (TmuxNavigatePrevious) doesn't clash with toggleterm
		vim.g.tmux_navigator_no_mappings = 1
	end,
	keys = {
		{ '<C-h>', '<cmd>TmuxNavigateLeft<CR>', desc = 'Navigate left (nvim/tmux)' },
		{ '<C-j>', '<cmd>TmuxNavigateDown<CR>', desc = 'Navigate down (nvim/tmux)' },
		{ '<C-k>', '<cmd>TmuxNavigateUp<CR>', desc = 'Navigate up (nvim/tmux)' },
		{ '<C-l>', '<cmd>TmuxNavigateRight<CR>', desc = 'Navigate right (nvim/tmux)' },
	},
}
