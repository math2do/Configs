# System Configurations

This repository contains system configurations inspired by Daviwil's dotfiles and
System Crafters' resources. See the following references for more details:

- [Daviwil's dotfiles](github.com/daviwil/dotfiles)
- [System Crafters' site](https://systemcrafters.net/)
- [System Crafters' YouTube Channel](https://www.youtube.com/@SystemCrafters)

**New machine / WSL:** see [`SETUP.md`](SETUP.md) for installing everything with the
[ansible-linux-mint](https://github.com/math2do/ansible-linux-mint) playbook and this repo.

## Neovim Configuration

Experiment with Neovim configurations, including plugins and custom settings.

See the full guide (layout, plugins, every keymap, language support, known quirks) in
[`.config/nvim/README.md`](.config/nvim/README.md).

## TMUX Configuration

Experiment various tmux session management techniques, including the use of `sesh` for session
management and `resurrect` for session restoration.

### Status line

One line at the bottom: session and folder (left), windows (centre), online status and date (right).

Only use Nerd Font icons from the `U+E000`-`U+F8FF` range in it. Windows Terminal draws the newer ones (`U+F0000` and up)
wider than tmux expects, which wraps the line and causes duplicated / flickering status lines.

### Sessions with sesh

[sesh](https://github.com/joshmedeski/sesh) creates / switches tmux sessions from tmux sessions, named
sessions and zoxide directories. One session per project.

- Config: `.config/sesh/sesh.toml` (stowed to `~/.config/sesh/`).
- Picker: `.config/sesh/picker.sh` (fzf + `sesh preview`), shared by tmux and zsh.
- Sessions started without a name (plain `tmux`) are named after their folder instead of a number (`Configs`, then
  `Configs-2` if taken).
- `detach-on-destroy off`: killing a session moves you to another one instead of detaching.

| Keys / command | Where | Action |
| --- | --- | --- |
| `prefix T` | tmux | Sesh picker in a popup |
| `prefix L` | tmux | Last session (`sesh last`, replaces tmux's `switch-client -l`) |
| `prefix 9` | tmux | Switch to the git-root session (replaces "select window 9") |
| `Alt-s` | zsh | Sesh picker (inside or outside tmux) |
| `s` / `s <name\|dir>` | zsh | Picker / connect directly (e.g. `s ~/Projects/go`); named sessions need the full name incl. icon, so use the picker |

Inside the picker:

| Keys | Action |
| --- | --- |
| `^a` / `^t` / `^g` / `^x` | Show all / running tmux sessions / named (config) sessions / zoxide dirs |
| `^f` | Find directories under `~/Projects` (`fdfind`, depth 3) |
| `^d` | Kill the highlighted session |
| `Tab` / `S-Tab` | Move down / up |

`sesh.toml` setup:

| Item | Behaviour |
| --- | --- |
| Named sessions | ` configs` (`~/Configs`), ` notes` (`~/Notes`), `󰒋 homelab`, `󱂚 ansible` — Nerd Font icon in the name; all open `nvim` |
| Wildcard `~/Projects/**` | Any project under `~/Projects` opens `nvim` on creation |
| Other dirs (zoxide) | Plain shell |
| Preview | `eza` tree (2 levels) of the session dir |
| Options | `strict_mode`, `separator_aware`, sort: tmux → config → zoxide |
| Windows | `git` window (`lazygit`) defined, not yet used — add `windows = ['git']` to a session |

Startup commands only run when a session is created, not when re-attaching. See `sesh --help` and the
[sesh README](https://github.com/joshmedeski/sesh#configuration) for all options.

## Ghostty

`.config/ghostty/config.ghostty`: JetBrainsMonoNL Nerd Font, size 14, **ExtraLight**, tokyonight theme. Reload with
`ctrl+space` then `[`.

`font-style` only sets the regular face, so `font-style-italic = ExtraLight Italic` is set too; otherwise italic text (e.g.
code comments in Neovim) falls back to Regular Italic and looks bolder than the code. Bold text keeps the normal Bold face.

## ZSH Configuration

Modular files in `zsh/` (`aliases.zsh`, `exports.zsh`, `functions.zsh`, `scripts.zsh`), sourced from `~/.zshrc`. The prompt
uses vi mode (`set -o vi`).

**Edit the current command in Neovim** (`$EDITOR`), set up in `zsh/scripts.zsh`:

| Keys | Vi mode | Action |
| --- | --- | --- |
| `Ctrl-X Ctrl-E` | insert (typing) | Open the command in Neovim |
| `v` / `Ctrl-X Ctrl-E` | normal (after `Esc`) | Same; `v` replaces zsh's visual-select in normal mode |

In Neovim, `:wq` runs the edited command; `:cq` cancels and keeps the original.

## TODO

resurrect is commented out for now, but may be re-enabled in the future to allow for session restoration
after system restarts or crashes.

- Try using `starship` alternative to oh-my-zsh
- Try using `herdr` to globally monitor agents
- Try using `Rex` terminal multiplexer AI friendly
- Try using `Atuin` command history with AI
- Try using `superfile` file manager

## Installing TreeSitters

Fixed: nvim-treesitter is on its `main` branch, which ignored the old `ensure_installed` / `auto_install` / `highlight`
options. Parsers are now installed from the `parsers` list in `.config/nvim/lua/plugins/treesitter.lua`, and any other
language is installed automatically the first time a file of that type is opened. `:TSInstall <lang>` still works.
