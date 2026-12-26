# Key bindings, small line-editor helpers and the terminal title.

bindkey -e      # emacs-style editing at the prompt (Ctrl-A, Ctrl-E, Ctrl-R ...)

# Up / Down search history for commands starting with what is already typed.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
for _key in '^[[A' '^[OA'; do bindkey "$_key" up-line-or-beginning-search; done
for _key in '^[[B' '^[OB'; do bindkey "$_key" down-line-or-beginning-search; done

# Home, End, Delete, Ctrl-arrows, Shift-Tab: terminals disagree on the codes.
for _key in '^[[H' '^[OH' '^[[1~'; do bindkey "$_key" beginning-of-line; done
for _key in '^[[F' '^[OF' '^[[4~'; do bindkey "$_key" end-of-line; done
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[Z' reverse-menu-complete
bindkey ' ' magic-space                 # expand !! and friends on space
bindkey '^X^E' edit-command-line        # edit the current command in $EDITOR
unset _key

# -- Esc Esc: put sudo in front of the command (or take it off again) ----------

_dot_sudo_toggle() {
    [[ -n $BUFFER ]] || zle .up-history
    if [[ $BUFFER == sudo\ * ]]; then
        BUFFER=${BUFFER#sudo }
    else
        BUFFER="sudo $BUFFER"
    fi
    CURSOR=$#BUFFER
}
zle -N _dot_sudo_toggle
bindkey '\e\e' _dot_sudo_toggle

# -- Ctrl-O: copy the command being typed to the clipboard ---------------------

_dot_copy_buffer() { print -rn -- "$BUFFER" | _dot_clip }
zle -N _dot_copy_buffer
bindkey '^O' _dot_copy_buffer

# -- Alt-Left / Alt-Right / Alt-Up: back, forward and up through directories ---

typeset -ga _dot_dir_back _dot_dir_forward
_dot_dir_record() {
    _dot_dir_back+=("$OLDPWD")
    _dot_dir_forward=()
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _dot_dir_record

_dot_dir_go() {
    local target hook
    case $1 in
        back)
            (( $#_dot_dir_back )) || return 0
            target=$_dot_dir_back[-1]
            _dot_dir_back[-1]=()
            _dot_dir_forward+=("$PWD")
            ;;
        forward)
            (( $#_dot_dir_forward )) || return 0
            target=$_dot_dir_forward[-1]
            _dot_dir_forward[-1]=()
            _dot_dir_back+=("$PWD")
            ;;
        up)
            [[ $PWD != / ]] || return 0
            target=${PWD:h}
            _dot_dir_back+=("$PWD")
            _dot_dir_forward=()
            ;;
    esac
    # -q: skip the chpwd hooks, so this move is not recorded as a new step
    builtin cd -q -- "$target" 2>/dev/null || return 0
    for hook in $precmd_functions; do $hook; done
    zle .reset-prompt
}
_dot_dir_back_widget()    { _dot_dir_go back }
_dot_dir_forward_widget() { _dot_dir_go forward }
_dot_dir_up_widget()      { _dot_dir_go up }
zle -N _dot_dir_back_widget
zle -N _dot_dir_forward_widget
zle -N _dot_dir_up_widget
for _key in '^[[1;3D' '^[^[[D'; do bindkey "$_key" _dot_dir_back_widget; done
for _key in '^[[1;3C' '^[^[[C'; do bindkey "$_key" _dot_dir_forward_widget; done
for _key in '^[[1;3A' '^[^[[A'; do bindkey "$_key" _dot_dir_up_widget; done
unset _key

# -- terminal title: the folder at the prompt, the command while it runs -------

if [[ $TERM != (dumb|linux) ]]; then
    _dot_title_precmd()  { print -Pn '\e]2;%~\a' }
    _dot_title_preexec() { printf '\e]2;%s\a' "${${1%%$'\n'*}[1,80]}" }
    add-zsh-hook precmd _dot_title_precmd
    add-zsh-hook preexec _dot_title_preexec
fi

# -- "command not found" suggestions, where the system provides them -----------

[[ -r /etc/zsh_command_not_found ]] && source /etc/zsh_command_not_found
