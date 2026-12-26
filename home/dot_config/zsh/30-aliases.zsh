# Aliases. Run `alias` to list them all.

# -- navigation ----------------------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias cd..='cd ..'

# -- everyday ------------------------------------------------------------------

alias :q='exit'
alias q='exit'
alias c='clear'
alias e='${EDITOR:-vim}'
alias g='git'
alias m='man'
alias map='xargs -n1'
alias ipy='ipython'
alias ch='fc -p; : >| "$HISTFILE"; fc -P'      # clear shell history
alias myip='dig +short myip.opendns.com @resolver1.opendns.com'
alias reload='exec zsh'

# -- git (short forms; `g` plus the aliases in ~/.gitconfig also work) ---------

alias gs='git status'
alias ga='git add'
alias gb='git branch'
alias gc='git commit'
alias gd='git diff'
alias gco='git checkout'
alias gpu='git push'
alias gpl='git pull'

# -- modern replacements, used only when installed -----------------------------

if (( $+commands[eza] )); then
    alias ls='eza --group-directories-first'
    alias ll='eza -l --group-directories-first --git'
    alias la='eza -la --group-directories-first --git'
    alias lt='eza --tree --level=2 --group-directories-first'
else
    if [[ $OSTYPE == (darwin|freebsd)* ]]; then
        export CLICOLOR=1
    else
        alias ls='ls --color=auto'
    fi
    alias ll='ls -lh'
    alias la='ls -lAh'
fi
alias grep='grep --color=auto'

(( $+commands[bat] )) && alias cat='bat --paging=never --style=plain'
(( $+commands[lazygit] )) && alias lg='lazygit'

# -- macOS ---------------------------------------------------------------------

if [[ $OSTYPE == darwin* ]]; then
    alias o='open'
    alias ip='myip'
    alias afk='pmset displaysleepnow'
    alias local-ip='ipconfig getifaddr "$(route -n get default 2>/dev/null | awk "/interface/ {print \$2}")"'
    alias clear-dns-cache='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
    alias empty-trash='osascript -e "tell application \"Finder\" to empty trash"'

    alias hide-desktop-icons='defaults write com.apple.finder CreateDesktop -bool false && killall Finder'
    alias show-desktop-icons='defaults write com.apple.finder CreateDesktop -bool true && killall Finder'
    alias hide-hidden-files='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
    alias show-hidden-files='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'

    alias brewd='brew doctor'
    alias brewi='brew install'
    alias brewr='brew uninstall'
    alias brews='brew search'
    alias brewu='brew update && brew upgrade && brew cleanup'
    alias u='sudo softwareupdate --install --all; brew update && brew upgrade && brew cleanup'
fi

# -- Linux ---------------------------------------------------------------------

if [[ $OSTYPE == linux* ]]; then
    alias o='xdg-open'
    alias local-ip="hostname -I | awk '{print \$1}'"
    alias empty-trash='rm -rf ~/.local/share/Trash/files/* ~/.local/share/Trash/info/*'
    alias afk='loginctl lock-session'

    if (( $+commands[apt-get] )); then
        alias apti='sudo apt-get install'
        alias aptr='sudo apt-get remove'
        alias apts='apt-cache search'
        alias aptu='sudo apt-get update && sudo apt-get upgrade -y && sudo apt-get autoremove -y'
        alias u='aptu'
    elif (( $+commands[dnf] )); then
        alias u='sudo dnf upgrade -y'
    elif (( $+commands[pacman] )); then
        alias u='sudo pacman -Syu'
    fi
fi
