-- Small editing / UI helpers
return {
	-- Detect tabstop and shiftwidth automatically
	'NMAC427/guess-indent.nvim',

	-- Git signs in the gutter (keymaps: lua/kickstart/plugins/gitsigns.lua)
	{
		'lewis6991/gitsigns.nvim',
		opts = {
			signs = {
				add = { text = '+' },
				change = { text = '~' },
				delete = { text = '_' },
				topdelete = { text = '‾' },
				changedelete = { text = '~' },
			},
		},
	},

	-- Highlight TODO, NOTE, etc. in comments
	{
		'folke/todo-comments.nvim',
		event = 'VimEnter',
		dependencies = { 'nvim-lua/plenary.nvim' },
		opts = { signs = false },
		keys = {
			-- ]t / [t replace Neovim's default :tnext / :tprevious (ctags), unused with LSP
			{ ']t', function() require('todo-comments').jump_next() end, desc = 'Next todo comment' },
			{ '[t', function() require('todo-comments').jump_prev() end, desc = 'Previous todo comment' },
			{ '<leader>st', '<cmd>TodoTelescope<cr>', desc = '[S]earch [T]odo comments' },
		},
	},

	-- Collection of small independent modules
	{
		'echasnovski/mini.nvim',
		config = function()
			-- Around/Inside textobjects, e.g. va), yinq, ci'
			require('mini.ai').setup({ n_lines = 500 })

			-- Surroundings: gsaiw), gsd', gsr)'  (on `gs` so flash.nvim can use `s`)
			require('mini.surround').setup({
				mappings = {
					add = 'gsa',
					delete = 'gsd',
					find = 'gsf',
					find_left = 'gsF',
					highlight = 'gsh',
					replace = 'gsr',
				},
			})

			local statusline = require('mini.statusline')
			statusline.setup({ use_icons = vim.g.have_nerd_font })
			---@diagnostic disable-next-line: duplicate-set-field
			statusline.section_location = function()
				return '%2l:%-2v'
			end
		end,
	},
}
