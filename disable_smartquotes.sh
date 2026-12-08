#!/bin/bash
#
# Turn off smart quotes system-wide and in apps that keep their own setting.
# Quit and reopen running apps (or log out) afterward.
set -e

defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Apps that substitute anyway put in straight quotes, not curly quotes
defaults write NSGlobalDomain NSUserQuotesArray -array '"\""' '"\""' "\"'\"" "\"'\""

defaults write com.apple.TextEdit SmartQuotes -bool false
defaults write com.apple.TextEdit SmartDashes -bool false

for domain in \
    com.apple.Notes \
    com.apple.mail \
    com.apple.MobileSMS \
    com.apple.Safari \
    com.apple.iWork.Pages \
    com.apple.iWork.Keynote \
    com.apple.iWork.Numbers \
    com.google.Chrome \
    com.brave.Browser \
    com.microsoft.teams2 \
    com.tinyspeck.slackmacgap
do
    defaults write "$domain" NSAutomaticQuoteSubstitutionEnabled -bool false
done
