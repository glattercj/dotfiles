# Two-line prompt with no dependencies beyond zsh and git.
#
#   ~/Projects/dotfiles  main !? ⇡1          <- context, shown once
#   ❯                                        <- green, or red after a failure
#
# - user@host appears only over SSH, as root, or inside a container.
# - Git flags: + staged, ! unstaged, ? untracked, $ stashed, ⇡⇣ ahead/behind.
# - Commands slower than 5 seconds show how long they took.
# - Once a command runs, its prompt collapses to a single ❯ line.
#
# Set DOT_PROMPT_GIT=0 in ~/.zshrc.local to skip git status (huge repos).

setopt prompt_subst
zmodload zsh/datetime
autoload -Uz add-zsh-hook is-at-least

typeset -g _dot_cmd_start=0
typeset -g _dot_git_stash_flag=unknown

_dot_prompt_git() {
    [[ ${DOT_PROMPT_GIT:-1} == 0 ]] && return
    (( $+commands[git] )) || return

    # One git call per prompt; it fails fast outside a repository.
    local out
    out=$(command git status --porcelain=v2 --branch $_dot_git_stash_flag 2>/dev/null) || return

    local line branch oid ahead=0 behind=0
    local staged= unstaged= untracked= stashed=
    for line in "${(@f)out}"; do
        case $line in
            '# branch.head '*) branch=${line#\# branch.head } ;;
            '# branch.oid '*)  oid=${line#\# branch.oid } ;;
            '# branch.ab '*)
                ahead=${${line#\# branch.ab +}% -*}
                behind=${line##* -}
                ;;
            '# stash '*) stashed='$' ;;
            [12u]' '*)
                [[ ${line[3]} != . ]] && staged='+'
                [[ ${line[4]} != . ]] && unstaged='!'
                ;;
            '? '*) untracked='?' ;;
        esac
    done
    [[ $branch == '(detached)' ]] && branch=${oid[1,7]}

    local flags=$staged$unstaged$untracked$stashed arrows=
    (( ahead > 0 ))  && arrows+="⇡$ahead"
    (( behind > 0 )) && arrows+="${arrows:+ }⇣$behind"

    # % is doubled so branch names can never be read as prompt escapes.
    print -rn -- "  %F{$DOT_C[purple]}${branch//\%/%%}%f"
    [[ -n $flags ]]  && print -rn -- " %F{$DOT_C[yellow]}$flags%f"
    [[ -n $arrows ]] && print -rn -- " %F{$DOT_C[orange]}$arrows%f"
}

_dot_prompt_context() {
    # Who and where, only when it is not simply "me, on this machine".
    if [[ -n $SSH_CONNECTION || -n $SSH_TTY || $EUID == 0 || -e /.dockerenv || -e /run/.containerenv ]]; then
        print -rn -- "%F{$DOT_C[yellow]}%n@%m%f  "
    fi
}

_dot_prompt_duration() {
    local s=$1
    (( s < 5 )) && return
    local out=
    (( s >= 3600 )) && out+="$(( s / 3600 ))h "
    (( s >= 60 ))   && out+="$(( s % 3600 / 60 ))m "
    out+="$(( s % 60 ))s"
    print -rn -- "  %F{$DOT_C[dim]}$out%f"
}

_dot_preexec() { _dot_cmd_start=$EPOCHSECONDS }

_dot_precmd() {
    # --show-stash needs git 2.35: check once per shell, here rather than in
    # _dot_prompt_git, which runs in a subshell and cannot remember it.
    if [[ $_dot_git_stash_flag == unknown ]]; then
        _dot_git_stash_flag=
        local -a git_version
        (( $+commands[git] )) && git_version=( $(command git --version 2>/dev/null) )
        [[ -n $git_version[3] ]] && is-at-least 2.35 $git_version[3] && _dot_git_stash_flag=--show-stash
    fi

    local elapsed=0
    if (( _dot_cmd_start > 0 )); then
        elapsed=$(( EPOCHSECONDS - _dot_cmd_start ))
        _dot_cmd_start=0
    fi

    local top="$(_dot_prompt_context)%F{$DOT_C[blue]}%(5~|…/%3~|%~)%f"
    [[ -n $VIRTUAL_ENV ]] && top+="  %F{$DOT_C[teal]}${VIRTUAL_ENV:t}%f"
    top+="$(_dot_prompt_git)$(_dot_prompt_duration $elapsed)"

    PROMPT=$'\n'"$top"$'\n'"%(?.%F{$DOT_C[green]}.%F{$DOT_C[red]})❯%f "
    RPROMPT=
}

# Collapse the prompt of a command that has just been entered.
_dot_line_finish() {
    PROMPT="%F{$DOT_C[green]}❯%f "
    zle .reset-prompt
}

add-zsh-hook preexec _dot_preexec
add-zsh-hook precmd _dot_precmd
zle -N zle-line-finish _dot_line_finish

PROMPT2="%F{$DOT_C[dim]}…%f "
