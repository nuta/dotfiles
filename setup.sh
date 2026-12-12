#!/bin/bash
cd $(dirname "$0")
DOTFILES_DIR=$(pwd)

macos() {
    if ! which brew > /dev/null; then
        /usr/bin/ruby -e "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install)"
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

    killall Finder && killall Dock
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
    if [ "$NOPKG" != "1" ]; then
        echo "Installing packages..."
        if [ "$(uname)" = "Darwin" ]; then
            macos
        fi

        if [ "$(uname)" = "Linux" ]; then
            linux
        fi
    fi
    
    echo "Linking config files..."
    set +e
    mkdir -p ~/.ssh
    ln -s $DOTFILES_DIR/gitconfig ~/.gitconfig

    echo "Done!"
}

main
