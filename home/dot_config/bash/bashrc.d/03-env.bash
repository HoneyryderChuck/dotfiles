export EDITOR="${EDITOR:-vim}"
export VISUAL="$EDITOR"
export PAGER="${PAGER:-less}"
export LESS="-FRX"
for p in "$HOME/.local/bin" "$HOME/bin"; do
  [ -d "$p" ] && case ":$PATH:" in *":$p:"*) ;; *) PATH="$p:$PATH" ;; esac
done
export PATH

# Homebrew: put it on PATH if it is installed but this shell doesn't have it yet.
# `brew shellenv` also sets HOMEBREW_PREFIX, MANPATH and INFOPATH.
if ! command -v brew >/dev/null 2>&1; then
  for p in /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew" \
           /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$p" ]; then
      eval "$("$p" shellenv)"
      break
    fi
  done
fi

# asdf: the runtimes it installs (Ruby, Node.js, Go) are only reachable through its
# shims directory, which must be on PATH. Runs after the Homebrew block above, since
# Homebrew is where asdf itself comes from.
export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$HOME/.asdf}"
export ASDF_GOLANG_MOD_VERSION_ENABLED=true
if command -v asdf >/dev/null 2>&1 || [ -d "$ASDF_DATA_DIR/shims" ]; then
  case ":$PATH:" in
    *":$ASDF_DATA_DIR/shims:"*) ;;
    *) PATH="$ASDF_DATA_DIR/shims:$PATH"; export PATH ;;
  esac
fi
