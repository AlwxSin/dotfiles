#!/usr/bin/env bash

set -euo pipefail

flags=()
if [[ "${1:-}" == "--dry-run" ]]; then
  flags=(--simulate --verbose)
fi

stow "${flags[@]}" -t "$HOME" home
stow "${flags[@]}" -t "$HOME/.config" config
