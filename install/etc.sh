#!/usr/bin/env bash

set -euo pipefail

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

ETC_DIR="$(cd "$(dirname "$0")/../etc" && pwd)"

echo " Installing system configs from $ETC_DIR"
[[ "$DRY_RUN" == true ]] && echo "󱑒 Dry run mode enabled"

while IFS= read -r f; do
  dst="/etc/${f#"$ETC_DIR"/}"
  if [[ "$DRY_RUN" == true ]]; then
    echo " Would install $dst"
  else
    echo " $dst"
    sudo install -Dm644 "$f" "$dst"
  fi
done < <(find "$ETC_DIR" -type f)

if [[ "$DRY_RUN" == false ]]; then
  echo ""
  echo " Applying: sysctl --system && systemctl daemon-reload && systemd-hwdb update && udevadm reload+trigger"
  sudo sysctl --system >/dev/null
  sudo systemctl daemon-reload
  sudo systemd-hwdb update
  # trigger without a prior reload silently uses the old rules
  sudo udevadm control --reload
  sudo udevadm trigger --action=add --subsystem-match=platform-profile
fi
