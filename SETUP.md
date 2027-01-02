# Setup on a new machine (WSL Ubuntu)

How to get the same environment on **WSL (Ubuntu)** using two repos:

| Repo | Role |
| --- | --- |
| [`math2do/ansible-linux-mint`](https://github.com/math2do/ansible-linux-mint) | Installs the software (apt packages, zsh + Oh-My-Zsh, Go, Node, Neovim, fzf, kubectl, SDKMAN/Java, …) and clones + stows **this** repo (`dotfiles` role) |
| [`math2do/Configs`](https://github.com/math2do/Configs) (this repo) | The dotfiles: Neovim, tmux, zsh, sesh, … symlinked into `$HOME` with GNU Stow |

Linux Mint 22 is based on **Ubuntu 24.04**, so use **Ubuntu 24.04** (or newer) in WSL. Older releases lack some apt packages
(e.g. `eza` needs 24.04+).

---

## 1. Windows side

1. Install WSL with Ubuntu 24.04 (PowerShell as admin):

   ```powershell
   wsl --install -d Ubuntu-24.04
   ```

   When asked, create the Linux user **`math2do`** (the Ansible inventory and some paths assume this name; see
   [Different username](#different-username) otherwise).
2. Use **Windows 11** if possible: WSLg then provides `DISPLAY`, so `xclip` (Neovim / tmux clipboard) and GUI apps work.
3. Terminal: **Windows Terminal** (Ghostty has no Windows build).
   - Install a Nerd Font **on Windows** (fonts installed inside WSL are not used by Windows Terminal): download
     `JetBrainsMono.zip` from the [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases), select all
     `JetBrainsMonoNLNerdFont-*.ttf`, right-click → *Install for all users*.
   - Windows Terminal → Settings → Ubuntu profile → Appearance: font face **JetBrainsMonoNL Nerd Font**, size 14, weight
     *Extra-Light* (matches `.config/ghostty/config.ghostty`), colour scheme of your choice (e.g. a Tokyo Night scheme).
   - Optional: *Startup → Default profile* = Ubuntu.

## 2. Bootstrap inside WSL

```bash
sudo apt update && sudo apt install -y git make ansible build-essential
```

`build-essential` (gcc, make) is **not** installed by the playbook but Neovim needs it: Treesitter parsers, the
telescope-fzf-native build and LuaSnip's regex support are compiled locally.

Git identity (and an SSH key if you want to push):

```bash
git config --global user.name  "<name>"
git config --global user.email "<email>"
ssh-keygen -t ed25519 -C "<email>"   # then add ~/.ssh/id_ed25519.pub to GitHub
```

Keep everything in the Linux home (`~`), not under `/mnt/c` (much slower, permission issues).

## 3. Run the Ansible playbook

```bash
mkdir -p ~/Projects && cd ~/Projects
git clone git@github.com:math2do/ansible-linux-mint.git   # or the https URL
cd ansible-linux-mint
make setup                                                # ansible-galaxy collections
make run ARGS="-K --skip-tags desktop,ghostty,fonts"       # -K asks for the sudo password
```

Skip these roles on WSL:

| Role | Why skip |
| --- | --- |
| `desktop` | Cinnamon `gsettings` (CapsLock → Esc); there is no Cinnamon in WSL and the task **fails**. Remap CapsLock on Windows instead (e.g. PowerToys Keyboard Manager) |
| `ghostty` | Linux GUI terminal; you use Windows Terminal |
| `fonts` | Installs fonts inside Linux; Windows Terminal needs them installed on Windows (step 1). Keep it only if you run Linux GUI apps through WSLg |

Everything else (`common`, `packages`, `zsh`, `dotfiles`, `golang`, `nodejs`, `npm`, `neovim`, `pip`, `binaries`, `zoxide`,
`claude`, `kubectl`, `sdkman`) works on Ubuntu as-is. Useful variants:

```bash
make dry  ARGS="-K --skip-tags desktop,ghostty,fonts"   # check mode first
make tags TAG=neovim ARGS=-K                             # re-run a single role later
```

The `dotfiles` role clones **this repo to `~/Configs`**, installs TPM and runs `stow .`; the `zsh` role makes zsh the default
shell and adds `source ~/Configs/zsh/*.zsh` to `~/.zshrc`.

## 4. Fix up `~/.zshrc` (not in this repo)

`~/.zshrc` is created by Oh-My-Zsh and edited by the installers, so check it after the playbook. On WSL the shell starts
as a login `zsh`, which does **not** read `~/.profile` (where Ubuntu adds `~/.local/bin` to `PATH`), and installers run from
`bash` may only edit `~/.bashrc`. Make sure `~/.zshrc` contains:

```zsh
# ~/.local/bin (zoxide, claude): Ubuntu only adds it in ~/.profile, which zsh doesn't read
export PATH="$HOME/.local/bin:$PATH"

# fnm / Node.js (the fnm installer may only have edited ~/.bashrc)
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi
```

The playbook already adds `eval "$(zoxide init zsh)"`, `source <(kubectl completion zsh)` and the SDKMAN lines (keep SDKMAN
**last**). The `PATH` line must come **before** `zoxide init`.

Add your personal secrets (API keys, `PG_PASSWORD` for nvim-dbee, …) here as well; they are intentionally not in either repo.

Known warning: `zsh/exports.zsh` runs `xset r rate 200 50` (key repeat). In WSL that prints
`command not found: xset` (or fails without a display). Either ignore it, `sudo apt install x11-xserver-utils` (works with
WSLg), or set the key repeat rate in Windows instead.

Then restart the shell: `exec zsh` (or close and reopen the WSL tab).

## 5. First start of the tools

| Tool | What to do |
| --- | --- |
| tmux | Start `tmux`, press `prefix` + `I` (capital i) to install the plugins via TPM (catppuccin, yank, navigator, …) |
| Neovim | Run `nvim` once: lazy.nvim installs all plugins, Mason installs LSPs/formatters, Treesitter compiles parsers. Wait until done, restart, then check `:checkhealth` and `:Mason` |
| Copilot | `:Copilot setup` in Neovim, follow the device-code login |
| nvim-dbee | Export `PG_PASSWORD` in `~/.zshrc`; the Postgres port-forward works the same from WSL |
| sesh | Works once zoxide has some history (`cd` around a bit); `prefix T` in tmux |
| Java (jdtls) | SDKMAN installs Java 25 (needed by jdtls); check with `java -version` |

Not installed by the playbook (install manually if you use them): `atuin` and `prettier` (fallback formatter the Neovim
config expects on `PATH`; `prettierd`, `shfmt` and the other formatters come from Mason, see the Neovim README, *Language support*).

## 6. Verify

```bash
echo $SHELL                 # /usr/bin/zsh
ls -la ~/.config/nvim       # -> ~/Configs/.config/nvim (stow symlink)
nvim --version | head -1    # v0.13.x from /opt/nvim-linux-x86_64
for c in git tmux fzf rg fdfind eza batcat zoxide lazygit sesh go node npm kubectl helm java; do
  command -v $c >/dev/null && echo "ok   $c" || echo "MISS $c"
done
```

## Clipboard

Neovim uses `clipboard=unnamedplus` and the zsh aliases use `xclip`.

- **Windows 11 (WSLg):** `xclip` works out of the box, yank in Neovim → paste in Windows.
- **No WSLg / issues:** install [`win32yank`](https://github.com/equalsraf/win32yank) into `~/.local/bin`; Neovim picks it
  up automatically. tmux copies via OSC 52 (`set-clipboard on`), which Windows Terminal supports.

## Different username

If the WSL user is not `math2do`, change `ansible_user` in `inventory/hosts.yml` of the Ansible repo (`user_home`,
`dotfiles_dir` etc. derive from it). In this repo only unrelated files hard-code `/home/math2do`
(`.config/Code/User/settings.json`, `.config/emacs/exwm/…`).

## Keeping both machines in sync

- Dotfiles: edit, commit and push from either machine, then `./bin/sync-dotfiles.sh` on the other (pulls and re-stows).
- Software: re-run `make run ARGS="-K --skip-tags desktop,ghostty,fonts"` (idempotent), or a single role with `make tags`.
- Versions (Neovim, Go, kubectl, …) live in the Ansible repo's `roles/<role>/defaults/main.yml`.
