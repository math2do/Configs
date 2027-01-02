-- LSP: lspconfig + mason. Server settings live in the `servers` table below.

-- Language servers (auto-installed via mason, configured with `vim.lsp.config`).
-- Keys: cmd, filetypes, capabilities, settings. Names are nvim-lspconfig names.
local servers = {
	jdtls = {}, -- installed here, but started by ftplugin/java.lua (see `manual_servers`)
	clangd = {},
	gopls = {},
	ts_ls = {},
	pyright = {
		settings = {
			python = {
				pythonPath = 'python3',
				analysis = {
					typeCheckingMode = 'basic',
					autoSearchPaths = true,
					useLibraryCodeForTypes = true,
				},
			},
		},
	},
	helm_ls = {
		-- Only attach to real files. helm_ls panics ("only file URIs are supported") on virtual buffers
		-- such as diffview://, fugitive:// or neogit diffs of old revisions, and the client then quits.
		root_dir = function(bufnr, on_dir)
			if vim.api.nvim_buf_get_name(bufnr):match('^%a[%w+.-]*://') then
				return
			end
			on_dir(vim.fs.root(bufnr, { 'Chart.yaml' }))
		end,
		settings = {
			['helm-ls'] = {
				yamlls = {
					path = 'yaml-language-server',
					enabled = true,
					config = {
						schemas = { kubernetes = 'templates/**' },
						completion = true,
						hover = true,
					},
				},
			},
		},
	},
	yamlls = {
		settings = {
			yaml = {
				-- Schemas are picked per file by SchemaStore (docker-compose, GitHub workflows, Ansible
				-- playbook.yml / inventory.yml / tasks/ / group_vars/, ...). Don't force one schema on
				-- every *.yml: that made all keys "Property X is not allowed" in non-matching files.
				schemaStore = { enable = true, url = 'https://www.schemastore.org/api/json/catalog.json' },
				validate = true,
				completion = true,
				hover = true,
			},
		},
	},
	lua_ls = {
		settings = {
			Lua = {
				completion = { callSnippet = 'Replace' },
				-- diagnostics = { disable = { 'missing-fields' } },
			},
		},
	},
}

-- Servers that are installed but started elsewhere, so mason-lspconfig must not auto-enable them
local manual_servers = { 'jdtls' }

-- Extra tools (formatters, linters, servers) for mason to install
local tools = {
	'stylua',
	'tailwindcss-language-server',
	'eslint-lsp',
	'yaml-language-server',
	'yamlfmt',
	'pyright',
	'black',
	'gopls',
	'goimports',
	'prettierd',
	-- 'google-java-format',
	'palantir-java-format',
	'clang-format',
	'shfmt', -- sh / bash formatter (conform.lua)
}

-- Buffer-local keymaps and features when an LSP attaches
local function on_attach(event)
	local builtin = require('telescope.builtin')
	local map = function(keys, func, desc, mode)
		vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
	end

	map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
	map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
	map('grr', builtin.lsp_references, '[G]oto [R]eferences')
	map('gri', builtin.lsp_implementations, '[G]oto [I]mplementation')
	map('grd', builtin.lsp_definitions, '[G]oto [D]efinition')
	map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
	map('gO', builtin.lsp_document_symbols, 'Open Document Symbols')
	map('gW', builtin.lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')
	map('grt', builtin.lsp_type_definitions, '[G]oto [T]ype Definition')

	local client = vim.lsp.get_client_by_id(event.data.client_id)
	if not client then
		return
	end

	-- Highlight references of the word under the cursor
	if client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
		local group = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
		vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.document_highlight,
		})
		vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.clear_references,
		})
		vim.api.nvim_create_autocmd('LspDetach', {
			group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
			callback = function(event2)
				vim.lsp.buf.clear_references()
				vim.api.nvim_clear_autocmds({ group = 'kickstart-lsp-highlight', buffer = event2.buf })
			end,
		})
	end

	-- Toggle inlay hints
	if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
		map('<leader>th', function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
		end, '[T]oggle Inlay [H]ints')
	end
end

local function setup_diagnostics()
	local sev = vim.diagnostic.severity
	vim.diagnostic.config({
		severity_sort = true,
		float = { border = 'rounded', source = 'if_many' },
		underline = { severity = sev.ERROR },
		signs = vim.g.have_nerd_font and {
			text = {
				[sev.ERROR] = '󰅚 ',
				[sev.WARN] = '󰀪 ',
				[sev.INFO] = '󰋽 ',
				[sev.HINT] = '󰌶 ',
			},
		} or {},
		virtual_text = {
			source = 'if_many',
			spacing = 2,
			format = function(diagnostic)
				return diagnostic.message
			end,
		},
	})
end

return {
	-- Lua LSP for Neovim config / runtime / plugins
	{
		'folke/lazydev.nvim',
		ft = 'lua',
		opts = {
			library = {
				{ path = '${3rd}/luv/library', words = { 'vim%.uv' } },
			},
		},
	},

	-- Java (configured in ftplugin/java.lua)
	{ 'mfussenegger/nvim-jdtls' },

	{
		'neovim/nvim-lspconfig',
		dependencies = {
			{ 'mason-org/mason.nvim', opts = {} },
			'mason-org/mason-lspconfig.nvim',
			'WhoIsSethDaniel/mason-tool-installer.nvim',
			{ 'j-hui/fidget.nvim', opts = {} },
			'saghen/blink.cmp',
		},
		config = function()
			vim.api.nvim_create_autocmd('LspAttach', {
				group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
				callback = on_attach,
			})

			setup_diagnostics()

			-- blink.cmp capabilities for every server (including ones not in `servers`, e.g. eslint)
			vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })

			-- Per-server overrides, merged on top of nvim-lspconfig's defaults
			for name, server in pairs(servers) do
				vim.lsp.config(name, server)
			end

			local ensure_installed = vim.tbl_keys(servers)
			vim.list_extend(ensure_installed, tools)
			require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

			-- Calls vim.lsp.enable() for every installed server except `manual_servers`
			require('mason-lspconfig').setup({
				ensure_installed = {}, -- installs handled by mason-tool-installer
				automatic_enable = { exclude = manual_servers },
			})
		end,
	},
}
