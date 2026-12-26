#!/usr/bin/env bash
# Install the dotfiles twice in a throwaway Linux container and check the
# result. Usage: tests/linux.sh [image] [root|user]
#   root  install as root, packages included (default)
#   user  install as an ordinary user with no sudo: packages are skipped
set -euo pipefail

image=${1:-ubuntu:24.04}
mode=${2:-root}
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

docker run --rm -i -e MODE="$mode" -e COLORTERM=truecolor -v "$repo:/repo:ro" "$image" bash -s <<'CONTAINER'
set -euo pipefail

if command -v apt-get >/dev/null; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq >/dev/null
    apt-get install -y -qq --no-install-recommends curl git ca-certificates zsh >/dev/null
elif command -v dnf >/dev/null; then
    dnf install -y -q curl git zsh util-linux >/dev/null
elif command -v pacman >/dev/null; then
    pacman -Sy --noconfirm --needed curl git zsh >/dev/null
fi

cp -r /repo /tmp/repo
run='bash -c'
if [ "$MODE" = user ]; then
    useradd -m tester
    chown -R tester /tmp/repo
    run='su tester -s /bin/bash -c'
fi

script='
set -euo pipefail
cd ~
echo "export KEEP_ME=1" > ~/.zshrc
export DOTFILES_REPO=file:///tmp/repo

echo "=== first run"
bash /tmp/repo/install.sh
echo "=== second run"
bash /tmp/repo/install.sh | tee /tmp/second.log

fail() { echo "FAIL: $*" >&2; exit 1; }
grep -q "up to date" /tmp/second.log || fail "second run changed files"
grep -q "✖" /tmp/second.log && fail "second run reported a failure"
grep -q KEEP_ME ~/.dotfiles-backup/*/.zshrc || fail "existing .zshrc was not backed up"
[ -r ~/.config/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ] || fail "zsh plugins missing"
[ -e ~/.oh-my-zsh ] && fail "oh-my-zsh should not be installed"
if command -v ssh-keygen >/dev/null; then [ -f ~/.ssh/id_ed25519.pub ] || fail "ssh key missing"; fi
errors=$(zsh -ic exit 2>&1 | grep -v "can.t change option: zle" || true)
[ -z "$errors" ] || fail "zsh printed on startup: $errors"
zsh -ic "whence mkd x copypath >/dev/null && alias gs >/dev/null" 2>/dev/null || fail "functions or aliases missing"
zsh -ic "whence compdef _dot_sudo_toggle >/dev/null" 2>/dev/null || fail "completion or key helpers missing"
bash -ic exit 2>&1 | grep -qi "error\|not found" && fail "bash startup error"
~/.local/bin/dot doctor
echo "PASS ($MODE)"
'
$run "$script"
CONTAINER
