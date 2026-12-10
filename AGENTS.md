# AGENTS.md

Chezmoi dotfiles (`home/` → `$HOME`). See `README.md` for onboarding and ownership rules.

## Rules

- **One owner per tool**: OS package manager (`packages.yaml` / `hosts.yaml`) → `mise` (`config.toml.tmpl`, runtimes + distro-missing CLIs) → official user-space installers (coding harnesses). Agent rules/skills belong to `agent-skills`.
- **No pins, no secrets**: track `latest`; keep SSH hosts, git identity, and keys out of the repo.
- **Minimalism**: delete before adding; keep scripts POSIX `sh` (`set -eu`, `shellcheck`, `shfmt -i 2 -ci`) and idempotent.
- **Layout**:
  - `home/.chezmoiscripts/`: `10-packages`, `20-setup`, `30-kde-defaults`, `40-extras`.
  - `home/.chezmoiexternal.toml.tmpl`: third-party files, fonts, and extension repos (`168h` refresh).
  - `home/private_dot_config/shell/`: `init.sh`, `zsh.zsh`, `zimrc`, `tmux.sh`.
  - Use `create_` only for files the app mutates in place (`create_private_config.yml.tmpl`).

## Verify

```sh
./verify.sh
chezmoi diff
```
