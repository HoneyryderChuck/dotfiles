# dfu: re-run the bootstrap scripts to update the bash, tmux-lite and herdr configs in place.
dfu() {
  local raw=https://raw.githubusercontent.com/HoneyryderChuck/dotfiles/master/bootstrap s
  for s in bash-only tmux-lite herdr-lite; do
    curl -fsSL "$raw/$s.sh" | bash || return
  done
}
