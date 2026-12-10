# dotfiles

Personal dotfiles managed with [chezmoi](https://www.chezmoi.io) (`home/` → `$HOME`, no symlinks).

## Quickstart

```sh
git clone https://github.com/raulcorreia7/dotfiles.git
./dotfiles/install.sh
```

Installs chezmoi if missing, prompts once for host (`talos` / `p14s` / `work-laptop`), profile
(`personal` / `work`), git identity, and optional inference URL, then installs OS packages, `mise`
runtimes, configs, daily update timer, and Yeti monitor auto-disable service/udev rule.

Optional official coding harnesses (all user-space, self-updating):

```sh
curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path
curl -fsSL https://claude.ai/install.sh | bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
curl -fsSL https://omp.sh/install | sh -s -- --binary
```

## Day-to-day

| Task | Command |
| --- | --- |
| Diff home vs repo | `chezmoi diff` |
| Apply repo changes | `chezmoi apply` |
| Pull live edits back | `chezmoi re-add` |
| Update dotfiles + tools | `dotfiles-update` |
| Verify repo (add `--home` for live `$HOME`) | `./verify.sh` |

## Ownership (one owner per tool)

- **OS packages** (`home/.chezmoidata/packages.yaml`, `hosts.yaml`): native tools via `pacman`/`paru`, `apt` (+ official upstream repos/snap), or `zerobrew` (`zb`) + `brew --cask` on macOS.
- **Runtimes & distro-missing CLIs** (`home/private_dot_config/mise/config.toml.tmpl`): `mise` (`latest`/`lts`, zero pins).
- **Coding harnesses**: official user-space installers (`~/.local/bin`, `~/.opencode/bin`). Daily `dotfiles-tools-update.timer` runs `dotfiles-update --tools-only` for `mise`, `hc`, `zimfw`, and `tpm`.
- **Agent rules & skills**: managed by `agent-skills`, not here.

## Local overrides in `~/` (never tracked)

- Shell: `~/.config/shell/env.local`, `~/.alias.local`, `~/.config/shell/local.d/*.sh`
- Apps: `~/.config/git/config.local`, `~/.config/tmux/tmux.local.conf`, `~/.config/alacritty/local.toml`, `~/.config/ghostty/config.local`, `~/.config/mise/config.local.toml`, `~/.config/nvim/lua/plugins/*.lua`, `~/.ssh/config.d/*`
- Seeded once (`create_`): `~/.omp/agent/config.yml`
