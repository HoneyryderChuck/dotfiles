command -v fzf >/dev/null 2>&1 || return 0
if fzf --bash >/dev/null 2>&1; then
  eval "$(fzf --bash)"
else
  for f in /usr/share/doc/fzf/examples/key-bindings.bash \
           /usr/share/fzf/key-bindings.bash \
           "$HOME/.fzf.bash"; do
    [ -r "$f" ] && . "$f"
  done
fi
