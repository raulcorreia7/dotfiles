#!/bin/sh
set -eu

REPO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
TMP_ROOT=""

step() { printf '==> %s\n' "$*"; }
die() {
  printf 'verify.sh: %s\n' "$*" >&2
  exit 1
}
has() { command -v "$1" >/dev/null 2>&1; }

py_yaml() {
  for py in python3 /usr/bin/python3; do
    "$py" -c 'import yaml' >/dev/null 2>&1 && {
      printf '%s\n' "$py"
      return 0
    }
  done
  die "python3 with PyYAML is required"
}

check_shell() {
  step "shell syntax, shellcheck, shfmt, and main() structure"
  set -- \
    "$REPO_DIR/install.sh" \
    "$REPO_DIR/verify.sh" \
    "$REPO_DIR/home/modify_dot_bashrc" \
    "$REPO_DIR/home/private_dot_ssh/modify_private_config" \
    "$REPO_DIR"/home/private_dot_local/bin/executable_* \
    "$REPO_DIR"/home/.chezmoiscripts/*.sh
  for f in "$@"; do
    [ -f "$f" ] || continue
    sh -n "$f"
    grep -q '^main()' "$f" || die "$f is missing main()"
    grep -q '^main "\$@"$' "$f" || die "$f is missing main \"\$@\""
  done
  has shellcheck && shellcheck -s sh "$@"
  has shfmt && shfmt -d -i 2 -ci "$@"
}

render_host() {
  host=$1 profile=$2 ai_url=$3 fake_home="$TMP_ROOT/$1"
  mkdir -p "$fake_home"
  HOME="$fake_home" XDG_CONFIG_HOME="$fake_home/.config" XDG_DATA_HOME="$fake_home/.local/share" \
    chezmoi init --source "$REPO_DIR" \
    --promptString "Host name (key in .chezmoidata/hosts.yaml)=$host,Git name=Test User,Git email=test@example.com,Inference endpoint URL (blank for none)=$ai_url" \
    --promptChoice "Machine profile=$profile" >/dev/null
  HOME="$fake_home" XDG_CONFIG_HOME="$fake_home/.config" XDG_DATA_HOME="$fake_home/.local/share" \
    chezmoi apply --exclude=scripts,externals --refresh-externals=never
  HOME="$fake_home" XDG_CONFIG_HOME="$fake_home/.config" XDG_DATA_HOME="$fake_home/.local/share" \
    chezmoi verify --exclude=scripts,externals --refresh-externals=never

  for tmpl in "$REPO_DIR"/home/.chezmoiscripts/*.tmpl; do
    [ -f "$tmpl" ] || continue
    out="$TMP_ROOT/$(basename "$tmpl" .tmpl)-$host.sh"
    HOME="$fake_home" XDG_CONFIG_HOME="$fake_home/.config" XDG_DATA_HOME="$fake_home/.local/share" \
      chezmoi execute-template <"$tmpl" >"$out"
    [ -s "$out" ] || continue
    sh -n "$out"
    has shellcheck && shellcheck -s sh "$out"
  done
}

check_matrix() {
  step "chezmoi host/profile matrix"
  has chezmoi || die "chezmoi is required"
  render_host talos personal "https://ai.lab.raulcorreia.dev"
  render_host p14s personal ""
  render_host work-laptop work ""
}

check_configs_and_invariants() {
  step "configs, locations, local overrides, invariants, and shell timing"
  py=$(py_yaml)
  "$py" - "$REPO_DIR" "$TMP_ROOT/talos" <<'PY'
import json, pathlib, re, shutil, subprocess, sys, time, tomllib, yaml

repo, home = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
jsons = sorted(home.rglob("*.json"))
tomls = sorted(home.rglob("*.toml"))
yamls = sorted(list(home.rglob("*.yml")) + list(home.rglob("*.yaml")) + list((repo / "home/.chezmoidata").glob("*.yaml")))
for p in jsons: json.loads(p.read_text(encoding="utf-8"))
for p in tomls: tomllib.loads(p.read_text(encoding="utf-8"))
for p in yamls: yaml.safe_load(p.read_text(encoding="utf-8"))
print(f"parsed {len(jsons)} JSON, {len(tomls)} TOML, {len(yamls)} YAML files")

errors = []

# XDG & home-root hygiene: only expected top-level entries inside rendered $HOME.
allowed_root = {".alias", ".bashrc", ".cache", ".cargo", ".claude", ".config", ".local", ".omp", ".ssh", ".zshenv", ".zshrc"}
actual_root = {p.name for p in home.iterdir()}
extra_root = sorted(actual_root - allowed_root)
if extra_root:
    errors.append(f"unexpected top-level entries in rendered $HOME: {extra_root}")

# Local-override hooks must remain wired so users can work locally in ~ without touching dotfiles.
override_checks = [
    (".config/shell/init.sh", "env.local"),
    (".config/shell/init.sh", ".alias.local"),
    (".config/shell/init.sh", "local.d"),
    (".config/git/config", "config.local"),
    (".config/alacritty/alacritty.toml", "local.toml"),
    (".config/ghostty/config", "config.local"),
    (".ssh/config", "Include ~/.ssh/config.d/*"),
]
for rel, needle in override_checks:
    p = home / rel
    if not p.is_file() or needle not in p.read_text(encoding="utf-8"):
        errors.append(f"missing local override hook '{needle}' in {rel}")

# Post-quantum SSH KEX must be pinned in rendered zz-defaults when ssh supports it.
if shutil.which("ssh"):
    kex_supported = subprocess.check_output(["ssh", "-Q", "kex"], text=True).splitlines()
    if any(k in kex_supported for k in ("mlkem768x25519-sha256", "sntrup761x25519-sha512", "sntrup761x25519-sha512@openssh.com")):
        zz = (home / ".ssh/config.d/zz-defaults").read_text(encoding="utf-8")
        if not re.search(r"^\s*KexAlgorithms\s+\^(mlkem768x25519-sha256|sntrup761x25519-sha512)", zz, re.M):
            errors.append("rendered .ssh/config.d/zz-defaults missing PQ hybrid KexAlgorithms")

# Package single-owner & duplicate checks.
pkgs = yaml.safe_load((repo / "home/.chezmoidata/packages.yaml").read_text(encoding="utf-8"))["packages"]
common = pkgs.get("common") or []
modern = pkgs.get("modern") or []
work = pkgs.get("work") or {}
all_native = set()
for mgr in ("apt", "pacman", "aur", "brew", "cask", "snap"):
    seen = set()
    items = []
    if mgr in ("pacman", "apt", "brew"):
        items += common
    if mgr in ("pacman", "brew"):
        items += modern
    items += (pkgs.get(mgr) or []) + (work.get(mgr) or [])
    for item in items:
        if item in seen:
            errors.append(f"duplicate package '{item}' in packages.{mgr}")
        seen.add(item)
        all_native.add(item)

mise_tools = set()
for line in (repo / "home/private_dot_config/mise/config.toml.tmpl").read_text(encoding="utf-8").splitlines():
    m = re.match(r'^"?([^"=\s#]+)"?\s*=', line.strip())
    if m and not line.strip().startswith("["):
        mise_tools.add(m.group(1).split("/")[-1].split(":")[-1])

overlap = (mise_tools & all_native) - {"mise"}
if overlap:
    errors.append(f"owned by both packages.yaml and mise: {sorted(overlap)}")
secret_re = re.compile(r"(BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|AI_API_KEY=[A-Za-z0-9])")
for rel in subprocess.check_output(["git", "-C", str(repo), "ls-files"], text=True).splitlines():
    p = repo / rel
    if rel == "verify.sh" or not p.is_file():
        continue
    try:
        if secret_re.search(p.read_text(encoding="utf-8")):
            errors.append(f"possible secret literal in tracked file: {rel}")
    except UnicodeDecodeError:
        pass

if errors:
    for e in errors:
        print(f"ERROR: {e}", file=sys.stderr)
    sys.exit(1)
print("all invariants, XDG locations, and local override hooks passed")

for sh in ("zsh", "bash"):
    if not shutil.which(sh):
        continue
    t0 = time.perf_counter()
    subprocess.run([sh, "-i", "-c", "exit"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
    print(f"  {sh}: {(time.perf_counter() - t0) * 1000:.1f} ms")
PY
  if has zellij && [ -f "$TMP_ROOT/talos/.config/zellij/config.kdl" ]; then
    zellij --config "$TMP_ROOT/talos/.config/zellij/config.kdl" setup --check >/dev/null
  fi
  if has systemd-analyze; then
    units=""
    for u in "$TMP_ROOT"/talos/.config/systemd/user/*.service "$TMP_ROOT"/talos/.config/systemd/user/*.timer; do
      [ -f "$u" ] && units="$units $u"
    done
    # shellcheck disable=SC2086
    [ -z "$units" ] || systemd-analyze --user verify $units
  fi
}

check_post_quantum() {
  step "post-quantum encryption (SSH KEX, OpenSSL TLS KEM, age)"
  if has ssh; then
    first_kex=$(ssh -G localhost 2>/dev/null | awk '/^kexalgorithms /{print $2; exit}' | cut -d, -f1)
    case "$first_kex" in
      mlkem768x25519-sha256 | mlkem768nistp256-sha256 | sntrup761x25519-sha512 | sntrup761x25519-sha512@openssh.com)
        printf '  ssh kex: %s\n' "$first_kex"
        ;;
      *) die "SSH effective KexAlgorithms does not prefer a PQ hybrid KEX (first: ${first_kex:-none})" ;;
    esac
  fi
  if has openssl; then
    kem=$(openssl list -kem-algorithms 2>/dev/null | grep -oE 'X25519MLKEM768|ML-KEM-768' | head -n 1 || true)
    [ -n "$kem" ] || die "OpenSSL does not expose X25519MLKEM768 or ML-KEM-768"
    printf '  openssl kem: %s\n' "$kem"
  fi
  if has age-keygen; then
    age-keygen --help 2>&1 | grep -qiE 'ML-KEM-768|age1pq1' || die "age-keygen lacks post-quantum hybrid support"
    printf '  age: post-quantum ML-KEM-768 supported\n'
  fi
}

check_live_home() {
  step "live \$HOME folders, symlinks, units, and yeti-monitor"
  for d in "$HOME/.local/bin" "$HOME/.agents/skills" "$HOME/.config/systemd/user"; do
    [ -d "$d" ] || continue
    broken=$(find "$d" -maxdepth 2 -type l ! -exec test -e {} \; -print)
    [ -z "$broken" ] || die "broken symlinks in $d: $broken"
  done
  if has systemctl; then
    for u in dotfiles-tools-update.timer yeti-monitor-off.service; do
      systemctl --user is-enabled --quiet "$u" 2>/dev/null || die "systemd user unit not enabled: $u"
    done
  fi
  [ -x "$HOME/.local/bin/yeti-monitor" ] && "$HOME/.local/bin/yeti-monitor" --if-present status
  check_post_quantum
}

main() {
  check_home=0
  case "${1:-}" in
    --home) check_home=1 ;;
    "") ;;
    *) die "usage: ./verify.sh [--home]" ;;
  esac

  TMP_ROOT=$(mktemp -d)
  trap 'rm -rf "$TMP_ROOT"' EXIT INT TERM
  check_shell
  check_matrix
  check_configs_and_invariants
  [ "$check_home" -eq 1 ] && check_live_home
  step "ALL CHECKS PASSED"
}

main "$@"
