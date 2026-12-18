-- Git-related plugins (diffview now, neogit later)
return {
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
