-- Autoformat (on save and with <leader>f)
local prettier = { 'prettierd', 'prettier', stop_after_first = true }

return {
	'stevearc/conform.nvim',
	event = { 'BufWritePre' },
	cmd = { 'ConformInfo' },
	keys = {
		{
			'<leader>f',
			function()
				require('conform').format({ async = true, lsp_format = 'fallback' })
			end,
			mode = '',
			desc = '[F]ormat buffer',
		},
	},
	opts = {
		notify_on_error = false,
		format_on_save = function(bufnr)
			-- Filetypes to skip on save, e.g. { c = true, cpp = true }
			local disable_filetypes = {}
			if disable_filetypes[vim.bo[bufnr].filetype] then
				return nil
			end
			-- 1500 ms: prettierd needs time to start its daemon on the first save of a session
			return { timeout_ms = 1500, lsp_format = 'fallback' }
		end,
		formatters_by_ft = {
			lua = { 'stylua' },
			go = { 'goimports', 'gofmt' },
			cpp = { 'custom_clang_format' },
			c = { 'custom_clang_format' },
			markdown = { 'markdownlint' },
			sh = { 'shfmt' },
			zsh = { 'shfmt_zsh' },
			python = { 'black' },
			yaml = { 'yamlfmt' },
			yml = { 'yamlfmt' },
			-- java = { 'google-java-format' },
			-- palantir: 4-space indent, 120 columns (same as the IntelliJ palantir-java-format plugin)
			java = { 'palantir-java-format' },
			javascript = prettier,
			typescript = prettier,
			css = prettier,
			javascriptreact = prettier,
			typescriptreact = prettier,
			json = prettier,
			jsonc = prettier, -- tsconfig.json, .eslintrc.json, .vscode/*.json, ...
			html = prettier,
		},
		formatters = {
			prettierd = {
				-- Fallback config when the project has no prettier config of its own
				-- (conform wants a { NAME = value } map, not 'NAME=value' strings)
				env = {
					PRETTIERD_DEFAULT_CONFIG = vim.fn.expand('~/Configs/.prettierrc'),
				},
			},
			markdownlint = {
				prepend_args = { '--config', vim.fn.expand('~/Configs/.markdownlint.json') },
			},
			-- shfmt >= 3.13 supports zsh; force the dialect since files like ~/.zshrc have no .zsh extension
			shfmt_zsh = {
				inherit = 'shfmt',
				prepend_args = { '-ln', 'zsh' },
			},
			stylua = {
				prepend_args = { '--quote-style', 'ForceSingle' },
			},
			-- ['google-java-format'] = {
			-- 	-- Google style is always 2 spaces; use the 4-space AOSP variant when the buffer is indented by 4
			-- 	-- (from the project's .editorconfig, or detected by guess-indent)
			-- 	prepend_args = function(_, ctx)
			-- 		return vim.bo[ctx.buf].shiftwidth == 4 and { '--aosp' } or {}
			-- 	end,
			-- },
			custom_clang_format = {
				command = 'clang-format',
				args = {
					'--style={BasedOnStyle: Google, IndentWidth: 2, ColumnLimit: 0, AlignAfterOpenBracket: DontAlign}',
				},
				stdin = true,
			},
		},
	},
}
