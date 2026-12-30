if ! shopt -oq posix; then
  for f in /usr/share/bash-completion/bash_completion /etc/bash_completion \
           /opt/homebrew/etc/profile.d/bash_completion.sh \
           /usr/local/etc/profile.d/bash_completion.sh; do
    [ -r "$f" ] && . "$f" && break
  done
fi
