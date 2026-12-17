-- [[ Bootstrap and configure lazy.nvim ]]  See `:help lazy.nvim.txt`
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
	local out = vim.fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		error('Error cloning lazy.nvim:\n' .. out)
	end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
	-- Core plugins: lua/plugins/*.lua
	{ import = 'plugins' },

	-- Near-upstream kickstart plugins (enable/disable here)
	require('kickstart.plugins.debug'),
	-- require('kickstart.plugins.indent_line'),
	require('kickstart.plugins.lint'),
	require('kickstart.plugins.autopairs'),
	require('kickstart.plugins.neo-tree'),
	require('kickstart.plugins.gitsigns'), -- recommended gitsigns keymaps

	-- Personal additions: lua/custom/plugins/*.lua
	{ import = 'custom.plugins' },
}, {
	ui = {
		-- Use lazy's default Nerd Font icons, otherwise fall back to unicode
		icons = vim.g.have_nerd_font and {} or {
			cmd = '⌘',
			config = '🛠',
			event = '📅',
			ft = '📂',
			init = '⚙',
			keys = '🗝',
			plugin = '🔌',
			runtime = '💻',
			require = '🌙',
			source = '📄',
			start = '🚀',
			task = '📌',
			lazy = '💤 ',
		},
	},
})
