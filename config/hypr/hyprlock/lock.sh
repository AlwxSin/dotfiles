#!/bin/sh
# Lid, keyboard and idle events can arrive together.
exec 9>"${XDG_RUNTIME_DIR:?}/hyprlock.lock"
flock -n 9 || exit 0
pidof -q hyprlock && exit 0

hyprctl switchxkblayout all 0
"$HOME/.config/hypr/hyprlock/random_background.sh"
exec hyprlock
