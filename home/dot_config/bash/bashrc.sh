# Sources each module in bashrc.d in order. Interactive shells only.
case $- in *i*) ;; *) return ;; esac
for f in "$HOME"/.config/bash/bashrc.d/*.bash; do
  [ -r "$f" ] && . "$f"
done
unset f
