#!/usr/bin/env bash
# Optional macOS system preferences. Run with: dot macos
#
# Every line sets a preference to a fixed value, so running it again changes
# nothing. Some settings only take effect after logging out and back in.
set -u

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=../home/dot_local/share/dotfiles/ui.sh
. "$here/../home/dot_local/share/dotfiles/ui.sh"

if [ "$(uname -s)" != Darwin ]; then
    echo "macos-defaults.sh: this is not macOS" >&2
    exit 1
fi

# set "description" domain key -type value...
set_default() {
    local label=$1
    shift
    if defaults write "$@" 2>/dev/null; then ui_ok "$label"; else ui_fail "$label"; fi
}

ui_header "Keyboard"
set_default "Full keyboard access for all controls" NSGlobalDomain AppleKeyboardUIMode -int 3
set_default "Key repeat instead of press-and-hold"  NSGlobalDomain ApplePressAndHoldEnabled -bool false
set_default "Short delay until repeat"              NSGlobalDomain InitialKeyRepeat -int 15
set_default "Fast key repeat"                       NSGlobalDomain KeyRepeat -int 2
set_default "No smart quotes"                       NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
set_default "No smart dashes"                       NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
set_default "No auto-correct"                       NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

ui_header "Trackpad"
set_default "Tap to click" com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
set_default "Tap to click (built-in)" com.apple.AppleMultitouchTrackpad Clicking -bool true
set_default "Tap to click at login" NSGlobalDomain com.apple.mouse.tapBehavior -int 1

ui_header "Dock"
set_default "Hide automatically"                com.apple.dock autohide -bool true
set_default "Icon size 60"                      com.apple.dock tilesize -int 60
set_default "Scale effect when minimising"      com.apple.dock mineffect -string scale
set_default "Minimise into application icon"    com.apple.dock minimize-to-application -bool true
set_default "Keep Spaces in a fixed order"      com.apple.dock mru-spaces -bool false
set_default "Show running indicators"           com.apple.dock show-process-indicators -bool true
set_default "Dim hidden applications"           com.apple.dock showhidden -bool true
set_default "Faster Mission Control animation"  com.apple.dock expose-animation-duration -float 0.2

ui_header "Finder"
set_default "Full path in window title"          com.apple.finder _FXShowPosixPathInTitle -bool true
set_default "Search the current folder"          com.apple.finder FXDefaultSearchScope -string SCcf
set_default "No warning when changing extension" com.apple.finder FXEnableExtensionChangeWarning -bool false
set_default "List view by default"               com.apple.finder FXPreferredViewStyle -string Nlsv
set_default "External disks on the desktop"      com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
set_default "Servers on the desktop"             com.apple.finder ShowMountedServersOnDesktop -bool true
set_default "Removable media on the desktop"     com.apple.finder ShowRemovableMediaOnDesktop -bool true
set_default "No .DS_Store on network volumes"    com.apple.desktopservices DSDontWriteNetworkStores -bool true

ui_header "System"
set_default "Expanded save panel"            NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
set_default "Expanded print panel"           NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
set_default "Screenshots without shadow"     com.apple.screencapture disable-shadow -bool true
set_default "Screenshots saved to Desktop"   com.apple.screencapture location -string "$HOME/Desktop"
set_default "Screenshots as PNG"             com.apple.screencapture type -string png
set_default "Printer app quits when done"    com.apple.print.PrintingPrefs 'Quit When Finished' -bool true
set_default "TextEdit opens plain text"      com.apple.TextEdit RichText -int 0
set_default "TextEdit reads UTF-8"           com.apple.TextEdit PlainTextEncoding -int 4
set_default "TextEdit writes UTF-8"          com.apple.TextEdit PlainTextEncodingForWrite -int 4
set_default "Photos stays closed for devices" com.apple.ImageCapture disableHotPlug -bool true

for app in Dock Finder SystemUIServer; do
    killall "$app" >/dev/null 2>&1 || true
done

printf '\n%sDone%s%s  Log out and back in for keyboard and trackpad changes.%s\n' \
    "$ui_c_done" "$ui_c_off" "$ui_c_dim" "$ui_c_off"
