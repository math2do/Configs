# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A personal dotfiles repository managed with [GNU Stow](https://www.gnu.org/software/stow/). Files mirror the structure expected under `$HOME`, so `stow .` from the repo root symlinks everything into place.

New machine (incl. WSL Ubuntu): `SETUP.md` (ansible-linux-mint playbook + this repo; stow-ignored). Keep it in sync when
setup steps, required tools or the Ansible roles change.

## Applying changes

```bash
# Sync from remote and re-stow (handles stash/pop automatically)
./bin/sync-dotfiles.sh

# Re-stow manually after local edits
stow .
```

## Architecture

### Neovim (`.config/nvim/`)

Based on [Kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim). `init.lua` is a small entry point that sets leader/`have_nerd_font` and requires the modules below:

- `lua/config/` — core editor setup: `options.lua`, `keymaps.lua`, `autocmds.lua`, `lazy.lua` (lazy.nvim bootstrap + plugin spec imports; enable/disable kickstart plugins here).
- `lua/plugins/` — core plugin specs, one concern per file: `lsp.lua` (servers table + mason tools), `conform.lua` (formatters), `completion.lua` (blink.cmp), `telescope.lua`, `treesitter.lua`, `colorscheme.lua`, `which-key.lua`, `editor.lua` (guess-indent, gitsigns signs, todo-comments, mini).

- `lua/kickstart/plugins/` — upstream Kickstart plugins (autopairs, debug, gitsigns, indent_line, lint, neo-tree). Treat as near-upstream; prefer editing `custom/` instead.
- `lua/custom/plugins/` — local additions. Each file is self-contained and loaded automatically by lazy.nvim. Add new plugins here.
- `ftplugin/java.lua` — jdtls (Lombok) + Java DAP/test bundles; Java is formatted by palantir-java-format via `conform.lua`.

Key plugins in `custom/`: `git.lua` (diffview + neogit + git-worktree with Telescope extension), `textobjects.lua` (nvim-treesitter-textobjects, `main` branch: moves + swap; its selections are mini.ai custom objects in `editor.lua`), `flash.lua` (owns `s`/`S`; mini.surround moved to `gs*` in `editor.lua`), `coc.lua` (IntelliSense), `copilot.lua` (GitHub Copilot), `kulala.lua` (REST client), `helm-ls.lua` (Helm LSP), `toggleterm.lua` (terminal + lazygit), `sql.lua` (nvim-dbee SQL client + cmp-dbee via blink.compat; connections in
`.config/nvim/dbee/connections.json` with secrets only as ``{{ env `VAR` }}`` templates), `noice.lua`, `lualine.lua`.

nvim-treesitter is on the **`main` branch** (rewrite): `setup()` only takes `install_dir`; old options (`highlight`,
`ensure_installed`, `auto_install`, `indent`) are silently ignored. `lua/plugins/treesitter.lua` installs the `parsers`
list via `require('nvim-treesitter').install()` and a `FileType` autocmd calls `vim.treesitter.start()`, installing
missing parsers on demand (only starting treesitter when a `highlights` query exists, else regex syntax stays); it also sets treesitter `foldexpr` per window (skipping diff windows). Fold defaults
(`foldlevel=99`, `foldtext=''`) are in `options.lua`. Treesitter indent is not enabled.

### ZSH (`zsh/`)

Modular — `aliases.zsh`, `exports.zsh`, `functions.zsh`, `scripts.zsh`. `zsh/` is stow-ignored; `~/.zshrc` (not in repo) sources `~/Configs/zsh/*.zsh` directly. Define functions/widgets in `functions.zsh`; put `bindkey`s in `scripts.zsh` after `set -o vi`.

`exports.zsh` sets paths for Go, Mason (Neovim LSP installer), Python virtualenv, and MANPAGER.

### TMUX (`.tmux.conf`)

Uses catppuccin theme, tmux-yank, and vim-tmux-navigator. The navigator is paired with `nvim-tmux-navigator.lua` so `<C-h/j/k/l>` moves across both pane types seamlessly.

### Sesh (`.config/sesh/`)

`sesh.toml` (named sessions, `~/Projects/**` wildcard opening nvim, preview) and `picker.sh` (fzf picker shared by tmux
`prefix T` and zsh `Alt-s` / `s`). tmux also binds `prefix L` (`sesh last`), `prefix 9` (`sesh connect --root`) and sets
`detach-on-destroy off`. Documented in the root `README.md`. Validate with `sesh list -c` (`strict_mode` is on).

## Working conventions (do these without being asked)

### Adding / changing Neovim plugins

- Put new plugins in `lua/custom/plugins/`. Group related plugins in one file by concern (e.g. `git.lua` holds
  diffview + neogit); a file may return a list of specs.
- Prefer lazy-loading via `cmd`, `keys`, `event` or `ft`. Declare required dependencies explicitly.
- When a plugin integrates with ones already installed (Telescope, diffview, etc.), enable the integration.

### Keymaps

- **Suggest keymaps first; only add them after the user approves** (unless they explicitly ask to add them).
- Before suggesting, check for conflicts: `rg "<leader>x" .config/nvim` across `lua/` and `ftplugin/`, including
  buffer-local maps (gitsigns, LSP) and the which-key groups in `lua/plugins/which-key.lua`.
- Put plugin keymaps in the lazy spec's `keys = {}` (doubles as a lazy-load trigger).
- Keep the `<leader>` group convention (`g` git, `s` search, `t` toggle, `x` close, `d` debug, `R` REST, `D` database) and the
  `desc` style with the mnemonic letter in brackets, e.g. `'git [l]og'`.
- Don't change existing keymaps (e.g. `<leader>gg` = Lazygit) unless asked.

### Docs: always update `.config/nvim/README.md`

With every plugin / keymap / command change, update all relevant parts:

- The feature section (file path, how it loads, keymap table `Keys | Mode | Action`, command table, in-buffer keys).
- The plugin table under **Plugins** (Core / Kickstart extras / Custom).
- **Useful commands** table for new user-facing commands.
- **Which-key groups** table when a group's contents change.

Also keep this `CLAUDE.md` in sync when the architecture or key plugin list changes.

Non-Neovim changes (tmux, zsh, sesh, …) are documented in the root `README.md`.

### Lua style

- Tabs for indentation, single quotes (stylua).
- No globals: use `local function` / `local` (avoid `lowercase-global` diagnostics).

### Verify after changes

Run headless checks from `.config/nvim/`:

```bash
nvim --headless "+Lazy! install" +qa                 # installs new plugins, surfaces errors
nvim --headless "+<Command>" "+lua print(package.loaded['<mod>'] and 'ok' or 'fail')" +qa
# list <leader>g maps to confirm keymaps registered / no clashes
nvim --headless "+lua for _,k in ipairs(vim.api.nvim_get_keymap('n')) do if k.lhs:match('^ g') then print(k.lhs, k.desc) end end" +qa
```

### Git

- Only commit when asked; after finishing a change, offer to commit.
- Message style: `nvim: <summary>` (or `zsh:`, `tmux:` …) plus a short bullet body.
- `.config/nvim/lazy-lock.json` is gitignored. Never push unless asked.

### Responses

Be concise: summarize what changed per file, show keymap suggestions as a table, and note any conflicts or caveats.

## Known issues / TODO

- nvim-dbee uses `BufModifiedSet` (removed in Neovim 0.13); `sql.lua` shims it to `OptionSet`/`modified`. Drop the shim when upstream fixes it.
- nvim-dbee: only Postgres configured; Oracle/MongoDB/Redis connections and the `sqls` LSP are TODO.
- `resurrect` plugin is commented out — may be re-enabled for session restoration.
