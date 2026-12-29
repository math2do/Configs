-- Git-related plugins: diffview + neogit + git-worktree
return {
	-- Worktrees: create / switch / delete through Telescope (:Telescope git_worktree ...).
	-- Switching changes Neovim's cwd, so Telescope, Neogit, Neo-tree etc. follow the new worktree.
	{
		'ThePrimeagen/git-worktree.nvim',
		event = 'VeryLazy',
		dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope.nvim' },
		keys = {
			{
				'<leader>gw',
				function()
					require('telescope').extensions.git_worktree.git_worktrees()
				end,
				desc = 'git [w]orktrees (switch / delete)',
			},
			{
				'<leader>gW',
				function()
					require('telescope').extensions.git_worktree.create_git_worktree()
				end,
				desc = 'git create [W]orktree',
			},
		},
		config = function()
			local worktree = require('git-worktree')
			worktree.setup({
				change_directory_command = 'cd', -- 'tcd' would only change the current tab
				update_on_change = true, -- reopen the current file in the new worktree if it exists there
				clearjumps_on_change = true,
			})
			require('telescope').load_extension('git_worktree')

			worktree.on_tree_change(function(op, md)
				local Op = worktree.Operations
				if op == Op.Switch then
					vim.notify('Worktree: switched to ' .. md.path)
				elseif op == Op.Create then
					vim.notify('Worktree: created ' .. md.path .. ' (' .. md.branch .. ')')
				elseif op == Op.Delete then
					vim.notify('Worktree: deleted ' .. md.path)
				end
			end)
		end,
	},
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
