alias cat='bat'
alias caat='/usr/bin/cat'

# --icons takes an optional value since eza 0.18 — bare `--icons` swallows the
# next arg as its WHEN value, so `ls dir` dies. Always pin it with `=`.
alias ls='eza --icons=auto'
alias la='eza -lah --icons=auto'
# Tree view
alias tree='eza --tree --icons=auto'

# Real grep, not rg: rg redefines -r as --replace and -E as --encoding, and
# silently skips .gitignore'd + dotfiles. Use `rg` by name for recursive search.
# No -r here: with -r and no file operand grep reads cwd instead of stdin, which
# silently breaks every `... | grep`.
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias df='df -h'

alias g='git'
alias h='hstr'

alias lg='lazygit'

alias k8s='kubectl'
alias kctx='kubectl config use-context'

# alias golangci-lint='$GOPATH/bin/golangci-lint --exclude-files=.local'
alias c='claude'
alias cc='claude -c'
alias cr='claude -r'
alias cx='TMPDIR="$HOME/.cache/codex-tmp" codex'
alias cxr='TMPDIR="$HOME/.cache/codex-tmp" codex resume'
alias cxc='TMPDIR="$HOME/.cache/codex-tmp" codex resume --last'
