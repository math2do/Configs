-- [[ Keymaps ]]  Plugin-specific keymaps live with their plugin spec.
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Move lines up and down
map('n', '<A-j>', ':m .+1<CR>==', opts)
map('n', '<A-k>', ':m .-2<CR>==', opts)
map('v', '<A-j>', ':m \'>+1<CR>gv=gv', opts)
map('v', '<A-k>', ':m \'<-2<CR>gv=gv', opts)
map('i', '<A-j>', '<Esc>:m .+1<CR>==gi', opts)
map('i', '<A-k>', '<Esc>:m .-2<CR>==gi', opts)

-- Save / quit
map('n', '<C-s>', '<cmd> w <CR>', opts)
map('n', '<C-q>', '<cmd> wq <CR>', opts)

-- Delete single character without copying into register
map('n', 'x', '"_x', opts)

-- Scroll / search and keep cursor centered
map('n', '<C-d>', '<C-d>zz', opts)
map('n', '<C-u>', '<C-u>zz', opts)
map('n', 'n', 'nzzzv', opts)
map('n', 'N', 'Nzzzv', opts)

-- <Esc> (normal mode): clear search highlight + multicursors (Neovim 0.13+; `gQ` restores them).
-- Replaces the default <C-l> clear, since <C-l> is taken by tmux/split navigation.
map(
	'n',
	'<Esc>',
	'<Cmd>nohlsearch<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)<CR>',
	{ desc = 'Clear search highlight and multicursors' }
)

-- Buffers
map('n', '<Tab>', ':bnext<CR>', opts)
map('n', '<S-Tab>', ':bprevious<CR>', opts)
map('n', '<leader>xb', ':bdelete!<CR>', opts) -- close buffer
map('n', '<leader>nb', '<cmd> enew <CR>', opts) -- new buffer

-- Windows (split navigation is handled by vim-tmux-navigator)
map('n', '<leader>v', '<C-w>v', opts) -- split vertically
map('n', '<leader>h', '<C-w>s', opts) -- split horizontally
map('n', '<leader>se', '<C-w>=', opts) -- equalize splits
map('n', '<leader>xw', ':close<CR>', opts) -- close split

-- Tabs
map('n', '<leader>to', ':tabnew<CR>', opts)
map('n', '<leader>tx', ':tabclose<CR>', opts)
map('n', '<leader>tn', ':tabn<CR>', opts)
map('n', '<leader>tp', ':tabp<CR>', opts)

-- Toggle line wrapping
map('n', '<leader>lw', '<cmd>set wrap!<CR>', opts)

-- Stay in visual mode when indenting
map('v', '<', '<gv', opts)
map('v', '>', '>gv', opts)

-- Keep last yank when pasting over a selection
map('v', 'p', '"_dP', opts)

-- Diagnostics
map('n', ']d', function()
	vim.diagnostic.jump({ count = 1 })
end, { desc = 'Go to next diagnostic' })
map('n', '[d', function()
	vim.diagnostic.jump({ count = -1 })
end, { desc = 'Go to previous diagnostic' })
map('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Disable arrow keys in normal mode
map('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
map('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
map('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
map('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')
