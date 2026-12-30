return {
	'nvim-lualine/lualine.nvim',
	dependencies = { 'nvim-tree/nvim-web-devicons' },
	config = function()
		local lualine = require('lualine')

		-- Macro recording indicator. Neovim's own "recording @a" is part of the mode message, which is
		-- hidden by `showmode = false` (options.lua), so show it in the statusline instead.
		local function macro_recording()
			local reg = vim.fn.reg_recording()
			return reg == '' and '' or ('󰑋 recording @' .. reg)
		end

		lualine.setup({
			options = {
				-- theme = 'dracula', -- some text are not appearing with this theme
				icons_enabled = true,
			},
			sections = {
				lualine_x = {
					{ macro_recording, color = { fg = '#ff9e64', gui = 'bold' } },
					'encoding',
					'fileformat',
					'filetype',
				},
			},
		})

		-- Redraw right away when recording starts/stops (lualine otherwise waits for its refresh timer).
		-- On RecordingLeave, reg_recording() still returns the register, so refresh on the next tick.
		vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
			group = vim.api.nvim_create_augroup('lualine-macro', { clear = true }),
			callback = function()
				vim.schedule(function()
					lualine.refresh({ place = { 'statusline' } })
				end)
			end,
		})
	end,
}
