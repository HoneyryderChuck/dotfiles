#!/usr/bin/env bash
# Install the asdf-managed runtimes (Ruby, Node.js, Go) without needing `just`.
# A standalone equivalent of `just install-runtimes` (rust::install + asdf::install),
# for a machine where just isn't installed yet. Safe to re-run.
#
# Usage: bootstrap/install-runtimes.sh
#
# Versions come from ~/.tool-versions (deployed by chezmoi from home/dot_tool-versions).
# Needs asdf, which brew/Brewfile installs; this script also puts Homebrew on PATH if
# it is installed but not on PATH yet.
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RESET='\033[0m'
log()  { printf "${GREEN}==> %s${RESET}\n" "$*"; }
warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*" >&2; }

# Put Homebrew on PATH if it exists but this shell doesn't have it.
if ! command -v brew >/dev/null 2>&1; then
  for candidate in /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew" \
    /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then
      eval "$("$candidate" shellenv)"
      break
    fi
  done
fi

if ! command -v asdf >/dev/null 2>&1; then
  echo "ERROR: asdf not found. Install it first: brew install asdf (or brew bundle --file=brew/Brewfile)" >&2
  exit 1
fi

if [[ ! -r "$HOME/.tool-versions" ]]; then
  echo "ERROR: ~/.tool-versions not found, so asdf has no versions to install. Run 'chezmoi apply' first." >&2
  exit 1
fi

# ruby-build only compiles YJIT/ZJIT into Ruby when a Rust toolchain exists at build
# time, so rustup goes first. ~/.cargo/bin is usually not on PATH in a bare shell.
log "Rust toolchain (rustup)"
rustup=$(command -v rustup 2>/dev/null || true)
[[ -z "$rustup" && -x "$HOME/.cargo/bin/rustup" ]] && rustup="$HOME/.cargo/bin/rustup"
if [[ -n "$rustup" ]]; then
  warn "rustup already installed at $rustup, skipping the installer"
else
  # --no-modify-path keeps the installer out of shell rc files.
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
    sh -s -- -y --no-modify-path --default-toolchain stable
fi
export PATH="$HOME/.cargo/bin:$PATH"

log "asdf plugins"
for plugin in ruby nodejs golang; do
  asdf plugin add "$plugin" || true
done

# Homebrew's libyaml is not on the loader's search path, so a Ruby built against it
# builds psych.so fine and then fails at `make install` with "libyaml-0.so.2: cannot
# open shared object file". Point the build at it and bake the rpath into the binaries.
libyaml="$(brew --prefix libyaml 2>/dev/null || true)"
if [[ -n "$libyaml" && -d "$libyaml/lib" ]]; then
  log "Building Ruby against Homebrew libyaml ($libyaml)"
  export RUBY_CONFIGURE_OPTS="${RUBY_CONFIGURE_OPTS:+$RUBY_CONFIGURE_OPTS }--with-libyaml-dir=$libyaml"
  export LDFLAGS="-Wl,-rpath,$libyaml/lib${LDFLAGS:+ $LDFLAGS}"
else
  warn "Homebrew libyaml not found; run 'brew install libyaml' if the Ruby build fails on psych"
fi

log "asdf runtimes (from ~/.tool-versions)"
cd "$HOME"
for plugin in ruby nodejs golang; do
  asdf install "$plugin"
done

log "Done. Open a new shell so asdf's shims are on PATH."
