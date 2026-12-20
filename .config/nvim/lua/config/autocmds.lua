-- [[ Autocommands ]]  See `:help lua-guide-autocommands`

-- Highlight when yanking text
vim.api.nvim_create_autocmd('TextYankPost', {
	desc = 'Highlight when yanking (copying) text',
	group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
	callback = function()
		-- Neovim 0.13 renamed vim.hl.on_yank() to vim.hl.hl_op() (old name removed in 0.14)
		if vim.hl.hl_op then
			vim.hl.hl_op()
		else
			---@diagnostic disable-next-line: deprecated -- fallback for Neovim < 0.13 only
			vim.hl.on_yank()
		end
	end,
})
