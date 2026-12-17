# Fish config. Login env (Homebrew, ~/.zprofile PATH) is inherited when zsh
# hands off to fish in Rex (see the top of zsh/.zshrc).

set -g fish_greeting

# XDG Base Directory
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_STATE_HOME $HOME/.local/state

# PATH (fish_add_path skips missing dirs and duplicates)
set -gx GOPATH $HOME/go
set -gx WASMTIME_HOME $HOME/.wasmtime
fish_add_path -g /opt/homebrew/bin $HOME/.local/bin $GOPATH/bin $HOME/.cargo/bin $WASMTIME_HOME/bin
fish_add_path -g -a $HOME/development/flutter/bin $HOME/.pub-cache/bin

if not status is-interactive
    return
end

# Prompt + tool inits
type -q starship; and starship init fish | source
type -q zoxide; and zoxide init fish | source
type -q direnv; and direnv hook fish | source
type -q uv; and uv generate-shell-completion fish | source
type -q mcfly; and mcfly init fish | source
type -q rbenv; and rbenv init - fish | source
type -q thefuck; and thefuck --alias | source

# Modern replacements (only when installed, so the originals keep working)
type -q bat; and alias cat 'bat --paging=never'
if type -q eza
    alias ls 'eza --icons'
    alias ll 'eza -la --icons --git'
    alias lt 'eza --tree --icons --level=2'
end
type -q dust; and alias du dust
type -q duf; and alias df duf
type -q procs; and alias ps procs
type -q gping; and alias ping gping
type -q rg; and alias grep rg
type -q fd; and alias find fd
type -q sd; and alias sed sd
type -q xh; and alias curl xh
type -q btm; and alias top btm
type -q doggo; and alias dig doggo

# vim -> lvim if present, otherwise nvim
if type -q lvim
    alias vim lvim
else if type -q nvim
    alias vim nvim
end

# Common commands
abbr -a q exit
abbr -a c clear
abbr -a h history
abbr -a o open
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a activate 'source .venv/bin/activate.fish'
abbr -a fishrc 'vim ~/.config/fish/config.fish'

# Git
abbr -a g git
abbr -a gs 'git status'
abbr -a gc 'git commit'
abbr -a gcm 'git commit -m'
abbr -a gcl 'git clone'
abbr -a gst 'git stash'
abbr -a gl 'git log'
abbr -a ga 'git add'
abbr -a gau 'git add -u'
abbr -a gall 'git add .'
abbr -a gcam 'git commit -am'
