#!/usr/bin/env bash
# Remove symlinks left by the previous, symlink-based version of these
# dotfiles (they point into a checkout's src/ folder). Only links are
# removed; the files they pointed at are untouched. Safe to run every time.
set -u

for link in "$HOME"/.[!.]*; do
    [ -L "$link" ] || continue
    case "$(readlink "$link")" in
        */src/shell/* | */src/git/* | */src/vim/* | */src/tmux | */src/tmux/*)
            rm -f "$link"
            ;;
    esac
done
exit 0
