# Environment for interactive shells.

export PYTHONIOENCODING=UTF-8
export NODE_REPL_HISTORY_SIZE=10000

# less: colours on, no bell, case-insensitive search, don't clear on quit.
export LESS='-R -i -X -F'
export MANPAGER='less -X'

# Coloured man pages: headings in blue, option names and arguments in green.
export LESS_TERMCAP_md=$'\e[1;34m' LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_us=$'\e[32m' LESS_TERMCAP_ue=$'\e[0m'
export GROFF_NO_SGR=1

# Extra tool directories, added only where they exist.
for _dir in /opt/homebrew/opt/libpq/bin /usr/local/opt/libpq/bin "$HOME/.cargo/bin" "$HOME/go/bin"; do
    [[ -d $_dir ]] && path+=("$_dir")
done
unset _dir

# Palette: Monokai on a near-black background, shared by the prompt, fzf and
# the highlighters. Exact colours where the terminal supports them, nearest
# 256-colour otherwise.
typeset -gA DOT_C
autoload -Uz is-at-least
if [[ $COLORTERM == (truecolor|24bit) ]] && is-at-least 5.7; then
    DOT_C=(
        blue '#66d9ef' purple '#ae81ff' green '#a6e22e' red '#f92672'
        yellow '#e6db74' orange '#fd971f' teal '#a1efe4' text '#f8f8f2'
        dim '#75715e' surface '#383838'
    )
else
    DOT_C=(
        blue 81 purple 141 green 148 red 197
        yellow 186 orange 208 teal 122 text 255
        dim 243 surface 237
    )
fi
