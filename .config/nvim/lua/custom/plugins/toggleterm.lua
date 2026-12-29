return {
	'akinsho/toggleterm.nvim',
	version = '*',
	config = function()
		require('toggleterm').setup({
			size = 10,
			-- open_mapping = [[<C-\>]],
			hide_numbers = true,
			shade_filetypes = {},
			shade_terminals = true,
			shading_factor = 2,
			start_in_insert = true,
			persist_size = true,
			direction = 'float',
			close_on_exit = true,
			shell = vim.o.shell,
			float_opts = {
				border = 'curved',
				winblend = 0,
				highlights = {
					border = 'Normal',
					background = 'Normal',
				},
			},
		})

		vim.keymap.set({ 'n', 'i', 'v', 't' }, '<C-\\>', function()
			if vim.bo.buftype == '' then
				vim.cmd('write')
			end
			require('toggleterm').toggle()
		end, { noremap = true, silent = true, desc = 'Save & Toggle Terminal' })

		-- Optional: floating terminal for lazygit or similar
		local Terminal = require('toggleterm.terminal').Terminal

		-- lazygit terminal. The lazygit process keeps the directory it was started in, so if Neovim's
		-- cwd changed since (e.g. switching git worktree with <leader>gw), restart it in the new cwd.
		local lazygit
		local function lazygit_toggle()
			if vim.bo.buftype == '' then
				vim.cmd('write')
			end
			local cwd = vim.fn.getcwd()
			if lazygit and lazygit.dir ~= cwd and not lazygit:is_open() then
				lazygit:shutdown()
				lazygit = nil
			end
			if not lazygit then
				lazygit = Terminal:new({ cmd = 'lazygit', dir = cwd, hidden = true, direction = 'float' })
			end
			lazygit:toggle()
		end
		vim.keymap.set('n', '<leader>gg', lazygit_toggle, { desc = 'Toggle Lazygit' })
	end,
}
