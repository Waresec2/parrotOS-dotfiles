# Runs for every interactive shell.

# Emacs-style editing, plus Ctrl+Left/Right to jump by word
bindkey -e
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY EXTENDED_HISTORY

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
# Most remote machines don't know Alacritty's own terminal type
alias ssh='TERM=xterm-256color ssh'

# ls colours: Debian's defaults, then mine on top
eval "$(dircolors -b)"
LS_COLORS+='di=1;33:ln=1;34:ex=1;32:or=30;101:mi=30;101:ow=30;103:tw=30;103'

# Tab completion, using the same colours
autoload -Uz compinit && compinit
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu select

# Prompt
eval "$(starship init zsh)"

# Plugins. Syntax highlighting has to be loaded last.
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# LightDM never reads .zprofile, so add sbin here too. -U removes duplicates.
typeset -U path
path=(~/.local/bin /usr/local/sbin /usr/sbin /sbin $path)
