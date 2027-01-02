-- Small editing / UI helpers
return {
	-- Detect tabstop and shiftwidth automatically
	-- opts = {} makes lazy.nvim call setup(); without it the plugin never detects anything
	{ 'NMAC427/guess-indent.nvim', opts = {} },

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
		-- treesitter textobject queries (@function.outer, ...) used by the mini.ai specs below
		dependencies = { 'nvim-treesitter/nvim-treesitter-textobjects' },
		config = function()
			-- Around/Inside textobjects, e.g. va), yinq, ci'
			-- Treesitter-based ones are added here (not as separate keymaps) so they share mini.ai's
			-- `a`/`i` prefixes and next/last variants: `vam` function, `dic` class body, `yanm` next function.
			local ai = require('mini.ai')
			local ts = ai.gen_spec.treesitter
			-- select whole lines for the `a` variant (functions, classes)
			local linewise = function(spec)
				return function(ai_type, id, opts)
					local regions = spec(ai_type, id, opts)
					if ai_type == 'a' then
						for _, r in ipairs(regions) do
							r.vis_mode = 'V'
						end
					end
					return regions
				end
			end
			ai.setup({
				n_lines = 500,
				custom_textobjects = {
					m = linewise(ts({ a = '@function.outer', i = '@function.inner' })), -- function / method definition
					c = linewise(ts({ a = '@class.outer', i = '@class.inner' })), -- class / struct
					i = ts({ a = '@conditional.outer', i = '@conditional.inner' }), -- if / conditional
					o = ts({ a = '@loop.outer', i = '@loop.inner' }), -- loop (`l` is mini.ai's "last")
					['='] = ts({ a = '@assignment.outer', i = '@assignment.rhs' }), -- assignment / right-hand side
					['/'] = ts({ a = '@comment.outer', i = '@comment.inner' }), -- comment
				},
			})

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
