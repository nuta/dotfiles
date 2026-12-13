#!/bin/bash
cd $(dirname "$0")
DOTFILES_DIR=$(pwd)

# Bold cyan for progress, bold yellow for steps that need you.
info()   { printf '\033[1;36m==> %s\033[0m\n' "$*"; }
manual() { printf '\033[1;33mAction Required: %s\033[0m\n' "$*"; }

macos() {
    if ! which brew > /dev/null; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    brew install \
        coreutils findutils binutils inetutils ripgrep fd xz gnu-tar gnupg2 wget jq \
        git rustup node bun pnpm tig htop llvm qemu
    brew install --cask \
        raycast keepingyouawake rex-app google-chrome xquartz

    defaults write NSGlobalDomain AppleShowScrollBars -string WhenScrolling
    # Expand the save dialog by default.
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
    # Save a file on the local machine instead of iCloud by default.
    defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false
    # Disable “Are you sure you want to open this application?”
    defaults write com.apple.LaunchServices LSQuarantine -bool false
    # Disable Crash Repoter
    defaults write com.apple.CrashReporter DialogType -string none
    # Disable spelling correction
    defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
    # Wipe out persistent Dock icons
    defaults write com.apple.dock persistent-apps -array '()'
    defaults write com.apple.dock show-recents -int 0
    # Faster key repeat.
    defaults write NSGlobalDomain KeyRepeat -int 1
    defaults write NSGlobalDomain InitialKeyRepeat -int 10
    defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
   # Screenshot
   defaults write com.apple.screencapture disable-shadow -bool true
   # Safari
   defaults write com.apple.Safari WebAutomaticSpellingCorrectionEnabled -bool false
   # Finder
   defaults write com.apple.finder FXDefaultSearchScope -string SCcf
   # Trackpad: tap to click, 3-finger drag, max tracking speed (needs re-login)
   defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
   defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true
   defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
   defaults write NSGlobalDomain com.apple.trackpad.scaling -float 3
   # Mouse: max tracking and scroll speed (needs re-login)
   defaults write NSGlobalDomain com.apple.mouse.scaling -float 3
   defaults write NSGlobalDomain com.apple.scrollwheel.scaling -float 1.7

    # Developer Tools: binaries launched from these apps skip the
    # Gatekeeper/XProtect first-run scan (faster builds and test runs).
    # spctl only adds Terminal to the list; the toggles live in TCC and
    # can't be scripted, so open the pane and flip them by hand.
    sudo spctl developer-mode enable-terminal
    manual "Developer Tools: enable Terminal and add (+) /Applications/Rex.app"
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_DevTools"
    read -rp "$(printf '\033[1;33mAction Required: Press Enter when done...\033[0m ')"

    # Spotlight: disable indexing on all volumes and erase existing indexes.
    # Re-enable with: sudo mdutil -a -i on
    sudo mdutil -a -i off
    sudo mdutil -a -E
    # Don't litter network/USB volumes with .DS_Store.
    defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
    defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

    # Siri: off, and hidden from the menu bar.
    defaults write com.apple.assistant.support "Assistant Enabled" -bool false
    defaults write com.apple.Siri StatusMenuVisible -bool false
    defaults write com.apple.Siri UserHasDeclinedEnable -bool true
    # Photos/media analysis daemons (face/object/text recognition in Photos).
    # Re-enable with: launchctl enable gui/$UID/<label>
    launchctl disable gui/$UID/com.apple.photoanalysisd
    launchctl disable gui/$UID/com.apple.mediaanalysisd
    launchctl bootout gui/$UID/com.apple.photoanalysisd 2>/dev/null
    launchctl bootout gui/$UID/com.apple.mediaanalysisd 2>/dev/null

    # Animations.
    defaults write com.apple.dock autohide-delay -float 0
    defaults write com.apple.dock autohide-time-modifier -float 0.15
    defaults write com.apple.dock expose-animation-duration -float 0.1
    defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
    defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
    defaults write NSGlobalDomain QLPanelAnimationDuration -float 0
    defaults write com.apple.finder DisableAllAnimations -bool true

    killall Finder; killall Dock; killall SystemUIServer
}

linux() {
    SUDO=sudo
    if [ "$(whoami)" = "root" ]; then
        SUDO=
    fi

    $SUDO apt-get update
    $SUDO apt-get install -qy \
        coreutils build-essential sudo curl git rustup nodejs
}

main() {
    info "Installing packages..."
    if [ "$(uname)" = "Darwin" ]; then
        macos
    fi

    if [ "$(uname)" = "Linux" ]; then
        linux
    fi
    
    info "Linking config files..."
    set +e
    ln -s $DOTFILES_DIR/gitconfig ~/.gitconfig

    info "Done!"
}

main
