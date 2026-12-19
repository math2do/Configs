return {
	{
		'qvalentin/helm-ls.nvim',
		ft = 'helm',
		opts = {
			-- Don't replace {{ .Values.x }} with its evaluated value by default; toggle with <leader>tv
			conceal_templates = { enabled = false },
		},
		config = function(_, opts)
			local helm_ls = require('helm-ls')
			helm_ls.setup(opts)

			-- helm-ls.nvim has no toggle: re-run setup with the flag flipped (it rebuilds its autocmds)
			local function toggle_values_preview()
				local enabled = not helm_ls.config.conceal_templates.enabled
				helm_ls.setup({ conceal_templates = { enabled = enabled } })
				if enabled then
					require('helm-ls.conceal').update_conceal_templates()
				else
					local ns = vim.api.nvim_create_namespace('helm-ls-conceal')
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
					end
				end
				vim.notify('Helm values preview ' .. (enabled and 'on' or 'off'))
			end

			local function map(buf)
				vim.keymap.set(
					'n',
					'<leader>tv',
					toggle_values_preview,
					{ buffer = buf, desc = '[T]oggle helm [v]alues preview' }
				)
			end

			vim.api.nvim_create_autocmd('FileType', {
				group = vim.api.nvim_create_augroup('helm-ls-keymaps', { clear = true }),
				pattern = 'helm',
				callback = function(args)
					map(args.buf)
				end,
			})
			-- The buffer that triggered lazy-loading already fired FileType
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.bo[buf].filetype == 'helm' then
					map(buf)
				end
			end
		end,
	},
}
