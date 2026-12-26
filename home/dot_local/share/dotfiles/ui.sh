# shellcheck shell=bash
# Shared output helpers for the installer, the `dot` command and the
# chezmoi scripts. Source this file; it defines functions only.
#
# Warnings and failures are tallied in $DOT_STATUS_FILE (when set) so the
# caller can print one summary at the end.

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    if [ "${COLORTERM:-}" = truecolor ] || [ "${COLORTERM:-}" = 24bit ]; then
        ui_c_head=$'\033[38;2;174;129;255m' # purple
        ui_c_dim=$'\033[38;2;117;113;94m'   # comment grey
        ui_c_warn=$'\033[38;2;230;219;116m' # yellow
        ui_c_fail=$'\033[38;2;249;38;114m'  # red
        ui_c_done=$'\033[38;2;166;226;46m'  # green
    else
        ui_c_head=$'\033[38;5;141m'
        ui_c_dim=$'\033[38;5;243m'
        ui_c_warn=$'\033[38;5;186m'
        ui_c_fail=$'\033[38;5;197m'
        ui_c_done=$'\033[38;5;148m'
    fi
    ui_c_off=$'\033[0m'
    ui_tty=1
else
    ui_c_head='' ui_c_dim='' ui_c_warn='' ui_c_fail='' ui_c_done='' ui_c_off=''
    ui_tty=0
fi

ui_mark() {
    [ -n "${DOT_STATUS_FILE:-}" ] && printf '%s\n' "$1" >>"$DOT_STATUS_FILE"
    return 0
}

# ui_header "Section"
ui_header() { printf '\n%s%s%s\n' "$ui_c_head" "$1" "$ui_c_off"; }

# ui_ok "what happened" ["detail"]
ui_ok() {
    printf '%s  ✔ %s%s%s\n' "$ui_c_dim" "$1" "${2:+  $2}" "$ui_c_off"
}

# ui_warn "what happened" ["detail"]
ui_warn() {
    printf '%s  ! %s%s%s%s%s\n' "$ui_c_warn" "$1" "$ui_c_off" "$ui_c_dim" "${2:+  $2}" "$ui_c_off"
    ui_mark W
}

# ui_fail "what happened" ["detail"]
ui_fail() {
    printf '%s  ✖ %s%s%s%s%s\n' "$ui_c_fail" "$1" "$ui_c_off" "$ui_c_dim" "${2:+  $2}" "$ui_c_off"
    ui_mark F
}

# ui_note "dim text"
ui_note() { printf '%s  %s%s\n' "$ui_c_dim" "$1" "$ui_c_off"; }

# ui_run "label" command [args...]
# Runs the command quietly. Prints ✔ on success; on failure prints ✖ with the
# last line of output and keeps the full log.
ui_run() {
    local label=$1 log rc=0
    shift
    log=$(mktemp "${TMPDIR:-/tmp}/dot.XXXXXX")
    [ "$ui_tty" = 1 ] && printf '%s  … %s%s' "$ui_c_dim" "$label" "$ui_c_off"
    "$@" >"$log" 2>&1 </dev/null || rc=$?
    [ "$ui_tty" = 1 ] && printf '\r\033[K'
    if [ "$rc" = 0 ]; then
        ui_ok "$label"
        rm -f "$log"
    else
        ui_fail "$label" "$(tail -n 1 "$log" | cut -c1-80) (log: $log)"
    fi
    return "$rc"
}

ui_has() { command -v "$1" >/dev/null 2>&1; }
