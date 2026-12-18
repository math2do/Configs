-- Git-related plugins: diffview + neogit
return {
	{
		'NeogitOrg/neogit',
		cmd = 'Neogit',
		keys = {
			{ '<leader>gn', '<cmd>Neogit<cr>', desc = 'git [n]eogit status' },
			{ '<leader>gN', '<cmd>Neogit cwd=%:p:h<cr>', desc = 'git [N]eogit (current file repo)' },
			{ '<leader>gc', '<cmd>Neogit commit<cr>', desc = 'git [c]ommit' },
			{ '<leader>gl', '<cmd>Neogit log<cr>', desc = 'git [l]og' },
			{ '<leader>gP', '<cmd>Neogit push<cr>', desc = 'git [P]ush' },
			{ '<leader>gF', '<cmd>Neogit pull<cr>', desc = 'git pull ([F]etch+merge)' },
			{ '<leader>gB', '<cmd>Neogit branch<cr>', desc = 'git [B]ranch' },
		},
		dependencies = {
			'nvim-lua/plenary.nvim',
			'sindrets/diffview.nvim',
			'nvim-telescope/telescope.nvim',
		},
		opts = {
			integrations = {
				diffview = true,
				telescope = true,
			},
		},
	},
	{
		'sindrets/diffview.nvim',
		cmd = {
			'DiffviewOpen',
			'DiffviewClose',
			'DiffviewToggleFiles',
			'DiffviewFocusFiles',
			'DiffviewRefresh',
			'DiffviewFileHistory',
		},
		keys = {
			{
				'<leader>gv',
				function()
					if next(require('diffview.lib').views) then
						vim.cmd('DiffviewClose')
					else
						vim.cmd('DiffviewOpen')
					end
				end,
				desc = 'git diff[v]iew toggle',
			},
			{ '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', desc = 'git file [h]istory' },
			{ '<leader>gh', ':\'<,\'>DiffviewFileHistory<cr>', mode = 'v', desc = 'git selection [h]istory' },
			{ '<leader>gH', '<cmd>DiffviewFileHistory<cr>', desc = 'git repo [H]istory' },
			{ '<leader>gm', '<cmd>DiffviewOpen origin/main...HEAD<cr>', desc = 'git diff vs [m]ain' },
		},
		dependencies = { 'nvim-tree/nvim-web-devicons' },
		opts = {},
	},
}
