# Rex: interactive panes switch to fish right away, before oh-my-zsh, nvm and
# compinit load (they cost 2-3s and fish doesn't use them; fish/config.fish sets
# its own PATH). Skips `zsh -c`/`-i -c` commands and nested shells; set
# REX_ZSH=1 to keep zsh.
[[ -n $REX_BLOCK && -o interactive && -z $ZSH_EXECUTION_STRING && $SHLVL -le 1 && -z $REX_ZSH ]] \
	&& (( $+commands[fish] )) && exec fish -l

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

[[ -d "$HOME/development/flutter/bin" ]] && export PATH="$PATH:$HOME/development/flutter/bin"
export PATH="$PATH":"$HOME/.pub-cache/bin"
export PATH="$PATH":"$HOME/.local/bin"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
#
# ZSH_THEME="robbyrussell"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).
export UPDATE_ZSH_DAYS=13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# Caution: this setting can cause issues with multiline prompts (zsh 5.7.1 and newer seem to work)
# See https://github.com/ohmyzsh/ohmyzsh/issues/5765
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
	git
	docker
	docker-compose
	kubectl
	ansible
	python
	pip
	node
	npm
	yarn
	golang
	rust
	sudo
	extract
	command-not-found
	zsh-autosuggestions
	zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

# XDG Base Directory
export XDG_CONFIG_HOME="$HOME/.config"
export COLIMA_HOME="$HOME/.colima"  # keep existing dir, silences colima XDG warning
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

[[ -d /opt/homebrew/bin ]] && export PATH=/opt/homebrew/bin:$PATH

# Go
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# Rust
export PATH="$HOME/.cargo/bin:$PATH"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
export EDITOR=nvim
export VISUAL=nvim
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="nano ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Modern Unix tool inits (only when installed, e.g. via --extras)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[mcfly] )) && eval "$(mcfly init zsh)"

# Modern replacements (only when installed, so the originals keep working)
(( $+commands[bat] ))    && alias cat='bat --paging=never'
if (( $+commands[eza] )); then
	alias ls='eza --icons'
	alias ll='eza -la --icons --git'
	alias lt='eza --tree --icons --level=2'
fi
(( $+commands[dust] ))   && alias du='dust'
(( $+commands[duf] ))    && alias df='duf'
(( $+commands[procs] ))  && alias ps='procs'
(( $+commands[gping] ))  && alias ping='gping'
(( $+commands[rg] ))     && alias grep='rg'
(( $+commands[fd] ))     && alias find='fd'
(( $+commands[sd] ))     && alias sed='sd'
(( $+commands[xh] ))     && alias curl='xh'
(( $+commands[btm] ))    && alias top='btm'
(( $+commands[doggo] ))  && alias dig='doggo'

# common commands
alias q=exit
alias c=clear
alias h=history
alias cs='clear;ls'
alias p=cat
alias pd='pwd'
alias lsa='ls -a'
alias lsl='ls -l'
alias t='time'
alias k='kill'
alias null='/dev/null'

# directories
alias home='cd ~'
alias root='cd /'
alias desktop='cd ~/Desktop'
alias o=open
alias ..='cd ..'
alias ...='cd ..; cd ..'
alias ....='cd ..; cd ..; cd ..'
alias .....='cd ..; cd ..; cd ..; cd ..'
alias godir='cd ~/go/src/'

# git
alias g='git'
alias gs='git status'
alias gc='git commit'
alias gcm='git commit -m'
alias gcl='git clone'
alias gst='git stash'
alias gl='git log'
alias ga='git add'
alias gau='git add -u'
alias gall='git add .'
alias gcam='git commit -am'

# Git aliases for ignoring and unignoring files
alias git-ignore='git update-index --assume-unchanged'
alias git-unignore='git update-index --no-assume-unchanged'

# list all untracked git branches
alias git-list-untracked='git fetch --prune && git branch -r | awk "{print \$1}" | egrep -v -f /dev/fd/0 <(git branch -vv | grep origin) | awk "{print \$1}"'

# delete all untracked git branches
alias git-delete-untracked='git fetch --prune && git branch -r | awk "{print \$1}" | egrep -v -f /dev/fd/0 <(git branch -vv | grep origin) | awk "{print \$1}" | xargs git branch -d'

# uv
(( $+commands[uv] )) && eval "$(uv generate-shell-completion zsh)"

# program aliases
alias activate='source .venv/bin/activate'

# Shortcuts to vimrc and bashrc
alias vimrc='vim ~/.vimrc'
alias bashrc='vim ~/.bash_profile'
alias loadbash='source ~/.bash_profile'
alias zshrc='vim ~/.zshrc'
alias loadzshrc='source ~/.zshrc'

# vim -> lvim if present, otherwise nvim
if (( $+commands[lvim] )); then
	alias vim='lvim'
elif (( $+commands[nvim] )); then
	alias vim='nvim'
fi

# alias to open goland
[[ -x /usr/local/bin/goland ]] && alias goland='/usr/local/bin/goland'


# ssh
# alias uat=’ssh <insert whatever here>'


# Fallback for an older standalone install; the playbook installs it as an
# oh-my-zsh plugin (loaded via plugins=(... zsh-syntax-highlighting) above).
if [[ ! -d "$ZSH/custom/plugins/zsh-syntax-highlighting" && -f "$HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
	source "$HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

export WASMTIME_HOME="$HOME/.wasmtime"

export PATH="$WASMTIME_HOME/bin:$PATH"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
