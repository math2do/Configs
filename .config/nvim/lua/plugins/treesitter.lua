-- Syntax highlighting / parsing.
--
-- nvim-treesitter is on the `main` branch (rewrite): `setup()` only accepts `install_dir`, and
-- highlight / ensure_installed / auto_install options no longer exist. Instead:
--   * parsers are installed with `require('nvim-treesitter').install()` (async, no-op if present)
--   * highlighting is started per buffer with `vim.treesitter.start()` (FileType autocmd below)
--   * parsers for other filetypes are installed on demand the first time such a file is opened
--   * folds use treesitter (foldexpr) in every window showing a buffer with highlighting
-- Indentation (experimental on main) is not enabled.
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
	'sql', -- also used by cmp-dbee for completion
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

		-- Treesitter folds for every window showing `buf`. Skips diff windows (Diffview, :diffthis),
		-- which rely on foldmethod=diff to hide unchanged lines.
		local function set_folds(buf)
			for _, win in ipairs(vim.fn.win_findbuf(buf)) do
				if not vim.wo[win].diff then
					vim.wo[win][0].foldmethod = 'expr'
					vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
				end
			end
		end

		-- Start treesitter highlighting (+ folds) for a buffer; return false if no parser is available
		local function start(buf, lang)
			if not vim.api.nvim_buf_is_valid(buf) then
				return false
			end
			-- Only when highlight queries exist: a parser without them (e.g. a stale one left over from the
			-- old master branch) would turn off Vim's regex syntax and leave the buffer uncoloured.
			local ok, query = pcall(vim.treesitter.query.get, lang, 'highlights')
			if not ok or not query then
				return false
			end
			if not pcall(vim.treesitter.start, buf, lang) then
				return false
			end
			set_folds(buf)
			return true
		end

		local group = vim.api.nvim_create_augroup('treesitter-start', { clear = true })

		-- Buffer shown in a (new) window after highlighting started, e.g. :b, :split, background loads
		vim.api.nvim_create_autocmd('BufWinEnter', {
			group = group,
			desc = 'Treesitter folds for buffers with treesitter highlighting',
			callback = function(args)
				if vim.treesitter.highlighter.active[args.buf] then
					set_folds(args.buf)
				end
			end,
		})

		vim.api.nvim_create_autocmd('FileType', {
			group = group,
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
