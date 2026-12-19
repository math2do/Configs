-- Syntax highlighting / parsing.
--
-- nvim-treesitter is on the `main` branch (rewrite): `setup()` only accepts `install_dir`, and
-- highlight / ensure_installed / auto_install options no longer exist. Instead:
--   * parsers are installed with `require('nvim-treesitter').install()` (async, no-op if present)
--   * highlighting is started per buffer with `vim.treesitter.start()` (FileType autocmd below)
--   * parsers for other filetypes are installed on demand the first time such a file is opened
-- Indentation (experimental on main) and folding are not enabled.
local parsers = {
	'bash',
	'c',
	'cpp',
	'css',
	'diff',
	'dockerfile',
	'git_rebase',
	'gitcommit',
	'go',
	'gomod',
	'gosum',
	'gotmpl',
	'helm', -- Helm templates (inherits gotmpl, injects yaml)
	'html',
	'java',
	'javascript',
	'json',
	'lua',
	'luadoc',
	'make',
	'markdown',
	'markdown_inline',
	'python',
	'query',
	'regex',
	'toml',
	'tsx',
	'typescript',
	'vim',
	'vimdoc',
	'yaml',
}

return {
	'nvim-treesitter/nvim-treesitter',
	branch = 'main',
	lazy = false, -- main branch does not support lazy-loading
	build = ':TSUpdate',
	config = function()
		local ts = require('nvim-treesitter')
		ts.install(parsers)

		-- Start treesitter highlighting for a buffer; return false if no parser is available
		local function start(buf, lang)
			if not vim.api.nvim_buf_is_valid(buf) then
				return false
			end
			return pcall(vim.treesitter.start, buf, lang)
		end

		vim.api.nvim_create_autocmd('FileType', {
			group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
			desc = 'Start treesitter highlighting (install missing parser on demand)',
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang or start(args.buf, lang) then
					return
				end
				-- No parser yet: install it if nvim-treesitter supports the language, then start
				if vim.list_contains(ts.get_available(), lang) then
					ts.install(lang):await(function(err)
						if not err then
							vim.schedule(function()
								start(args.buf, lang)
							end)
						end
					end)
				end
			end,
		})
	end,
}
