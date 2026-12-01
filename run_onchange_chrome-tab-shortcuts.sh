#!/bin/sh
# Ctrl + Opt + N / O switch tabs in Chrome, matching herdr and the JetBrains keymaps. These are macOS App Shortcuts
# (System Settings → Keyboard → App Shortcuts); Chrome picks them up on its next launch.
defaults write com.google.Chrome NSUserKeyEquivalents -dict-add \
    "Select Next Tab" "~^o" \
    "Select Previous Tab" "~^n"
