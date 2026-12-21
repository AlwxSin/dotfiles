function grnr() {
    git fetch origin --prune || return
    git for-each-ref --format='%(refname:short) %(upstream:track) %(worktreepath)' refs/heads \
        | awk '$2 == "[gone]" {print $1, $3}' \
        | while read -r branch wt; do
            # without --force: dirty/locked worktrees and the main one are refused and kept
            if [ -n "$wt" ]; then
                git worktree remove "$wt" || continue
            fi
            git branch -D "$branch"
        done
}

function claude() {
  local hub="/home/alwx/Projects/f/.claude/skills"
  if [[ "$PWD" == /home/alwx/Projects/f/* && -d "$hub" ]]; then
    mkdir -p .claude/skills
    for skill in "$hub"/*/; do
      local name=$(basename "$skill")
      local target=".claude/skills/$name"
      if [[ ! -e "$target" || -L "$target" ]]; then
        ln -sfn "$skill" "$target"
      fi
    done
  fi
  command claude "$@"
}
