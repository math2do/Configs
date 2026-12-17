-- [[ Options ]]  See `:help option-list`
local o, opt = vim.o, vim.opt

-- Sync clipboard with the OS (scheduled to avoid slowing startup)
vim.schedule(function()
	o.clipboard = 'unnamedplus'
end)

-- UI
o.number = true
o.relativenumber = true
o.numberwidth = 2
o.signcolumn = 'yes'
o.cursorline = false
o.showmode = false -- shown by the statusline instead
o.showtabline = 0
o.cmdheight = 1
o.pumheight = 10
o.conceallevel = 0 -- so `` is visible in markdown
o.list = false
o.termguicolors = true
o.mouse = 'a'
o.confirm = true -- ask to save instead of failing on :q

-- Wrapping / scrolling
o.wrap = false
o.linebreak = true
o.breakindent = true
o.scrolloff = 4
o.sidescrolloff = 8
o.whichwrap = 'bs<>[]hl'

-- Indentation
o.autoindent = true
o.smartindent = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.backspace = 'indent,eol,start'

-- Search
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true
o.inccommand = 'split'

-- Splits
o.splitright = true
o.splitbelow = true

-- Files
o.undofile = true
o.swapfile = false
o.backup = false
o.writebackup = false
o.fileencoding = 'utf-8'
o.fileformat = 'unix'
opt.fixendofline = false
opt.endofline = false

-- Timing
o.updatetime = 250
o.timeoutlen = 300
o.ttimeoutlen = 0

-- Completion / misc
o.completeopt = 'menuone,noselect'
opt.shortmess:append('c')
opt.iskeyword:append('-') -- treat hyphenated words as one word
opt.formatoptions:remove({ 'c', 'r', 'o' }) -- don't auto-insert comment leaders
opt.runtimepath:remove('/usr/share/vim/vimfiles') -- keep Vim plugins out of Neovim
