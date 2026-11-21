# mv ~/.zshrc ~/.config/nvim/zshrc
# ln -s ~/.config/nvim/.zshrc ~/.zshrc
# ln -s "$HOME/.config/nvim/.zshrc.d" "$HOME/.zshrc.d"


# curl -sSL https://github.com/zthxxx/jovial/raw/master/installer.sh | sudo -E bash -s ${USER:=whoami}
# brew install zsh-autocomplete
# git clone --depth 1 -- https://github.com/marlonrichert/zsh-autocomplete.git $ZSH_CUSTOM/plugins/zsh-autocomplete
# sudo scutil --set HostName macbookpro
# or use source ~/.config/nvim/zshrc_mac

# export TERM='xterm-256color'
export TERM="xterm-256color"
export EDITOR='vim'
export VISUAL='vim'

alias nv='nvim'
alias v='vim'
alias py3='python3'

DISABLE_AUTO_UPDATE="true"


# History configuration
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt EXTENDED_HISTORY

eval "$(/usr/local/bin/brew shellenv)"

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="jovial"

plugins=(
  git
  zsh-autocomplete
)

source $ZSH/oh-my-zsh.sh

# plugin zsh
for file in "$HOME/.zshrc.d"/*.zsh; do
    [ -r "$file" ] && source "$file"
done


export HOMEBREW_NO_AUTO_UPDATE=true
export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=true
# unalias nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
# alias nvm="unalias nvm; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; nvm $@"

export PATH=~/.local/bin/:$PATH
eval "$(rbenv init - --no-rehash zsh)"
export PATH="/usr/local/opt/openjdk/bin:$PATH"

export PATH=$PATH:$HOME/go/bin
# eval "$(zoxide init zsh)"



export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$HOME/Library/Android/sdk/tools:$HOME/Library/Android/sdk/platform-tools:${PATH}"

# export PATH="/usr/local/opt/go@1.22/bin:$PATH"
export PATH="/Users/mac/binapp:$PATH"
export PATH="/Users/mac/bin/flutter/bin:$PATH"
export PATH="/Applications/MAMP/Library/bin:$PATH"

export PATH="$PATH:/Applications/Xcode.app/Contents/Developer/usr/bin"


test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"


#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

export PATH="/usr/local/opt/postgresql@15/bin:$PATH"

# bun completions
[ -s "/Users/mac/.bun/_bun" ] && source "/Users/mac/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"


# brew install openjdk@17
export JAVA_HOME="/usr/local/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"

# Added by Antigravity
export PATH="/Users/mac/.antigravity/antigravity/bin:$PATH"

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

. "$HOME/.local/bin/env"
export PATH=/opt/nvim-0.10.4/bin:$PATH

# opencode
export PATH=/Users/mac/.opencode/bin:$PATH



claude-account1() {
    local tok="$HOME/.claude-account1/.oauth_token"
    if [[ -r $tok ]]; then
        CLAUDE_CODE_OAUTH_TOKEN="$(<$tok)" CLAUDE_CONFIG_DIR="$HOME/.claude-account1" claude "$@"
    else
        CLAUDE_CONFIG_DIR="$HOME/.claude-account1" claude "$@"
    fi
}

claude-account2() {
    CLAUDE_CONFIG_DIR="$HOME/.claude-account2" claude "$@"
}

claude-account3() {
    CLAUDE_CONFIG_DIR="$HOME/.claude-account3" claude "$@"
}
