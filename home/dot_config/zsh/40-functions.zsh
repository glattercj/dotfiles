# Small functions that are handier than aliases.

# Create directories and enter the first one.
mkd() {
    (( $# )) || return 1
    mkdir -p -- "$@" && cd -- "$1"
}

# Jump to the top of the current git repository.
groot() {
    local top
    top=$(git rev-parse --show-toplevel 2>/dev/null) || { print -u2 'not in a git repository'; return 1; }
    cd -- "$top"
}

# Print PATH one entry per line.
paths() { print -l -- $path }

# Search shell history.
qh() { grep --color=always -- "$*" "$HISTFILE" | less -RX }

# Search for text under the current directory.
qt() {
    if (( $+commands[rg] )); then
        rg --smart-case --color=always -- "$*" . | less -RX
    else
        grep -ir --color=always -- "$*" . | less -RX
    fi
}

# Delete files matching a pattern under the current directory (default: .DS_Store).
delete-files() {
    find . -type f -name "${1:-.DS_Store}" -ls -delete
}

# Human-readable size for a number of bytes: `hrfs 1048576` -> 1 MB
hrfs() {
    awk -v n="$1" 'BEGIN {
        split("B KB MB GB TB PB", u); i = 1
        if (n + 0 != n) exit 1
        while (n >= 1024 && i < 6) { n /= 1024; i++ }
        if (n == int(n)) printf "%d %s\n", n, u[i]; else printf "%.1f %s\n", n, u[i]
    }'
}

# Show how well a file gzips.
gz() {
    [[ -f $1 ]] || { print -u2 "'$1' is not a file"; return 1; }
    [[ -s $1 ]] || { print -u2 "'$1' is empty"; return 1; }
    local orig gzipped
    orig=$(wc -c < "$1")
    gzipped=$(gzip -c "$1" | wc -c)
    printf '\n original size:   %12s\n' "$(hrfs $orig)"
    printf ' gzipped size:    %12s\n' "$(hrfs $gzipped)"
    printf ' ─────────────────────────────\n'
    printf ' reduction:       %12s [%s%%]\n\n' "$(hrfs $(( orig - gzipped )))" \
        "$(awk -v o=$orig -v g=$gzipped 'BEGIN { printf "%.1f", 100 - g * 100 / o }')"
}

# Print a file as a data: URI.
datauri() {
    [[ -f $1 ]] || { print -u2 "'$1' is not a file"; return 1; }
    local mime
    mime=$(file -b --mime-type "$1")
    [[ $mime == text/* ]] && mime+=';charset=utf-8'
    printf 'data:%s;base64,%s\n' "$mime" "$(base64 < "$1" | tr -d '\n')"
}

# Serve the current directory over HTTP: `server [port]`
server() {
    local port=${1:-8000}
    print "Serving $PWD at http://localhost:$port/  (Ctrl-C to stop)"
    python3 -m http.server "$port" --bind 127.0.0.1
}

# Pick a git branch with fzf and switch to it.
fbr() {
    (( $+commands[fzf] )) || { print -u2 'fzf is not installed'; return 1; }
    local branch
    branch=$(git branch --all --sort=-committerdate --format='%(refname:short)' 2>/dev/null |
        grep -v '/HEAD$' | fzf --height=40% --reverse --prompt='branch ❯ ') || return
    git switch "${branch#origin/}"
}

# -- clipboard -----------------------------------------------------------------

# Copy standard input to the clipboard with whatever this machine has. The
# last resort (OSC 52) asks the terminal itself, which also works over SSH.
_dot_clip() {
    if (( $+commands[pbcopy] )); then pbcopy
    elif [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then wl-copy
    elif [[ -n $DISPLAY ]] && (( $+commands[xclip] )); then xclip -selection clipboard
    elif [[ -n $DISPLAY ]] && (( $+commands[xsel] )); then xsel --clipboard --input
    else printf '\e]52;c;%s\a' "$(base64 | tr -d '\n')" > /dev/tty
    fi
}

# Copy the full path of a file or folder (default: the current folder).
copypath() { print -rn -- "${${1:-.}:a}" | _dot_clip }

# Copy the contents of a file.
copyfile() {
    [[ -f $1 ]] || { print -u2 "copyfile: not a file: $1"; return 1; }
    _dot_clip < "$1"
}

# -- archives ------------------------------------------------------------------

# Unpack any common archive: `x file.tar.gz other.zip`
x() {
    (( $# )) || { print -u2 'usage: x <archive>...'; return 1; }
    local file
    for file in "$@"; do
        [[ -f $file ]] || { print -u2 "x: not a file: $file"; return 1; }
        case ${file:l} in
            *.tar.gz|*.tgz|*.tar.bz2|*.tbz|*.tbz2|*.tar.xz|*.txz|*.tar.zst|*.tzst|*.tar)
                tar -xf "$file" ;;
            *.zip|*.jar|*.whl) unzip -q "$file" ;;
            *.gz)   gunzip -k "$file" ;;
            *.bz2)  bunzip2 -k "$file" ;;
            *.xz)   unxz -k "$file" ;;
            *.zst)  unzstd -k "$file" ;;
            *.7z)   7z x "$file" ;;
            *.rar)  unrar x "$file" ;;
            *.deb)  ar x "$file" ;;
            *)      print -u2 "x: don't know how to unpack: $file"; return 1 ;;
        esac || return
    done
}
