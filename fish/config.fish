# Fish config. Login env (Homebrew, ~/.zprofile PATH) is inherited when zsh
# hands off to fish in Rex (see the top of zsh/.zshrc).
# Plugins are managed by Fisher from fish/fish_plugins: run `fisher update`
# after editing it. They fill in for the oh-my-zsh plugins in zsh/.zshrc.

set -g fish_greeting

# XDG Base Directory
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_STATE_HOME $HOME/.local/state

# Colima: keep using existing ~/.colima (silences XDG_CONFIG_HOME warning)
set -gx COLIMA_HOME $HOME/.colima

# PATH (fish_add_path skips missing dirs and duplicates)
set -gx GOPATH $HOME/go
set -gx WASMTIME_HOME $HOME/.wasmtime
fish_add_path -g /opt/homebrew/bin $HOME/.local/bin $GOPATH/bin $HOME/.cargo/bin $WASMTIME_HOME/bin
fish_add_path -g -a $HOME/development/flutter/bin $HOME/.pub-cache/bin

# Node from nvm (newest installed): zsh used to put it on PATH by loading nvm.sh
set -l node_bins $HOME/.nvm/versions/node/*/bin
set -q node_bins[1]; and fish_add_path -g $node_bins[-1]

if not status is-interactive
    return
end

# Prompt + tool inits
if type -q starship
    starship init fish | source
    enable_transience # collapse past prompts to ❯, like p10k's transient prompt
end
type -q zoxide; and zoxide init fish | source
type -q direnv; and direnv hook fish | source
type -q uv; and uv generate-shell-completion fish | source
type -q mcfly; and mcfly init fish | source
type -q rbenv; and rbenv init - fish | source
type -q thefuck; and thefuck --alias | source

# Syntax highlighting is built into fish; these match zsh-syntax-highlighting's
# defaults (green commands, red unknown, yellow quotes/keywords) and
# zsh-autosuggestions' grey suggestion.
set -g fish_color_normal normal
set -g fish_color_command green
set -g fish_color_keyword yellow
set -g fish_color_error red
set -g fish_color_param normal
set -g fish_color_option cyan
set -g fish_color_quote yellow
set -g fish_color_escape cyan
set -g fish_color_operator normal
set -g fish_color_end normal
set -g fish_color_redirection magenta
set -g fish_color_comment brblack
set -g fish_color_valid_path --underline
set -g fish_color_autosuggestion brblack
set -g fish_color_selection --background=brblack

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

# Default editor (yazi and others open files with $EDITOR)
set -gx EDITOR nvim
set -gx VISUAL nvim

# vim -> lvim if present, otherwise nvim
if type -q lvim
    alias vim lvim
else if type -q nvim
    alias vim nvim
end

# oh-my-zsh `sudo`: Esc Esc toggles sudo on the command line (Alt+S also works)
bind escape,escape 'fish_commandline_prepend sudo'

# oh-my-zsh `nvm`: run the bash nvm in ~/.nvm (shared with zsh) through bass
if test -s $HOME/.nvm/nvm.sh
    function nvm --description 'Node Version Manager (bash nvm via bass)'
        bass source $HOME/.nvm/nvm.sh --no-use ';' nvm $argv
    end
end

# oh-my-zsh `extract`
function extract --description 'Extract archives by extension'
    for f in $argv
        switch $f
            case '*.tar' '*.tar.*' '*.tgz' '*.tbz' '*.tbz2' '*.txz' '*.tzst'
                tar -xf $f
            case '*.zip' '*.jar' '*.whl'
                unzip $f
            case '*.gz'
                gunzip -k $f
            case '*.bz2'
                bunzip2 -k $f
            case '*.xz'
                unxz -k $f
            case '*.zst'
                unzstd $f
            case '*.rar'
                unrar x $f
            case '*.7z'
                7z x $f
            case '*'
                echo "extract: unsupported archive: $f" >&2
                return 1
        end
    end
end

# Common commands
abbr -a q exit
abbr -a c clear
abbr -a h history
abbr -a cs 'clear; ls'
abbr -a p cat
abbr -a pd pwd
abbr -a lsa 'ls -a'
abbr -a lsl 'ls -l'
abbr -a t time
abbr -a k kill
abbr -a o open
abbr -a activate 'source .venv/bin/activate.fish'
abbr -a fishrc 'vim ~/.config/fish/config.fish'
abbr -a zshrc 'vim ~/.zshrc'
test -x /usr/local/bin/goland; and abbr -a goland /usr/local/bin/goland

# Directories
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a ..... 'cd ../../../..'
abbr -a home 'cd ~'
abbr -a root 'cd /'
abbr -a desktop 'cd ~/Desktop'
abbr -a godir 'cd ~/go/src/'

# Git: plugin-git (Fisher) adds the oh-my-zsh git aliases; these come after
# it and win, matching the overrides in zsh/.zshrc.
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
abbr -a git-ignore 'git update-index --assume-unchanged'
abbr -a git-unignore 'git update-index --no-assume-unchanged'

# Local branches whose upstream branch was deleted
function git-list-untracked --description 'List branches whose upstream is gone'
    git fetch --prune; or return
    git for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads \
        | string match -r --groups-only '^(\S+) \[gone\]$'
end

function git-delete-untracked --description 'Delete branches whose upstream is gone'
    set -l branches (git-list-untracked)
    set -q branches[1]; and git branch -d $branches
end
