-- flash.nvim: jump anywhere with labels (search / treesitter / enhanced f,t)
-- mini.surround was moved to `gs*` (lua/plugins/editor.lua) to free up `s`.
return {
	'folke/flash.nvim',
	event = 'VeryLazy', -- needed for char mode (f/F/t/T/;/,) to be active
	---@type Flash.Config
	opts = {
		modes = {
			char = { enabled = true }, -- labels + multi-line jumps for f/F/t/T, repeat with ; and ,
		},
	},
	keys = {
		{
			's',
			mode = { 'n', 'x', 'o' },
			function()
				require('flash').jump()
			end,
			desc = 'Flash jump',
		},
		{
			'S',
			mode = { 'n', 'x', 'o' },
			function()
				require('flash').treesitter()
			end,
			desc = 'Flash treesitter select',
		},
		{
			'r',
			mode = 'o',
			function()
				require('flash').remote()
			end,
			desc = 'Flash remote',
		},
		{
			'R',
			mode = { 'o', 'x' },
			function()
				require('flash').treesitter_search()
			end,
			desc = 'Flash treesitter search',
		},
		{
			'<C-s>',
			mode = 'c',
			function()
				require('flash').toggle()
			end,
			desc = 'Toggle flash in / search',
		},
	},
}
