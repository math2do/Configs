-- Neovim config entry point (based on kickstart.nvim)
--
--   lua/config/    core editor settings (options, keymaps, autocmds, lazy bootstrap)
--   lua/plugins/   core plugin specs (formerly inlined in this file)
--   lua/kickstart/ near-upstream kickstart plugins
--   lua/custom/    personal plugin additions

-- Leader must be set before plugins are loaded
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.lazy')

-- vim: ts=2 sts=2 sw=2 et
