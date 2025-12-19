# Container-optimized ZSH configuration
# For use in DevContainers across Ruby projects

# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Set theme to powerlevel10k
ZSH_THEME="powerlevel10k/powerlevel10k"

# Enable Powerlevel10k instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Oh My Zsh plugins
plugins=(
  git
  docker
  docker-compose
  rails
  ruby
  bundler
  rake
  asdf
  kubectl
  gh
  web-search
  colored-man-pages
  command-not-found
  dirhistory
  history
  sudo
  z
)

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

# Load Powerlevel10k configuration
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Load custom aliases
[[ -f ~/.aliases ]] && source ~/.aliases

# RVM (Ruby Version Manager) - base image uses RVM
if [ -d "/usr/local/rvm" ]; then
  export PATH="/usr/local/rvm/gems/ruby-3.2.4/bin:/usr/local/rvm/rubies/ruby-3.2.4/bin:$PATH"
  export GEM_HOME="/usr/local/rvm/gems/ruby-3.2.4"
  export GEM_PATH="/usr/local/rvm/gems/ruby-3.2.4:/usr/local/rvm/gems/ruby-3.2.4@global"
fi

# History configuration
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

# Editor
export EDITOR='nvim'
export VISUAL='nvim'

# Ruby/Rails optimizations
export RUBY_YJIT_ENABLE=1
export DISABLE_SPRING=1

# Colored ls output
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Better history search with arrow keys
autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
