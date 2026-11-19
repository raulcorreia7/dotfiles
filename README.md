# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io). Files in `home/`
are copied into `$HOME`; no symlinks.

## Install

```sh
git clone https://github.com/raulcorreia7/dotfiles.git   # anywhere
./dotfiles/install.sh
```

This installs chezmoi if needed, asks once for the host name, profile (`personal` or
`work`) and git identity, installs packages, and copies the files. The answers stay on the
machine, in `~/.config/chezmoi/chezmoi.toml`; edit that file to change one later.

To see what would change before anything is written, install chezmoi yourself, run
`chezmoi init --source ./dotfiles`, then `chezmoi diff` (and `chezmoi apply` when happy).

## Use

| Task | Command |
| --- | --- |
| See how this machine differs from the repo | `chezmoi diff` |
| Update everything to the latest | `dotfiles-update` |
| Install repo changes after `git pull` | `chezmoi apply` |
| Edit a managed file | `chezmoi edit <file>`, then `chezmoi apply` |
| Take an edit made in `$HOME` back into the repo | `chezmoi re-add` |
| Open the repo | `chezmoi cd` |

After `re-add`, review `git diff` and commit what is shared.

## Layout

```
install.sh                            bootstrap
.chezmoiroot                          source state is home/
home/
  .chezmoi.toml.tmpl                  the questions asked once per machine
  .chezmoidata/packages.yaml          packages by manager and profile
  .chezmoidata/hosts.yaml             extra packages per host
  .chezmoiexternal.toml.tmpl          zimfw, themes, font, tpm: fetched, not stored
  .chezmoiignore                      what an OS skips
  .chezmoitemplates/                  shared template snippets
  .chezmoiscripts/                    packages, runtimes, font cache, KDE defaults
  private_dot_config/shell/           shell runtime and prompt
  private_dot_config/shell/conf.d/    one file per tool: fzf, mise, nnn, zoxide, ...
  private_dot_config/<app>/           app configs; most load a local file (see "This machine only")
  private_dot_local/bin/              our scripts: dotfiles-update, yeti-monitor
  private_dot_ssh/                    ssh defaults; no hosts
  dot_omp/                            omp config; extensions come from my omp-extensions repo (run_after script)
```

Names: `dot_x` is `.x`; `private_` keeps it owner-only (0700 for directories); `executable_`,
`modify_` and `.tmpl` set how a file is installed.

## Machines

| Host | OS | Profile |
| --- | --- | --- |
| `talos` | Arch | personal |
| `p14s` | Arch | personal |
| `work-laptop` | Ubuntu | work |

Every machine gets the `personal` packages; `work` machines also get the `work` ones. To add
packages (or an apt repository) for one machine only, put them under its name in
`home/.chezmoidata/hosts.yaml`.

## SSH

The repo never holds hosts. `~/.ssh/config` gets one line, `Include ~/.ssh/config.d/*`, and
shared defaults live in `config.d/zz-defaults`. Put each machine's own entries in
`~/.ssh/config.d/hosts` yourself; chezmoi leaves that file alone.

## Tools

Use the OS package manager first (`home/.chezmoidata/packages.yaml`). Where upstream runs its
own apt repository or PPA and it beats the distro (gh, eza, mise), that repository is added too. Only
where a manager has no package does `mise` supply the tool: today that is neovim, gitui and
difftastic on apt, while Arch and Homebrew install them natively. Runtimes (node, go, python,
rust, ...) always come from `mise` (`home/private_dot_config/mise/config.toml.tmpl`).
A desktop app that apt, upstream and `mise` all lack comes from a snap on apt machines (`snap` in
`packages.yaml`; today only showmethekey, which Arch gets from pacman).

Nothing is pinned. zimfw, its modules, the terminal font, the alacritty themes and tmux
plugins are fetched from upstream's latest (`home/.chezmoiexternal.toml.tmpl`) and refreshed
weekly by `chezmoi apply`, or at once by `dotfiles-update`.

## Changing things

- **App config:** `chezmoi add <file>`.
- **Tool:** add it to `home/.chezmoidata/packages.yaml`, under each manager that has it. If
  apt lacks it, list it under `packages.mise.apt` too.
- **Runtime:** add it to the mise config.
- **Script:** `home/private_dot_local/bin/executable_<name>`.
- **Alias:** `home/dot_alias`.
- **Shell setup for a tool:** a new file in `home/private_dot_config/shell/conf.d/`, loaded in
  name order. Write settings as defaults (`: "${VAR:=value}"`) so `env.local` can override them.
- **Work or one host only:** make the file a `.tmpl` and wrap it in
  `{{ if eq .profile "work" }}` (or `.host`), or list it in `home/.chezmoiignore`.

## This machine only

Each config loads a local file of yours when it exists. chezmoi never writes, reads or commits
these, so you can change one machine without touching the repo. Each wins over the shared settings.

| What | Your file |
| --- | --- |
| Shell variables (loaded first, so `conf.d` defaults yield to them) | `~/.config/shell/env.local` |
| Shell aliases | `~/.alias.local` |
| Shell setup | any `*.sh` in `~/.config/shell/conf.d/`; name it `zz-*.sh` to run last |
| git | `~/.config/git/config.local` |
| tmux | `~/.config/tmux/tmux.local.conf` |
| alacritty | `~/.config/alacritty/local.toml` |
| ghostty | `~/.config/ghostty/config.local` |
| mise tools | `~/.config/mise/config.local.toml` |
| neovim plugins | any new file in `~/.config/nvim/lua/plugins/` |
| ssh hosts | `~/.ssh/config.d/hosts` |

superfile and opencode have no include. Edit their files in place: `chezmoi diff` shows the
change, `chezmoi apply` asks before overwriting it, and `chezmoi re-add` moves it into the repo.
