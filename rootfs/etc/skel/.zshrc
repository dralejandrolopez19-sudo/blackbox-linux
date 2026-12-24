HISTFILE=~/.zsh_history HISTSIZE=5000 SAVEHIST=5000
setopt hist_ignore_dups hist_ignore_space share_history autocd   # con un espacio delante no se guarda
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select matcher-list 'm:{a-z}={A-Z}'
bindkey -e
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^[[H' beginning-of-line; bindkey '^[[F' end-of-line; bindkey '^[[3~' delete-char
PROMPT='%F{cyan}%n@%m%f %~ %# '
export EDITOR=nvim
alias ls='ls --color=auto' ll='ls -lah' vim=nvim limpiar-metadatos='mat2 --inplace'
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[[ -n $DISPLAY && $SHLVL -le 2 ]] && fastfetch
