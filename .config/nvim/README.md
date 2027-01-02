# Neovim Config Guide

A reference for this Neovim setup: how it's organized, which plugins it loads, every custom shortcut, and useful commands.

> **Leader key:** `<Space>` (written as `<leader>` below). Press `<Space>` and wait: **which-key** shows what comes next.
> **Find any keymap live:** `<leader>sk` (Telescope keymap search).
> **Requires:** Neovim 0.11+ (currently running 0.12), a Nerd Font, `git`, `make`, `unzip`, `rg`, `node`/`npm`,
> and Java 25+ for jdtls (via SDKMAN: `sdk default java 25.0.5.1+2-tem`).

---

## Table of contents

1. [How the config is organized](#how-the-config-is-organized)
2. [Editor options](#editor-options)
3. [Key shortcuts](#key-shortcuts)
   - [General editing](#general-editing)
   - [TODO comments](#todo-comments)
   - [Multiple cursors](#multiple-cursors)
   - [Buffers, windows and tabs](#buffers-windows-and-tabs)
   - [Search with Telescope](#search-with-telescope)
   - [LSP (code intelligence)](#lsp-code-intelligence)
   - [Diagnostics](#diagnostics)
   - [Completion and Copilot](#completion-and-copilot)
   - [Text objects, surround and comments](#text-objects-surround-and-comments)
   - [Treesitter text objects](#treesitter-text-objects)
   - [Flash (jump)](#flash-jump)
   - [Git](#git)
   - [File explorer (Neo-tree)](#file-explorer-neo-tree)
   - [Terminal and Lazygit](#terminal-and-lazygit)
   - [Neogit](#neogit)
   - [Diffview](#diffview)
   - [Git worktrees](#git-worktrees)
   - [Debugging (DAP)](#debugging-dap)
   - [REST client (Kulala)](#rest-client-kulala)
   - [Java only](#java-only)
   - [Helm only](#helm-only)
   - [Database (nvim-dbee)](#database-nvim-dbee)
   - [Tmux navigation](#tmux-navigation)
   - [Folding](#folding)
   - [Which-key groups](#which-key-groups)
4. [Plugins](#plugins)
5. [Language support](#language-support)
6. [Useful commands](#useful-commands)
7. [Customizing](#customizing)
8. [Known quirks](#known-quirks)

---

## How the config is organized

```text
~/.config/nvim/
├── init.lua                  # Entry point: sets leader + have_nerd_font, then requires config.*
├── ftplugin/
│   └── java.lua              # Java: jdtls (LSP) + Lombok + debug/test bundles
└── lua/
    ├── config/               # Core editor setup (no plugins)
    │   ├── options.lua       # vim.o / vim.opt settings
    │   ├── keymaps.lua       # General keymaps
    │   ├── autocmds.lua      # Autocommands (yank highlight)
    │   └── lazy.lua          # lazy.nvim bootstrap + which plugin dirs/files are loaded
    ├── plugins/              # Core plugins, one concern per file (auto-imported)
    │   ├── colorscheme.lua   # tokyonight + transparency / highlight tweaks
    │   ├── completion.lua    # blink.cmp + LuaSnip
    │   ├── conform.lua       # Formatters (on save + <leader>f)
    │   ├── editor.lua        # guess-indent, gitsigns signs, todo-comments, mini.nvim
    │   ├── lsp.lua           # LSP servers table, Mason tools, LspAttach keymaps, diagnostics
    │   ├── telescope.lua     # Fuzzy finder + <leader>s* keymaps
    │   ├── treesitter.lua    # Parsers / highlighting (main branch)
    │   └── which-key.lua     # Key hint popup + group labels
    ├── kickstart/plugins/    # Near-upstream Kickstart plugins (toggled in config/lazy.lua)
    │   ├── autopairs.lua
    │   ├── debug.lua         # nvim-dap (Go + Java)
    │   ├── gitsigns.lua      # Git hunk keymaps
    │   ├── indent_line.lua   # (disabled)
    │   ├── lint.lua          # nvim-lint (markdownlint)
    │   └── neo-tree.lua      # File explorer
    ├── custom/plugins/       # Personal additions (auto-imported)
    │   ├── alpha.lua         # Start screen
    │   ├── coc.lua           # coc.nvim
    │   ├── comment.lua       # ts-comments (JS/TS/HTML)
    │   ├── copilot.lua       # GitHub Copilot
    │   ├── frontend.lua      # Auto-close/rename HTML/JSX tags
    │   ├── helm-ls.lua       # Helm filetype support
    │   ├── kulala.lua        # REST/HTTP client
    │   ├── lualine.lua       # Statusline
    │   ├── markdown.lua      # render-markdown
    │   ├── noice.lua         # Fancy cmdline/messages UI
    │   ├── nvim-tmux-navigator.lua
    │   ├── papercolor.lua    # (empty / disabled theme)
    │   ├── toggleterm.lua    # Floating terminal + lazygit
    │   └── init.lua          # (empty placeholder)
    └── health.lua            # Extra checks for :checkhealth (version, git/make/unzip/rg)
```

**Load order:** `init.lua` → `config/options` → `config/keymaps` → `config/autocmds` → `config/lazy`, which loads
`lua/plugins/*`, then the enabled `kickstart.plugins.*`, then `lua/custom/plugins/*`.

- **Plugin manager:** [lazy.nvim](https://github.com/folke/lazy.nvim). It installs itself on first launch. Versions are pinned in `lazy-lock.json`.
- **Managed via GNU Stow:** this directory lives in `~/Configs/.config/nvim` and is symlinked to `~/.config/nvim`.
- **Style:** Lua is formatted with `stylua --quote-style ForceSingle` (tabs), which also runs on save.

---

## Editor options

All in `lua/config/options.lua`.

| Setting | Value | Meaning |
| --- | --- | --- |
| Line numbers | `number` + `relativenumber`, `numberwidth=2` | Absolute number on current line, relative elsewhere |
| Indentation | 2 spaces (`expandtab`, `shiftwidth/tabstop/softtabstop=2`) | Tabs become spaces; `guess-indent` adapts per file |
| Wrapping | `wrap=false`, `linebreak`, `breakindent` | Long lines scroll horizontally (toggle with `<leader>lw`) |
| Clipboard | `unnamedplus` | Yank/paste uses the system clipboard |
| Search | `ignorecase` + `smartcase`, `hlsearch`, `incsearch`, `inccommand=split` | Case-insensitive unless a capital is typed; live `:s` preview |
| Undo | `undofile=true` | Undo history survives closing the file |
| Swap/backup | `swapfile`, `backup`, `writebackup` all off | No `.swp` or backup files |
| Scrolling | `scrolloff=4`, `sidescrolloff=8` | Keeps context around the cursor |
| `whichwrap` | `bs<>[]hl` | `h`/`l`/arrows/backspace move across line boundaries |
| Splits | `splitright`, `splitbelow` | New splits open right / below |
| Folding | Treesitter `foldexpr` (per window), `foldlevel(start)=99`, `foldtext=''`, `fillchars fold:' '`, `foldcolumn=0` | Files open unfolded; closed folds show their highlighted first line. See [Folding](#folding) |
| Timeouts | `timeoutlen=300`, `ttimeoutlen=0`, `updatetime=250` | Faster key sequences and CursorHold |
| UI | `signcolumn=yes`, `showmode=false`, `showtabline=0`, `pumheight=10`, `cursorline=false` | Statusline (lualine) shows the mode and the macro being recorded; tab line hidden |
| Mouse | `a` | Handy for resizing splits |
| `confirm` | on | `:q` on unsaved changes asks instead of failing |
| Keywords | `iskeyword += -` | `foo-bar` counts as one word for `w`, `*`, etc. |
| Comments | `formatoptions -= cro` | No auto comment leader on new lines |
| Files | `fileformat=unix`, `fileencoding=utf-8`, `fixendofline=false` | Saved without forcing a trailing newline |
| Completion | `completeopt=menuone,noselect`, `shortmess += c` | |
| Theme | `tokyonight-night`, transparent background | Comments / line numbers use `#737aa2`; Telescope & Neo-tree transparent |

**Autocommands** (`lua/config/autocmds.lua`): yanked text is briefly highlighted.

---

## Key shortcuts

Mode legend: **n** = normal, **i** = insert, **v** = visual, **t** = terminal, **o** = operator-pending.

### General editing

`lua/config/keymaps.lua`

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-s>` | n | Save file |
| `<C-q>` | n | Save **and** quit (`:wq`) |
| `<A-j>` / `<A-k>` | n, i, v | Move line (or selection) down / up |
| `<` / `>` | v | Indent left / right and keep selection |
| `p` | v | Paste over selection **without** overwriting the yank register |
| `x` | n | Delete char without copying it to a register |
| `<C-d>` / `<C-u>` | n | Half-page down / up, cursor centered |
| `n` / `N` | n | Next / previous search match, centered |
| `<Esc>` | n | Clear search highlight **and multicursors** (see [Multiple cursors](#multiple-cursors)) |
| `<leader>lw` | n | Toggle line wrap |
| `<leader>f` | n, v, o | Format buffer / selection (conform.nvim) |
| Arrow keys | n | **Disabled** (prints "Use h/j/k/l to move!!") |

Formatting also runs automatically **on save** (see [Language support](#language-support)).

### TODO comments

**todo-comments.nvim** (`lua/plugins/editor.lua`) highlights keywords in comments. Write the keyword in capitals followed by a
colon, e.g. `-- TODO: handle timeout`; indented lines right below continue the note.

| Keyword | Aliases | Colour |
| --- | --- | --- |
| `FIX` | `FIXME`, `BUG`, `FIXIT`, `ISSUE` | error (red) |
| `TODO` | — | info (blue) |
| `HACK` | — | warning |
| `WARN` | `WARNING`, `XXX` | warning |
| `PERF` | `OPTIM`, `PERFORMANCE`, `OPTIMIZE` | default |
| `NOTE` | `INFO` | hint |
| `TEST` | `TESTING`, `PASSED`, `FAILED` | test (purple) |

| Keys | Mode | Action |
| --- | --- | --- |
| `]t` / `[t` | n | Next / previous keyword comment in the file (replaces Neovim's default `:tnext`/`:tprevious` ctags jumps) |
| `<leader>st` | n | Search keyword comments in the project with Telescope |

Also `:TodoQuickFix` / `:TodoLocList`. Add keywords via `opts.keywords` (merged with the defaults).

### Multiple cursors

Built into Neovim 0.13 (`:h multicursor`); no plugin. Neovim's default clear key `<C-l>` is taken by tmux/split navigation,
so **`<Esc>`** (normal mode) clears cursors instead.

| Keys | Mode | Action |
| --- | --- | --- |
| `Q` | n | Toggle a cursor at the current position |
| `Q` | v | A cursor on each selected line |
| `<C-LeftMouse>` | n | Toggle a cursor at the click |
| `zq{motion}` | n, v | Cursors at every target of a motion: `zq*` each match of the word, `zqw` each word, `vipzqj` each line of a paragraph |
| `q=` | n | Toggle follow mode (motions like `w`, `fx` move every cursor) |
| `<Esc>` | n | Clear all cursors (also clears search highlight). In insert mode press it twice: leave insert, then clear |
| `gQ` | n | Restore the last cursors |
| `g<C-a>` | n | Insert 1, 2, 3, … at the cursors |

Normal commands, insert-mode typing and macros apply at every cursor; `u` undoes all of them at once.

### Buffers, windows and tabs

| Keys | Mode | Action |
| --- | --- | --- |
| `<Tab>` / `<S-Tab>` | n | Next / previous buffer |
| `<leader><leader>` | n | Fuzzy-pick an open buffer |
| `<leader>nb` | n | New empty buffer |
| `<leader>xb` | n | Close (force-delete) current buffer |
| `<leader>v` | n | Split vertically |
| `<leader>h` | n | Split horizontally |
| `<leader>se` | n | Make all splits equal size |
| `<leader>xw` | n | Close current split |
| `<C-h/j/k/l>` | n | Move to split left/down/up/right (also crosses into tmux panes) |
| `<leader>to` | n | New tab |
| `<leader>tx` | n | Close tab |
| `<leader>tn` / `<leader>tp` | n | Next / previous tab |

> The tab line is hidden (`showtabline=0`), so you won't see tabs unless you run `:tabs`.

### Search with Telescope

`lua/plugins/telescope.lua`

| Keys | Action |
| --- | --- |
| `<leader>sf` | Find files |
| `<leader>sg` | Live grep across the project |
| `<leader>sw` | Grep the word under the cursor |
| `<leader>s/` | Live grep only in open files |
| `<leader>/` | Fuzzy search in the current buffer |
| `<leader>s.` | Recent files |
| `<leader><leader>` | Open buffers |
| `<leader>sd` | Diagnostics |
| `<leader>sh` | Help tags |
| `<leader>sk` | Keymaps |
| `<leader>ss` | List all Telescope pickers |
| `<leader>sr` | Resume last search |
| `<leader>sn` | Search files in your Neovim config |
| `<leader>st` | Search TODO / FIX / NOTE … comments in the project (`:TodoTelescope`) |

**Inside Telescope:** `<C-/>` (insert) or `?` (normal) shows the picker's own keymaps. `<C-n>`/`<C-p>` move, `<CR>` opens,
`<C-x>`/`<C-v>` open in horizontal/vertical split, `<C-t>` opens in a new tab.

`vim.ui.select` prompts (e.g. code actions) also use a Telescope dropdown (telescope-ui-select).

### LSP (code intelligence)

`lua/plugins/lsp.lua`. These work in any buffer with a language server attached.

| Keys | Mode | Action |
| --- | --- | --- |
| `grd` | n | Go to definition (jump back with `<C-t>` or `<C-o>`) |
| `grD` | n | Go to declaration (e.g. C header) |
| `grr` | n | Find references |
| `gri` | n | Go to implementation |
| `grt` | n | Go to type definition |
| `grn` | n | Rename symbol |
| `gra` | n, x | Code action |
| `gO` | n | Document symbols |
| `gW` | n | Workspace symbols |
| `K` | n | Hover documentation (Neovim default) |
| `<C-s>` | i | Signature help (Neovim default) |
| `<leader>th` | n | Toggle inlay hints (if the server supports them) |

When the cursor rests on a symbol, its other references in the buffer are highlighted.

### Diagnostics

| Keys | Action |
| --- | --- |
| `]d` / `[d` | Next / previous diagnostic |
| `<leader>d` | Show diagnostic under cursor in a float |
| `<leader>q` | Send diagnostics to the location list |
| `<leader>sd` | Search all diagnostics with Telescope |

Diagnostics are sorted by severity, shown as virtual text, and use Nerd Font signs (󰅚 error, 󰀪 warn, 󰋽 info, 󰌶 hint).
Only errors are underlined.

### Completion and Copilot

**blink.cmp** (`lua/plugins/completion.lua`). Sources: LSP, paths, LuaSnip snippets, lazydev (Neovim Lua API). Insert mode:

| Keys | Action |
| --- | --- |
| `<C-space>` | Open menu / toggle docs |
| `<C-n>` / `<C-p>` (or `<Up>`/`<Down>`) | Next / previous item |
| `<C-y>` | Accept (auto-imports and expands snippets) |
| `<C-e>` | Close menu |
| `<C-k>` | Toggle signature help |

**GitHub Copilot** (`lua/custom/plugins/copilot.lua`). Insert mode:

| Keys | Action |
| --- | --- |
| `<Tab>` | Accept full Copilot suggestion (falls back to a normal Tab) |
| `<C-f>` | Accept next word of the suggestion |
| `<M-]>` / `<M-[>` | Next / previous suggestion (copilot.vim default) |
| `<C-]>` | Dismiss suggestion (copilot.vim default) |

Run `:Copilot setup` once to authenticate, and `:Copilot status` to check it.

### Text objects, surround and comments

From **mini.ai** and **mini.surround** (`lua/plugins/editor.lua`):

| Keys | Example meaning |
| --- | --- |
| `va)` | Select **a**round parentheses |
| `ci'` | Change **i**nside single quotes |
| `yinq` | Yank inside **n**ext quote |
| `gsaiw)` | **S**urround **a**dd: wrap inner word in `()` (visual: select, then `gsa)`) |
| `gsd'` | **S**urround **d**elete: remove surrounding `'` |
| `gsr)'` | **S**urround **r**eplace: `()` → `''` |
| `gsf` / `gsF` | **S**urround **f**ind to the right / left |
| `gsh` | **S**urround **h**ighlight |

mini.surround uses the `gs` prefix (not its default `s`) so flash.nvim can use `s`. Add `n` / `l` after the action
(e.g. `gsdn'`) to target the next / last surrounding.

- **nvim-autopairs** closes brackets/quotes as you type.
- **nvim-ts-autotag** auto-closes and renames HTML/JSX tags.
- **Commenting** uses Neovim's built-in `gcc` (line), `gc{motion}`, and `gc` (visual). **ts-comments** picks the right comment style in JSX/TSX.

### Treesitter text objects

Select by syntax node through **mini.ai** (`lua/plugins/editor.lua`, using the queries of **nvim-treesitter-textobjects**),
plus moves and swaps from nvim-treesitter-textobjects itself (`lua/custom/plugins/textobjects.lua`, `main` branch).
Combine the objects with any operator: `d`, `c`, `y`, `v`, `>`, `gc`, `gsa` …

| Object | `a` (around) | `i` (inside) | Example |
| --- | --- | --- | --- |
| `m` | Whole function / method (linewise) | Function body | `vam` select function, `dim` clear body |
| `c` | Whole class / struct (linewise) | Class body | `yac` yank class |
| `i` | Whole conditional (`if` …) | Its block | `dai` delete the if |
| `o` | Whole loop | Loop body | `cio` rewrite the loop body |
| `=` | Assignment | Right-hand side | `ci=` change the value |
| `/` | Comment | Comment text | `da/` delete comment |

mini.ai's built-ins still work alongside: `f` function **call**, `a` argument, `t` tag, brackets, quotes. mini.ai's next / last
variants apply too: `vanm` next function, `dalc` previous class (`n` / `l` after `a`/`i`; that's why loops are `o`, not
`l`). Note: mini.ai owns `an` / `in` / `al` / `il`, so Neovim's built-in `an`/`in` incremental selection is not available;
use flash's `S` to pick an enclosing node instead.

| Keys | Mode | Action |
| --- | --- | --- |
| `]m` / `[m` | n, x, o | Next / previous function start |
| `]M` / `[M` | n, x, o | Next / previous function end |
| `]]` / `[[` | n, x, o | Next / previous class start |
| `][` / `[]` | n, x, o | Next / previous class end |
| `]i` / `[i` | n, x, o | Next / previous conditional |
| `]o` / `[o` | n, x, o | Next / previous loop |
| `]a` / `[a` | n, x, o | Next / previous parameter |
| `<A-l>` / `<A-h>` | n | Swap the parameter under the cursor with the next / previous one |

Moves go into the jumplist (`<C-o>` back). They replace Vim's built-in `]m`/`]]` (brace-based), `]i`/`[i` (keyword
lines) and `]a`/`[a` (argument list). Neovim's own `]]`/`]m` mappings for Go, Python, SQL, Vim, Rust, Ruby and PHP are turned
off (`vim.g.no_<ft>_maps`) so they don't shadow these; Markdown and help keep `]]` heading jumps.
Languages with textobject queries: Go, Lua, Python, Java, JS/TS/TSX, C/C++, Bash, YAML, JSON (not Helm).

### Flash (jump)

`lua/custom/plugins/flash.lua`. Loaded on `VeryLazy` (so char mode is active) or on its keymaps.

How a jump works: type a few characters of the target, then press the label shown next to the match. `<Esc>` cancels.

| Keys | Mode | Action |
| --- | --- | --- |
| `s` | n, x, o | Jump: type 1–2 chars, press the label (`ds` + label deletes to there) |
| `S` | n, x, o | Treesitter select: labels the enclosing nodes (function, call, if…), pick one to select / operate on |
| `r` | o | Remote: act on text elsewhere and come back, e.g. `yr` + label + `iw` yanks that word |
| `R` | o, x | Treesitter search: search, then pick a node around a match (e.g. `yR`) |
| `<C-s>` | c | Toggle flash labels while typing a `/` or `?` search |
| `f` `F` `t` `T` | n, x, o | Char mode: matches highlighted, jumps across lines; labels appear when ambiguous |
| `;` / `,` | n, x, o | Repeat last `f`/`t` forward / backward (pressing `f` again also repeats) |

Normal-mode `r` (replace char) and `R` (replace mode) are unchanged; the old built-in `s` (substitute char) is
replaced — use `cl` instead. `<C-s>` in normal mode is still save.

Label colour (`FlashLabel`) is overridden in `lua/plugins/colorscheme.lua` (tokyonight `on_highlights`): soft blue
background with dark bold text instead of tokyonight's pink + white.

### Git

**Gitsigns** (`lua/kickstart/plugins/gitsigns.lua`). The gutter shows `+` added, `~` changed, `_` deleted.

| Keys | Mode | Action |
| --- | --- | --- |
| `]c` / `[c` | n | Next / previous changed hunk (works in diff mode too) |
| `<leader>gp` | n | Preview hunk |
| `<leader>gs` | n, v | Stage hunk (or selected lines) |
| `<leader>gr` | n, v | Reset hunk (or selected lines) |
| `<leader>gS` | n | Stage whole buffer |
| `<leader>gR` | n | Reset whole buffer |
| `<leader>gu` | n | Toggle-stage hunk (unstages a staged hunk) |
| `<leader>gb` | n | Blame current line (popup) |
| `<leader>gd` | n | Diff against index |
| `<leader>gD` | n | Diff against last commit |
| `<leader>tb` | n | Toggle inline blame for current line |
| `<leader>tD` | n | Preview deleted lines inline |
| `<leader>gg` | n | Open **Lazygit** in a floating terminal (saves file first) |

### File explorer (Neo-tree)

`lua/kickstart/plugins/neo-tree.lua`. The tree opens on the left and is 30 columns wide.

| Keys | Action |
| --- | --- |
| `\` | Open Neo-tree and reveal the current file |
| `\` (inside tree) | Close Neo-tree |
| `?` (inside tree) | Show all Neo-tree keys |

Common keys inside the tree: `<CR>` open, `a` add file (end with `/` for a folder), `d` delete, `r` rename, `c` copy, `m` move,
`H` toggle hidden, `s`/`S` open in vsplit/split. Dotfiles and gitignored files are shown, and git status is enabled.

### Terminal and Lazygit

`lua/custom/plugins/toggleterm.lua`

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-\>` | n, i, v, t | Save current file and toggle a floating terminal |
| `<Esc><Esc>` | t | Leave terminal mode (back to normal mode) |
| `<leader>gg` | n | Toggle Lazygit (floating) |

Lazygit opens in Neovim's current working directory. If the cwd changed since it was last opened (e.g. after switching
worktree with `<leader>gw`), `<leader>gg` restarts it there, so it always shows the current worktree / branch.

### Neogit

`lua/custom/plugins/git.lua`. Magit-style git UI, lazy-loaded on `:Neogit` or its keymaps.
Uses diffview for diffs and Telescope for pickers.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>gn` | n | Open Neogit status |
| `<leader>gN` | n | Open Neogit for the repo of the current file |
| `<leader>gc` | n | Commit popup |
| `<leader>gl` | n | Log popup |
| `<leader>gP` | n | Push popup |
| `<leader>gF` | n | Pull popup |
| `<leader>gB` | n | Branch popup |

| Command | Action |
| --- | --- |
| `:Neogit` | Open the status buffer (tab) |
| `:Neogit kind=split` / `kind=floating` | Open in a split / float |
| `:Neogit cwd=%:p:h` | Open for the repo of the current file |
| `:Neogit commit` / `push` / `pull` / `log` / `branch` | Open a specific popup directly |

Inside the status buffer: `s`/`u` stage/unstage, `S`/`U` stage/unstage all, `x` discard, `<tab>` fold,
`c` commit, `P` push, `p` pull, `f` fetch, `b` branch, `l` log, `m` merge, `r` rebase, `Z` stash, `d` diff (diffview),
`q` close, `?` all keys. In the commit message buffer: `<C-c><C-c>` commit, `<C-c><C-k>` abort.

### Diffview

`lua/custom/plugins/git.lua`. Lazy-loaded on its commands or keymaps.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>gv` | n | Toggle diffview (open working-tree diff / close) |
| `<leader>gh` | n | History of the current file |
| `<leader>gh` | v | History of the selected lines |
| `<leader>gH` | n | History of the whole repo |
| `<leader>gm` | n | Review current branch vs `origin/main` (`origin/main...HEAD`) |

| Command | Action |
| --- | --- |
| `:DiffviewOpen` | Diff working tree against index (all changed files) |
| `:DiffviewOpen HEAD~2` / `:DiffviewOpen main...HEAD` | Diff against a rev / review a branch |
| `:DiffviewFileHistory %` | History of the current file |
| `:DiffviewFileHistory` | History of the whole repo |
| `:DiffviewClose` | Close the diff tab |
| `:DiffviewToggleFiles` | Toggle the file panel |

Inside the view: `<tab>`/`<s-tab>` next/prev file, `-` stage/unstage, `S` stage all, `X` restore file, `g?` help.
In merge conflicts: `[x`/`]x` prev/next conflict, `<leader>co`/`<leader>ct`/`<leader>cb`/`<leader>ca` choose ours/theirs/base/all.

### Git worktrees

`lua/custom/plugins/git.lua` (ThePrimeagen's `git-worktree.nvim`, loaded on `VeryLazy` or its keys) with its Telescope extension.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>gw` | n | List worktrees: `<CR>` switch, `<C-d>` delete, `<C-f>` toggle force for the next delete |
| `<leader>gW` | n | Create a worktree: pick a branch (or type a new name), then the path (empty = branch name) |

Same as:

| Command | Action |
| --- | --- |
| `:Telescope git_worktree git_worktrees` | List worktrees: `<CR>` switch, `<C-d>` delete, `<C-f>` toggle force for the next delete |
| `:Telescope git_worktree create_git_worktree` | Pick a branch (or type a new name), then enter the worktree path (empty = branch name) |

- Switching runs `:cd` to the worktree, so Telescope, Neogit, Neo-tree, Diffview and LSP root detection follow it. The current
  file is reopened in the new worktree if it exists there (`update_on_change`); jumps are cleared.
- Create / switch / delete show a notification.
- Paths are relative to the repo's git root (e.g. `../feat-x` creates a sibling folder) or absolute.
- Works best with a bare clone (`git clone --bare <url>`); with a normal clone, keep worktrees outside the repo (`../name`).

### Debugging (DAP)

`lua/kickstart/plugins/debug.lua`. Supports **Go** (delve via nvim-dap-go) and **Java** (java-debug-adapter + java-test).
The DAP UI opens automatically when a session starts and closes when it ends.

| Keys | Action |
| --- | --- |
| `<F5>` | Start / continue |
| `<F1>` | Step into |
| `<F2>` | Step over |
| `<F3>` | Step out |
| `<F7>` | Toggle DAP UI (see last session output) |
| `<leader>b` | Toggle breakpoint |
| `<leader>B` | Conditional breakpoint (prompts for condition) |
| `<leader>dc` | Java: run/debug test class |
| `<leader>dm` | Java: run/debug nearest test method |

Debug configurations:

- **Go:** *Debug current file*, *Debug package*, plus the nvim-dap-go defaults (e.g. debug test).
- **Java:** *Attach* to `127.0.0.1:5005`, or *Launch* the current file (it prompts for the main class).

### REST client (Kulala)

`lua/custom/plugins/kulala.lua`. Works in `.http` / `.rest` files. Prefix: `<leader>R`.

| Keys | Action |
| --- | --- |
| `<leader>Rs` | Send request under cursor |
| `<leader>Ra` | Send all requests in file |
| `<leader>Rb` | Open scratchpad |

Press `<leader>R` and wait for which-key to see the rest of Kulala's keys.

### Java only

Set up in `ftplugin/java.lua`, which runs when a `.java` file opens:

- Starts **jdtls** with the **Lombok** agent. The project root is the nearest `.git`, `mvnw`, `gradlew`, `pom.xml` or `build.gradle` (falls back to cwd).
  This is the only place jdtls starts: it's excluded from Mason's auto-enable (`manual_servers` in `lua/plugins/lsp.lua`).
  The current jdtls build needs a **Java 25** runtime (installed via SDKMAN; see [quirks](#known-quirks)).
- Loads the debug and test bundles from Mason, so `<leader>dc` / `<leader>dm` and DAP work (hot code replace: auto).
- `<leader>ai` runs a code action (organize imports, generate getters, etc.).
- Formats with **palantir-java-format** on save: 4-space indent, 120 columns (same as the IntelliJ palantir-java-format plugin).
  google-java-format is kept commented out in `conform.lua` / `lsp.lua` as an alternative.

### Helm only

`lua/custom/plugins/helm-ls.lua` (helm-ls.nvim), active in Helm templates (`ft=helm`). The `helm_ls` server provides LSP features.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>tv` | n | Toggle values preview: show `{{ .Values.x }}` as its current value (real code reappears on the cursor line) |
| `%` | n | Jump between matching `{{ if }}` / `{{ else }}` / `{{ end }}` (falls back to normal `%`) |

Values preview is **off by default** (`conceal_templates.enabled = false`). Also on: `indent`/`nindent` hints on the cursor
line and highlighting of the current `if`/`range`/`with` block.

`helm_ls` only attaches to real files (custom `root_dir` in `lua/plugins/lsp.lua`): it crashes on virtual buffers like the
old-revision side of Diffview (`diffview://…`), so those get highlighting but no LSP.

### Database (nvim-dbee)

`lua/custom/plugins/sql.lua`. SQL client with its own Go backend (built-in drivers, no `psql` needed), loaded on `:Dbee` or the
keys below. Completion of schemas, tables, columns, aliases and CTEs in `sql` buffers comes from **cmp-dbee** (through
`blink.compat`) and uses the live connection.

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>Du` | n | Toggle the dbee UI (drawer, editor, results, call log) |
| `<leader>Dr` | n | Run the statement under the cursor (the paragraph between blank lines) |
| `<leader>Dr` | v | Run the selection |
| `<leader>DR` | n | Run the whole file |
| `<leader>Dc` | n | Pick the active connection |
| `<leader>De` | n | Export the current result to a CSV / JSON file |

`<leader>Dr`/`DR` work in any `.sql` buffer. If the dbee UI is closed, results open in a split at the bottom instead of
taking over the tab.

Inside the dbee UI: drawer `<CR>` sets the active connection / opens items, `o` expand, `r` refresh, `cw` edit, `dd` delete.
In the editor, `BB` runs the whole scratchpad (or the selection). In results: `L` / `H` next / previous page, `F` / `E` first /
last page, `yaj` / `yac` yank a row as JSON / CSV, `yaJ` / `yaC` yank all rows. Press `?` in the drawer for all keys.

**Connections** (all sources are merged in the picker and drawer):

| Source | Path | Use |
| --- | --- | --- |
| Versioned | `~/.config/nvim/dbee/connections.json` (in this repo) | Shared connections; **no secrets**, use ``{{ env `VAR` }}`` in the URL |
| Local | `~/.local/state/nvim/dbee/persistence.json` | Connections added from the UI ("add" in the drawer); not in git |
| Environment | `$DBEE_CONNECTIONS` | Optional JSON list of connections |

**Homelab Postgres:**

1. Export the password before starting Neovim (e.g. in a non-versioned shell file): `export PG_PASSWORD='...'`.
   URL-encode it if it contains characters like `@`, `:`, `/` or `#`.
2. Port-forward the service (it's `ClusterIP`): `kubectl port-forward svc/<release>-postgresql 5432:5432 -n <namespace>`.
3. In a `.sql` file: `<leader>Dc` → `homelab-postgres`, then `<leader>Dr` on a statement.

Without the port-forward you get `dial tcp 127.0.0.1:5432: connect: connection refused` in the result split.

**Neovim 0.13 workaround:** nvim-dbee still uses the `BufModifiedSet` event, which Neovim 0.13 removed (`:Dbee` failed with
`Invalid 'event': 'BufModifiedSet'`). `sql.lua` maps it to its replacement (`OptionSet` for `modified`) while the event is
missing; remove the shim once nvim-dbee is fixed upstream.

**TODO:**

- Add Oracle, MongoDB and Redis connections (dbee supports all of them; add entries to `connections.json`).
- `sqls` language server (via Mason) for SQL formatting / diagnostics; not installed yet.

### Tmux navigation

`lua/custom/plugins/nvim-tmux-navigator.lua`, paired with `vim-tmux-navigator` in `~/.tmux.conf`.

| Keys | Action |
| --- | --- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move left / down / up / right across Neovim splits **and** tmux panes |

The plugin's default `<C-\>` (go to previous pane) is turned off so it doesn't conflict with the toggleterm terminal.

### Folding

Folds come from Treesitter (`vim.treesitter.foldexpr()`, set in `lua/plugins/treesitter.lua` for every window whose buffer has
Treesitter highlighting): functions, blocks, YAML maps, Helm `{{ if }}`/`{{ range }}` blocks, etc. Files open fully unfolded.
Filetypes without a parser keep `foldmethod=manual` (`zf{motion}` creates a fold). Diff windows (Diffview, `:diffthis`) keep
their own diff folds that hide unchanged lines.

| Keys | Action |
| --- | --- |
| `za` | Toggle the fold under the cursor |
| `zc` / `zo` | Close / open fold |
| `zC` / `zO` | Close / open recursively |
| `zM` / `zR` | Close / open all folds in the file |
| `zj` / `zk` | Move to next / previous fold |
| `[z` / `]z` | Start / end of the current fold |
| `zf{motion}` | Create a manual fold (only in `manual` buffers) |

### Which-key groups

| Prefix | Group |
| --- | --- |
| `<leader>s` | Search (Telescope, incl. `st` todo comments) and `<leader>se` equalize splits |
| `<leader>t` | Toggles (`th` inlay hints, `tb` blame, `tD` deleted, `tv` helm values preview) and tabs (`to`, `tx`, `tn`, `tp`) |
| `<leader>g` | Git (gitsigns + lazygit + diffview + neogit + worktrees `gw`/`gW`) |
| `<leader>x` | Close (`xb` buffer, `xw` window) |
| `<leader>d` | Diagnostic float, plus Java test debugging (`dc`, `dm`) |
| `<leader>R` | REST client (Kulala) |
| `<leader>D` | Database (nvim-dbee: `Du` UI, `Dr`/`DR` run, `Dc` connection, `De` export) |
| `gs` | Surround (mini.surround: `gsa`, `gsd`, `gsr`, `gsf`, `gsF`, `gsh`) |

---

## Plugins

### Core (`lua/plugins/`)

| Plugin | File | Purpose |
| --- | --- | --- |
| `lazy.nvim` | `config/lazy.lua` | Plugin manager (`:Lazy`) |
| `guess-indent.nvim` | `editor.lua` | Auto-detect indentation per file |
| `gitsigns.nvim` | `editor.lua` | Git signs in the gutter (keymaps in kickstart) |
| `todo-comments.nvim` | `editor.lua` | Highlights `TODO`, `NOTE`, `FIX`, `WARN`, `HACK`, `PERF`, `TEST` in comments; `]t`/`[t`, `<leader>st` (see [TODO comments](#todo-comments)) |
| `mini.nvim` | `editor.lua` | `mini.ai` (+ treesitter objects `m c i o = /`), `mini.surround`, `mini.statusline` |
| `which-key.nvim` | `which-key.lua` | Popup showing available key continuations |
| `telescope.nvim` (+ fzf-native, ui-select, devicons) | `telescope.lua` | Fuzzy finder for files, grep, LSP, etc. |
| `nvim-lspconfig` + `mason.nvim` + `mason-lspconfig` + `mason-tool-installer` | `lsp.lua` | Language servers and tools, auto-installed |
| `fidget.nvim` | `lsp.lua` | LSP progress spinner |
| `lazydev.nvim` | `lsp.lua` | Lua LSP knows Neovim APIs |
| `nvim-jdtls` | `lsp.lua` | Java language server integration (used by `ftplugin/java.lua`) |
| `conform.nvim` | `conform.lua` | Formatting (manual + on save) |
| `blink.cmp` + `LuaSnip` | `completion.lua` | Autocompletion and snippets |
| `tokyonight.nvim` | `colorscheme.lua` | Colorscheme (night, transparent) |
| `nvim-treesitter` (`main` branch) | `treesitter.lua` | Parser installs + highlighting (started per buffer via `vim.treesitter.start()`) |

### Kickstart extras (`lua/kickstart/plugins/`, toggled in `config/lazy.lua`)

| Plugin | Purpose |
| --- | --- |
| `nvim-dap` + `nvim-dap-ui` + `nvim-nio` + `mason-nvim-dap` + `nvim-dap-go` | Debugger |
| `nvim-lint` | Linting (markdownlint for Markdown, on enter / save / insert-leave) |
| `nvim-autopairs` | Auto-close brackets and quotes |
| `neo-tree.nvim` (+ nui, plenary, devicons) | File explorer |
| `gitsigns.nvim` | Hunk navigation / staging keymaps |
| `indent-blankline.nvim` | **Disabled** (commented out in `config/lazy.lua`) |

### Custom (`lua/custom/plugins/`)

| Plugin | Purpose |
| --- | --- |
| `alpha-nvim` | Startify-style start screen with recent files |
| `coc.nvim` | Alternative completion/LSP engine (see [quirks](#known-quirks)) |
| `copilot.vim` | GitHub Copilot suggestions |
| `ts-comments.nvim` | Correct comment strings in JS/TS/JSX/HTML |
| `nvim-ts-autotag` | Auto-close and rename HTML/JSX tags |
| `helm-ls.nvim` | Helm extras: values preview (off by default, `<leader>tv`), `indent`/`nindent` hints, block highlight, `%` jumps (highlighting itself comes from the `helm` Treesitter parser) |
| `kulala.nvim` | HTTP/REST client |
| `lualine.nvim` | Statusline; shows `󰑋 recording @a` (orange) while recording a macro |
| `render-markdown.nvim` | Renders Markdown in the buffer (no heading / code backgrounds) |
| `noice.nvim` (+ nui, nvim-notify) | Modern cmdline, messages and notifications |
| `vim-tmux-navigator` | Seamless tmux/Neovim navigation |
| `toggleterm.nvim` | Floating terminal and Lazygit |
| `diffview.nvim` | Git diff / file history / merge-conflict views (`git.lua`) |
| `neogit` (+ plenary) | Magit-style git interface, integrates diffview + Telescope (`git.lua`) |
| `git-worktree.nvim` | Create / switch / delete git worktrees via Telescope (`git.lua`) |
| `nvim-treesitter-textobjects` (`main` branch) | Treesitter text object queries (used by mini.ai: `am`, `ac`, `ai`, `ao`, `a=`, `a/`), moves (`]m`, `]]`, `]i`, `]o`, `]a`) and parameter swap (`<A-l>`/`<A-h>`) (`textobjects.lua`) |
| `flash.nvim` | Label-based jumps (`s`, `S`, remote `r`/`R`, enhanced `f`/`t`) |
| `nvim-dbee` (+ nui) | SQL client: run queries, browse results, export (`sql.lua`) |
| `cmp-dbee` + `blink.compat` | SQL completion from the live database schema in `sql` buffers (`sql.lua`) |

---

## Language support

| Language | LSP | Formatter (on save) | Linter | Debugger |
| --- | --- | --- | --- | --- |
| Lua | `lua_ls` (+ lazydev) | `stylua` (single quotes) | — | — |
| Go | `gopls` | `goimports` → `gofmt` | — | delve |
| Python | `pyright` (basic type checking, `python3`) | `black` | — | — |
| C / C++ | `clangd` | `clang-format` (Google style, 2-space indent, no column limit) | — | — |
| Java | `jdtls` (+ Lombok, via `ftplugin/java.lua`; needs Java 25) | `palantir-java-format` (4 spaces, 120 columns) | — | java-debug-adapter, java-test |
| JS / TS / JSX / TSX | `ts_ls` (+ `tailwindcss`, `eslint`) | `prettierd` → `prettier` (`~/Configs/.prettierrc`) | eslint (LSP) | — |
| HTML / CSS / JSON / JSONC | — | `prettierd` → `prettier` | — | — |
| YAML | `yamlls` (schemas auto-picked per file via SchemaStore: Compose, GitHub Actions, Ansible playbook/inventory/tasks/vars, …) | `yamlfmt` | — | — |
| Helm | `helm_ls` (yamlls with Kubernetes schema for `templates/**`) | — | — | — |
| Markdown | — | `markdownlint` (`~/Configs/.markdownlint.json`) | `markdownlint` | — |
| Shell (sh / bash, incl. `#!/usr/bin/env bash` and `*.bash`) | — | `shfmt` (2 spaces, or the file's own indent via guess-indent / `.editorconfig`) | — | — |
| Zsh (`*.zsh`, `.zshrc`, …) | — | `shfmt -ln zsh` (`shfmt_zsh` in `conform.lua`; same indent rules) | — | — |
| HTTP | — (Kulala) | — | — | — |

Any filetype not listed falls back to LSP formatting on save. Format-on-save has a 1500 ms limit (prettierd needs time to start
its daemon on the first save); if a formatter times out or fails, the file is saved unformatted without a message — check
`~/.local/state/nvim/conform.log` or `:ConformInfo`. JSONC = JSON with comments (`tsconfig.json`, `.eslintrc.json`, `.vscode/*.json`).

**Prettier config:** a project's own config (`.prettierrc*`, `prettier.config.*`, or `"prettier"` in `package.json`, searched
upward from the file) always wins. Files with no project config use `~/Configs/.prettierrc` (double quotes, `trailingComma: es5`,
2 spaces, width 80) via prettierd's `PRETTIERD_DEFAULT_CONFIG`. Only prettierd uses this fallback; the plain `prettier`
fallback (used when prettierd isn't installed) uses Prettier's built-in defaults.

**How servers are configured:** each entry in the `servers` table is passed to `vim.lsp.config()` and merged over
nvim-lspconfig's defaults. blink.cmp capabilities are applied to all servers via `vim.lsp.config('*', ...)`, and
mason-lspconfig calls `vim.lsp.enable()` for every installed server except those in `manual_servers` (`jdtls`).

**Auto-installed by Mason:** every LSP above plus `stylua`, `black`, `goimports`, `prettierd`, `yamlfmt`, `palantir-java-format`,
`clang-format`, `shfmt`, `delve`, `java-debug-adapter` and `java-test`. You must install `prettier` and `markdownlint` yourself
(they need to be on your `PATH`).

**Treesitter** (nvim-treesitter `main` branch, `lua/plugins/treesitter.lua`): highlighting is started for every filetype that has a
parser. Pre-installed parsers: bash, c, cpp, css, diff, dockerfile, git_rebase, gitcommit, go, gomod, gosum, gotmpl, helm, html,
java, javascript, json, lua, luadoc, make, markdown, markdown_inline, python, query, regex, sql, toml, tsx, typescript, vim, vimdoc,
yaml. Any other supported language is installed automatically the first time you open such a file (highlighting starts once
it's compiled). Helm templates use the `helm` parser with YAML injected. Treesitter only takes over when the language has
highlight queries; otherwise Vim's regex syntax stays on (e.g. `tmux`, which nvim-treesitter `main` no longer supports, uses
`syntax/tmux.vim`). Folds also come from Treesitter (see [Folding](#folding));
Treesitter indentation is not enabled.

---

## Useful commands

| Command | What it does |
| --- | --- |
| `:Lazy` | Plugin manager UI (`U` update, `S` sync, `X` clean, `?` help) |
| `:Mason` | Install/update LSPs, formatters, debuggers (`g?` help) |
| `:LspInfo` / `:checkhealth vim.lsp` | Show attached language servers |
| `:LspRestart` | Restart language servers for the buffer |
| `:ConformInfo` | Show which formatters apply to the current buffer |
| `:checkhealth` | Diagnose config problems (includes the custom checks in `lua/health.lua`) |
| `:TSInstall <lang>` / `:TSUpdate` | Install / update Treesitter parsers |
| `:Copilot setup` / `:Copilot status` | Authenticate / check Copilot |
| `:Telescope colorscheme` | Preview installed colorschemes |
| `:TodoTelescope` | Search all TODO/NOTE/FIX comments |
| `:Neotree` | Open the file explorer (`:Neotree git_status`, `:Neotree buffers`) |
| `:Noice` | Message history |
| `:Dbee` / `:Dbee toggle` | Open / toggle the database UI (same as `<leader>Du`) |
| `:ToggleTerm` | Toggle the terminal (same as `<C-\>`) |
| `:DiffviewOpen` / `:DiffviewFileHistory %` | Git diff view / current file history |
| `:Neogit` | Git status / staging / commit UI |
| `:Telescope git_worktree git_worktrees` | Switch / delete git worktrees |
| `:Tutor` | Built-in Vim tutorial |

---

## Customizing

| I want to… | Edit |
| --- | --- |
| Change an option | `lua/config/options.lua` |
| Add / change a general keymap | `lua/config/keymaps.lua` |
| Add an autocommand | `lua/config/autocmds.lua` |
| Add a new plugin | New file in `lua/custom/plugins/` that returns a lazy.nvim spec (auto-loaded) |
| Add a language server | `servers` table in `lua/plugins/lsp.lua` (lspconfig name; auto-installed and enabled) |
| Add a formatter / Mason tool | `formatters_by_ft` in `lua/plugins/conform.lua` + `tools` list in `lua/plugins/lsp.lua` |
| Add a linter | `linters_by_ft` in `lua/kickstart/plugins/lint.lua` |
| Add a Treesitter parser | `parsers` list in `lua/plugins/treesitter.lua` (or just open a file of that type / `:TSInstall <lang>`) |
| Enable/disable a Kickstart plugin | Comment/uncomment its `require` in `lua/config/lazy.lua` |
| Change the colorscheme | `lua/plugins/colorscheme.lua` |
| Add a which-key group label | `spec` in `lua/plugins/which-key.lua` |

After editing, restart Neovim (or run `:Lazy` for plugin changes). Format Lua with `<leader>f` or just save.

---

## Known quirks

1. **jdtls requires a recent Java runtime.** jdtls runs on whatever `java` is on `PATH`, and the current Mason build
   (2026-11-20) needs Java 25. This is satisfied by SDKMAN's default `25.0.5.1+2-tem` (`~/.sdkman/candidates/java/current`).
   If a future `:Mason` update raises the requirement again, jdtls crashes on startup with exit code 13 and
   `Could not resolve module ... osgi.ee version=NN` in `~/.local/share/nvim/mason/packages/jdtls/configuration/*.log`.
   Fix it with `sdk install java <version>-tem` + `sdk default java <version>-tem`. Projects can still target older Java
   versions (Java 21 `21.0.11-tem` is still installed: `sdk use java 21.0.11-tem`).
2. **Two completion engines.** `coc.nvim` and `blink.cmp` + native LSP are both loaded, which can cause duplicate popups or
   diagnostics. Consider removing `coc.lua` if you don't use it.
3. **Two statuslines.** `mini.statusline` and `lualine` are both set up, and lualine wins. The `mini.statusline` setup in
   `lua/plugins/editor.lua` can be removed.
4. **Leader prefix overlaps.** `<leader>d` (diagnostic float) is also the start of `<leader>dc`/`<leader>dm`, and `<leader>h`,
   `<leader>v`, `<leader>q` and `<leader>f` are single keys. When a key is both a mapping and a prefix, it fires after a
   300 ms pause instead of instantly.
5. **`<Tab>` depends on the mode.** In normal mode it goes to the next buffer; in insert mode it accepts the Copilot suggestion.
6. **`<leader>ai` is global.** `ftplugin/java.lua` sets it with `nvim_set_keymap`, so after the first Java file opens it
   also works in other buffers.
