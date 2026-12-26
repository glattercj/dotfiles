# Settings for interactive tools and the three zsh plugins. Everything is
# guarded, so a missing tool costs nothing.

# -- fzf -----------------------------------------------------------------------

if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border=rounded --info=inline \
--color=fg:$DOT_C[text],hl:$DOT_C[red],fg+:$DOT_C[text],bg+:$DOT_C[surface],hl+:$DOT_C[red] \
--color=info:$DOT_C[purple],prompt:$DOT_C[purple],pointer:$DOT_C[orange],marker:$DOT_C[green] \
--color=spinner:$DOT_C[orange],header:$DOT_C[dim],border:$DOT_C[dim]"

    if (( $+commands[fd] )); then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
        export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    fi
    (( $+commands[bat] )) &&
        export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    (( $+commands[eza] )) &&
        export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"

    # Key bindings (Ctrl-R history, Ctrl-T files, Alt-C directories). Newer
    # fzf prints its own setup, which is cached; older packages ship files.
    # Skipped when there is no terminal to bind keys in (scripts, tests).
    if [[ -t 0 && -o zle ]]; then
        if _dot_generate "$_dot_cache/fzf.zsh" fzf --zsh; then
            source "$_dot_cache/fzf.zsh"
        else
            for _dot_file in /usr/share/doc/fzf/examples/{key-bindings,completion}.zsh \
                /usr/share/fzf/{key-bindings,completion}.zsh /usr/share/fzf/shell/key-bindings.zsh; do
                [[ -r $_dot_file ]] && source "$_dot_file"
            done
            unset _dot_file
        fi
    fi
fi

# -- zoxide: `z part-of-a-folder-name` jumps to a folder you have visited ------

_dot_generate "$_dot_cache/zoxide.zsh" zoxide init zsh && source "$_dot_cache/zoxide.zsh"

# -- the three zsh plugins -------------------------------------------------------

_dot_load_plugins() {
    local plugins="$XDG_CONFIG_HOME/zsh/plugins"

    # Tab completion through fzf. Must load before the other two plugins.
    if (( $+commands[fzf] )) && [[ -r $plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
        source "$plugins/fzf-tab/fzf-tab.plugin.zsh"
        zstyle ':completion:*' menu no
        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':completion:*:git-checkout:*' sort false
        zstyle ':fzf-tab:*' use-fzf-default-opts yes
        zstyle ':fzf-tab:*' switch-group '<' '>'
        (( $+commands[eza] )) &&
            zstyle ':fzf-tab:complete:(cd|z):*' fzf-preview 'eza -1 --color=always $realpath'
    fi

    # Autosuggestions: grey text completing from history, → accepts.
    if [[ -r $plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
        ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$DOT_C[dim]"
        ZSH_AUTOSUGGEST_STRATEGY=(history completion)
        ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=80
        source "$plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
        # our own widgets rewrite the line, so the old suggestion must go
        ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(_dot_sudo_toggle _dot_dir_back_widget
            _dot_dir_forward_widget _dot_dir_up_widget)
    fi

    # Syntax highlighting: must be the last plugin loaded.
    if [[ -r $plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
        typeset -gA ZSH_HIGHLIGHT_STYLES
        ZSH_HIGHLIGHT_STYLES=(
            command            "fg=$DOT_C[blue]"
            builtin            "fg=$DOT_C[blue]"
            function           "fg=$DOT_C[blue]"
            alias              "fg=$DOT_C[blue]"
            precommand         "fg=$DOT_C[blue],italic"
            reserved-word      "fg=$DOT_C[purple]"
            unknown-token      "fg=$DOT_C[red]"
            single-quoted-argument "fg=$DOT_C[green]"
            double-quoted-argument "fg=$DOT_C[green]"
            dollar-quoted-argument "fg=$DOT_C[green]"
            single-hyphen-option   "fg=$DOT_C[orange]"
            double-hyphen-option   "fg=$DOT_C[orange]"
            globbing           "fg=$DOT_C[teal]"
            redirection        "fg=$DOT_C[purple]"
            commandseparator   "fg=$DOT_C[purple]"
            comment            "fg=$DOT_C[dim]"
            path               "fg=$DOT_C[text],underline"
        )
        source "$plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    fi
}

# The plugins only matter once you start typing, so load them just after the
# first prompt is on screen instead of before it. Set DOT_ZSH_DEFER=0 in
# ~/.zshenv to load them up front.
if [[ -t 0 && -o zle && ${DOT_ZSH_DEFER:-1} != 0 ]]; then
    _dot_load_plugins_deferred() {
        local fd=$1
        zle -F $fd
        exec {fd}<&-
        _dot_load_plugins
        # autosuggestions normally switches itself on at the next prompt
        (( $+functions[_zsh_autosuggest_start] )) && _zsh_autosuggest_start
        unfunction _dot_load_plugins _dot_load_plugins_deferred
    }
    zle -N _dot_load_plugins_deferred
    exec {_dot_defer_fd}</dev/null
    zle -F -w $_dot_defer_fd _dot_load_plugins_deferred
    unset _dot_defer_fd
else
    _dot_load_plugins
    unfunction _dot_load_plugins
fi
