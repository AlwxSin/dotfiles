# Claude Code scratch on disk instead of tmpfs /tmp (RAM). Must be in env before claude starts.
export CLAUDE_CODE_TMPDIR="$HOME/.cache/claude-tmp"

# disable Claude telemetry
# export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
export DISABLE_TELEMETRY=1
export DISABLE_ERROR_REPORTING=1
export DO_NOT_TRACK=1
export CLAUDE_CODE_AUTO_CONNECT_IDE=0
