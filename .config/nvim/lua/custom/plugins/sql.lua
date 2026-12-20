-- SQL client: nvim-dbee (Go backend with built-in drivers, no psql/sqlplus needed)
--
-- Connections (see README "Database (nvim-dbee)"):
--   * ~/.config/nvim/dbee/connections.json  - versioned, secrets via {{ env `VAR` }} templates
--   * stdpath('state')/dbee/persistence.json - ad-hoc connections added from the UI (not in git)
--   * $DBEE_CONNECTIONS                     - optional JSON list from the environment
-- Completion: cmp-dbee (nvim-cmp source) through blink.compat, in sql buffers only.

-- Run `query` on the current connection and show the result.
-- If the dbee UI is closed, results go to a bottom split instead of taking over the tab.
local result_win
local function run(query)
	local dbee = require('dbee')
	local api = dbee.api
	query = vim.trim(query or '')
	if query == '' then
		vim.notify('dbee: nothing to run', vim.log.levels.WARN)
		return
	end
	local conn = api.core.get_current_connection()
	if not conn then
		vim.notify('dbee: no connection selected (<leader>Dc)', vim.log.levels.WARN)
		return
	end
	local call = api.core.connection_execute(conn.id, query)
	api.ui.result_set_call(call)
	if dbee.is_open() then
		return
	end
	if not (result_win and vim.api.nvim_win_is_valid(result_win)) then
		local cur = vim.api.nvim_get_current_win()
		vim.cmd('botright 15split')
		result_win = vim.api.nvim_get_current_win()
		vim.api.nvim_set_current_win(cur)
	end
	api.ui.result_show(result_win)
end

-- Statement under the cursor = current paragraph (lines between blank lines)
local function run_statement()
	local cur, last = vim.fn.line('.'), vim.fn.line('$')
	local is_blank = function(l)
		return vim.fn.getline(l):match('^%s*$') ~= nil
	end
	if is_blank(cur) then
		vim.notify('dbee: cursor is on a blank line', vim.log.levels.WARN)
		return
	end
	local s, e = cur, cur
	while s > 1 and not is_blank(s - 1) do
		s = s - 1
	end
	while e < last and not is_blank(e + 1) do
		e = e + 1
	end
	run(table.concat(vim.api.nvim_buf_get_lines(0, s - 1, e, false), '\n'))
end

local function run_selection()
	local lines = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })
	vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'n', false)
	run(table.concat(lines, '\n'))
end

local function run_file()
	run(table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n'))
end

-- Pick the active connection from all sources
local function pick_connection()
	local api = require('dbee').api
	local items = {}
	for _, source in ipairs(api.core.get_sources()) do
		for _, conn in ipairs(api.core.source_get_connections(source:name())) do
			table.insert(items, conn)
		end
	end
	if #items == 0 then
		vim.notify('dbee: no connections configured', vim.log.levels.WARN)
		return
	end
	vim.ui.select(items, {
		prompt = 'Database connection',
		format_item = function(c)
			return string.format('%s (%s)', c.name, c.type)
		end,
	}, function(conn)
		if conn then
			api.core.set_current_connection(conn.id)
			vim.notify('dbee: using ' .. conn.name)
		end
	end)
end

-- Export the current result to a file
local function export_result()
	vim.ui.select({ 'csv', 'json' }, { prompt = 'Export format' }, function(format)
		if not format then
			return
		end
		vim.ui.input(
			{ prompt = 'Save to: ', default = vim.fn.getcwd() .. '/result.' .. format, completion = 'file' },
			function(path)
				if path and path ~= '' then
					require('dbee').store(format, 'file', { extra_arg = vim.fn.expand(path) })
					vim.notify('dbee: saved ' .. path)
				end
			end
		)
	end)
end

return {
	{
		'kndndrj/nvim-dbee',
		cmd = 'Dbee',
		dependencies = { 'MunifTanjim/nui.nvim' },
		build = function()
			-- downloads a prebuilt backend binary, falls back to building with Go
			require('dbee').install()
		end,
		keys = {
			{
				'<leader>Du',
				function()
					require('dbee').toggle()
				end,
				desc = 'DB: toggle [u]i',
			},
			{ '<leader>Dr', run_statement, desc = 'DB: [r]un statement under cursor' },
			{ '<leader>Dr', run_selection, mode = 'v', desc = 'DB: [r]un selection' },
			{ '<leader>DR', run_file, desc = 'DB: [R]un whole file' },
			{ '<leader>Dc', pick_connection, desc = 'DB: pick [c]onnection' },
			{ '<leader>De', export_result, desc = 'DB: [e]xport result' },
		},
		config = function()
			-- Neovim 0.13 removed the BufModifiedSet event (dbee uses it for the "modified" dot in the
			-- drawer), so :Dbee errors with "Invalid 'event': 'BufModifiedSet'". Translate it to the
			-- replacement, OptionSet for 'modified'. Only active when the event is missing; remove once
			-- nvim-dbee is fixed upstream. Must stay a tail call: dbee identifies the caller via
			-- debug.getinfo(2) to register each autocmd only once.
			if vim.fn.exists('##BufModifiedSet') == 0 then
				local utils = require('dbee.utils')
				local create = utils.create_singleton_autocmd
				utils.create_singleton_autocmd = function(events, opts)
					if vim.list_contains(events, 'BufModifiedSet') then
						events = vim.tbl_map(function(e)
							return e == 'BufModifiedSet' and 'OptionSet' or e
						end, events)
						local callback = opts.callback
						opts.callback = function(args)
							if args.match == 'modified' then
								return callback(args)
							end
						end
					end
					return create(events, opts)
				end
			end

			local sources = require('dbee.sources')
			require('dbee').setup({
				sources = {
					sources.FileSource:new(vim.fn.stdpath('config') .. '/dbee/connections.json'),
					sources.FileSource:new(vim.fn.stdpath('state') .. '/dbee/persistence.json'),
					sources.EnvSource:new('DBEE_CONNECTIONS'),
				},
			})
		end,
	},

	-- SQL completion from the live database schema (tables, columns, aliases, CTEs)
	{
		'MattiasMTS/cmp-dbee',
		ft = 'sql',
		dependencies = {
			'kndndrj/nvim-dbee',
			{ 'saghen/blink.compat', version = '2.*', lazy = true, opts = {} },
		},
		opts = {},
	},
	{
		'saghen/blink.cmp',
		opts = function(_, opts)
			opts.sources.providers = opts.sources.providers or {}
			opts.sources.providers.dbee = { name = 'cmp-dbee', module = 'blink.compat.source' }
			opts.sources.per_filetype = opts.sources.per_filetype or {}
			opts.sources.per_filetype.sql = { 'dbee', 'lsp', 'path', 'snippets', 'buffer' }
		end,
	},
}
