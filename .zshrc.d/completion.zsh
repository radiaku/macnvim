# Tab completion with a highlighted, arrow-key navigable menu
zmodload zsh/complist
# Skip if something else (e.g. oh-my-zsh) already set completion up
(( $+functions[compdef] )) || { autoload -Uz compinit && compinit }

# Highlight the current choice in the menu
zstyle ':completion:*' menu select

# Shift-Tab moves backwards through the menu
bindkey -M menuselect '^[[Z' reverse-menu-complete
