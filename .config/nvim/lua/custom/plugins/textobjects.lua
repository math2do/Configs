-- Treesitter text objects: move / swap by syntax node (function, class, parameter, ...).
-- `main` branch to match nvim-treesitter's `main` branch (the old `master` setup API is incompatible).
--
-- Selecting (`vam`, `dic`, `yao`, ...) is done through mini.ai in lua/plugins/editor.lua, which uses this
-- plugin's queries; mini.ai keeps brackets, quotes, tags, function calls (`f`) and arguments (`a`).

local function move(fn, query)
	return function()
		require('nvim-treesitter-textobjects.move')[fn](query, 'textobjects')
	end
end

local function swap(fn, query)
	return function()
		require('nvim-treesitter-textobjects.swap')[fn](query)
	end
end

local nxo = { 'n', 'x', 'o' }

return {
	'nvim-treesitter/nvim-treesitter-textobjects',
	branch = 'main',
	event = 'VeryLazy',
	dependencies = { 'nvim-treesitter/nvim-treesitter' },
	init = function()
		-- Neovim's own filetype plugins for these languages define buffer-local ]] / ]m / ... mappings that
		-- would shadow the moves below. Markdown / help keep theirs (]] jumps between headings there).
		for _, ft in ipairs({ 'go', 'python', 'sql', 'vim', 'rust', 'ruby', 'php' }) do
			vim.g['no_' .. ft .. '_maps'] = true
		end
	end,
	keys = {
		-- Move (jumps are added to the jumplist: <C-o> goes back)
		{ ']m', move('goto_next_start', '@function.outer'), mode = nxo, desc = 'Next function start' },
		{ '[m', move('goto_previous_start', '@function.outer'), mode = nxo, desc = 'Previous function start' },
		{ ']M', move('goto_next_end', '@function.outer'), mode = nxo, desc = 'Next function end' },
		{ '[M', move('goto_previous_end', '@function.outer'), mode = nxo, desc = 'Previous function end' },
		{ ']]', move('goto_next_start', '@class.outer'), mode = nxo, desc = 'Next class start' },
		{ '[[', move('goto_previous_start', '@class.outer'), mode = nxo, desc = 'Previous class start' },
		{ '][', move('goto_next_end', '@class.outer'), mode = nxo, desc = 'Next class end' },
		{ '[]', move('goto_previous_end', '@class.outer'), mode = nxo, desc = 'Previous class end' },
		{ ']i', move('goto_next_start', '@conditional.outer'), mode = nxo, desc = 'Next conditional' },
		{ '[i', move('goto_previous_start', '@conditional.outer'), mode = nxo, desc = 'Previous conditional' },
		{ ']o', move('goto_next_start', '@loop.outer'), mode = nxo, desc = 'Next loop' },
		{ '[o', move('goto_previous_start', '@loop.outer'), mode = nxo, desc = 'Previous loop' },
		{ ']a', move('goto_next_start', '@parameter.inner'), mode = nxo, desc = 'Next parameter' },
		{ '[a', move('goto_previous_start', '@parameter.inner'), mode = nxo, desc = 'Previous parameter' },
		-- Swap (pairs with <A-j>/<A-k> line moves)
		{ '<A-l>', swap('swap_next', '@parameter.inner'), desc = 'Swap parameter with next' },
		{ '<A-h>', swap('swap_previous', '@parameter.inner'), desc = 'Swap parameter with previous' },
	},
	config = function()
		require('nvim-treesitter-textobjects').setup({
			select = { lookahead = true },
			move = { set_jumps = true },
		})
	end,
}
