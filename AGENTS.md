# Repository Guidelines

## Project Structure

This repository manages an Arch Linux desktop with Hyprland. GNU Stow maps
`home/` into `$HOME` and `config/` into `~/.config`. Place files at their
intended relative paths. For example, edit `config/hypr/hypr/bindings.lua`
for shortcuts and `config/hypr/hypr/vars.lua` for shared settings.

Keep executable helpers in `config/bin/`, wallpapers in `config/backgrounds/`,
and Neovim plugin definitions in `config/nvim/lua/plugins/`. Add package
dependencies to `install/packages.txt`, one per line. Files under `etc/`
mirror system paths under `/etc`.

## Installation and Local Checks

Run commands from the repository root. There is no separate build step.

- `bash -n install.sh` checks installer syntax. Run it separately on each
  changed Bash script.
- `bash install/packages.sh --dry-run` lists the proposed packages.
- `stow -nv -t "$HOME" home` previews home directory links.
- `stow -nv -t "$HOME/.config" config` previews application links.

**Avoid `./install.sh --dry-run` for previews.** The current `install/stow.sh`
ignores that flag and can change live symlinks. Run `./install.sh` only for
an intentional installation. It installs packages, links dotfiles, copies
system configuration with sudo, and reloads system settings.

## Coding Style and Naming

Match the surrounding file. Use two spaces for Bash installer blocks and
four spaces for Python and Neovim Lua. Use lowercase, hyphenated names for
new command-line helpers and snake_case for Python functions. Keep the
installer convention of `set -euo pipefail` in new Bash installation scripts.

## Testing

Run `(cd config/bin/giga-dictate && python -B -m unittest -v)` for dictation
changes. Keep `test_*.py` beside the implementation and name test methods
`test_*`. The socket test needs permission to bind a local Unix socket.
For desktop changes, reload the affected application and exercise the
changed shortcut, widget, or command.

## Commits and Pull Requests

Follow the short, action-oriented subjects in Git history, such as
`add session plugins in tmux`. Keep unrelated desktop changes separate.
In pull requests, describe the affected applications, installation or reload
steps, and checks performed. Link relevant issues and include screenshots
for visual changes.
