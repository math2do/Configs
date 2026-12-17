-- Colorscheme + transparency tweaks
return {
	'folke/tokyonight.nvim',
	priority = 1000, -- load before other start plugins
	config = function()
		---@diagnostic disable-next-line: missing-fields
		require('tokyonight').setup({
			styles = { comments = { italic = false } },
			transparent = true,
		})
		vim.cmd.colorscheme('tokyonight-night')

		local hl = function(group, val)
			vim.api.nvim_set_hl(0, group, val)
		end

		-- Transparent backgrounds
		for _, group in ipairs({
			'Normal',
			'NormalFloat',
			'NormalNC',
			'NeoTreeNormal',
			'NeoTreeNormalNC',
			'NeoTreeEndOfBuffer',
		}) do
			hl(group, { bg = 'none' })
		end
		hl('NeoTreeWinSeparator', { fg = '#3b4261', bg = 'none' })

		-- Line numbers and comments
		hl('LineNr', { fg = '#737aa2' })
		hl('LineNrAbove', { fg = '#737aa2' })
		hl('LineNrBelow', { fg = '#737aa2' })
		hl('Comment', { fg = '#737aa2', italic = false })
	end,
}
