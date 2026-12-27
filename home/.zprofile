# Runs for login shells: SDDM, a console, SSH.

# zsh skips /etc/profile on Debian. Parrot sets its PATH there (sbin, ~/go/bin).
emulate sh -c 'source /etc/profile'

# -U removes duplicates
typeset -U path
path=(~/.local/bin $path)
