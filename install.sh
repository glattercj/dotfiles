#!/usr/bin/env bash
# Set up these dotfiles on a new machine, or refresh them on an existing one.
#
#   curl -fsSL https://raw.githubusercontent.com/glattercj/dotfiles/main/install.sh | bash
#
# Works on macOS and Linux, never asks questions, and is safe to run again.
# Everything lives inside main() so a partial download can never run.
set -euo pipefail

main() {
    local repo=${DOTFILES_REPO:-glattercj} bin_dir="$HOME/.local/bin"

    export PATH="$bin_dir:$PATH"
    local brew
    for brew in /opt/homebrew/bin /usr/local/bin /home/linuxbrew/.linuxbrew/bin; do
        [ -x "$brew/brew" ] && PATH="$brew:$PATH"
    done

    if ! command -v chezmoi >/dev/null 2>&1; then
        printf 'Installing chezmoi into %s\n' "$bin_dir"
        mkdir -p "$bin_dir"
        if command -v curl >/dev/null 2>&1; then
            sh -c "$(curl -fsSL https://get.chezmoi.io)" -- -b "$bin_dir" >/dev/null
        elif command -v wget >/dev/null 2>&1; then
            sh -c "$(wget -qO- https://get.chezmoi.io)" -- -b "$bin_dir" >/dev/null
        else
            echo 'install.sh: curl or wget is required' >&2
            exit 1
        fi
    fi

    local source_dir
    if source_dir=$(chezmoi source-path 2>/dev/null) && [ -d "$source_dir" ]; then
        # Already set up: bring it up to date.
        chezmoi init </dev/null
        exec bash "$source_dir/dot_local/bin/executable_dot" update </dev/null
    fi

    printf 'Fetching dotfiles\n'
    chezmoi init "$repo" </dev/null >/dev/null 2>&1 || chezmoi init "$repo" </dev/null
    source_dir=$(chezmoi source-path)
    exec bash "$source_dir/dot_local/bin/executable_dot" apply </dev/null
}

main "$@"
