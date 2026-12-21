# If you come from bash you might have to change your $PATH.
export PATH=$HOME/bin:$HOME/.config/bin:$HOME/.local/bin:/usr/local/bin:$PATH
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"
# mason downloads a lot of tools, don't need to install them separately
export PATH=$PATH:$HOME/.local/share/nvim/mason/bin
export PATH=$PATH:$HOME/.cargo/bin

# ggovm handle this, do not edit
# export PATH=$PATH:$(go env GOPATH)/bin
# export GOPATH=$(go env GOPATH)

export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

fpath=(~/.zsh/completions $fpath)

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="dd.mm.yyyy"
HISTSIZE=10000
SAVEHIST=10000
setopt extended_history       # record timestamp of command in HISTFILE
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_verify            # show command with history expansion to user before running it
setopt inc_append_history     # add commands to HISTFILE in order of execution
setopt share_history          # share command history data
export HISTFILE=~/.zsh_history

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

###### PLUGINS
###### ZCOMET
# Clone zcomet if necessary
if [[ ! -f ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh ]]; then
  command git clone https://github.com/agkozak/zcomet.git ${ZDOTDIR:-${HOME}}/.zcomet/bin
fi

source ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh

# libs should go first as plugins can rewrite smth
zcomet load ohmyzsh lib completion.zsh
zcomet load ohmyzsh lib directories.zsh
zcomet load ohmyzsh lib key-bindings.zsh

zcomet load ohmyzsh plugins/gitfast
zcomet load ohmyzsh plugins/direnv
zcomet load ohmyzsh plugins/fzf
zcomet load ohmyzsh plugins/golang
zcomet load MichaelAquilina/zsh-you-should-use

zcomet load zdharma-continuum/fast-syntax-highlighting
zcomet load zsh-users/zsh-autosuggestions

zcomet load aloxaf/fzf-tab
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup

zcomet compinit

###### PROMT
_omp_cache="${ZSH_CACHE_DIR}/omp_init.zsh"
if [[ ! -f "$_omp_cache" || ~/.config/alwx_shell/omp-zen.toml -nt "$_omp_cache" ]]; then
  oh-my-posh init zsh --config ~/.config/alwx_shell/omp-zen.toml >| "$_omp_cache"
fi
source "$_omp_cache"

###### LAZY LOAD
kubectl() {
  unfunction kubectl
  source <(command kubectl completion zsh)
  kubectl "$@"
}

helm() {
  unfunction helm
  source <(command helm completion zsh)
  helm "$@"
}

werf() {
  unfunction werf
  [[ -x "$HOME/bin/trdl" ]] && source "$($HOME/bin/trdl use werf 2 stable)"
  werf "$@"
}

docker() {
  unfunction docker
  # guard: snapshotted shells (Claude Code) carry funcs but not the ZCOMET assoc array
  typeset -p ZCOMET &>/dev/null && zcomet load ohmyzsh plugins/docker
  command docker "$@"
}

# MY ENVS
source "$HOME/.config/alwx_shell/env.sh"

# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

###### KEY BINDINGS
bindkey -s '^[f' "tmux-sessionizer\n"
bindkey -s '^[a' "claude-sessionizer\n"
bindkey -s '^[x' "codex-sessionizer\n"
# Ctrl+Shift+L (mapped to Ctrl+_ in kitty.conf): tmux's vim-tmux-navigator
# plugin hijacks plain Ctrl+L for pane navigation, so clear-screen needs its own key
bindkey '^_' clear-screen

# The next line updates PATH for the govm binary.
export PATH=$PATH:$HOME/.govm/bin

# The next lines are added by govm
export GOROOT=/home/alwx/.govm/go
export GOPATH=$HOME/go
# govm go must win over transient /usr/bin/go (pacman installs go as a
# makedep and removes it after — otherwise which go depends on the weather)
export PATH=$GOROOT/bin:$PATH
# End of govm path

[[ "$PATH" == *"$HOME/bin:"* ]] || export PATH="$HOME/bin:$PATH"


! { which flint | grep -qsE "^/home/alwx/.trdl/"; } && [[ -x "$HOME/bin/trdl" ]] && source $("$HOME/bin/trdl" use flint "2")

# >>> Codex installer >>>
export PATH="/home/alwx/.local/bin:$PATH"
# <<< Codex installer <<<

# kimi-code
export PATH="/home/alwx/.kimi-code/bin:$PATH"
