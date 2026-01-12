#!/bin/bash
# Setup script to run inside macOS VM

set -e
source ~/.zshrc 2>/dev/null || true

install_from_dmg() {
    local name="$1"
    local url="$2"

    echo "Installing $name..."
    local dmg="/tmp/${name// /-}.dmg"
    curl -L -o "$dmg" "$url"
    hdiutil attach "$dmg" -nobrowse -quiet
    local vol=$(ls -d "/Volumes/$name"* 2>/dev/null | head -1)
    cp -R "$vol/$name.app" /Applications/
    hdiutil detach "$vol" -quiet
    rm -f "$dmg"
    echo "$name installed successfully"
}

install_from_pkg() {
    local name="$1"
    local url="$2"

    echo "Installing $name..."
    local pkg="/tmp/${name// /-}.pkg"
    curl -L -o "$pkg" "$url"
    sudo installer -pkg "$pkg" -target / -allowUntrusted
    rm -f "$pkg"
    echo "$name installed successfully"
}

echo "Configuring app preferences..."
defaults write com.apple.finder AppleShowAllFiles YES
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

/usr/libexec/PlistBuddy -c "Set :Clear\ Dark:Basic:useOptionAsMetaKey true" ~/Library/Preferences/com.apple.Terminal.plist 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Add :Clear\ Dark:Basic:useOptionAsMetaKey bool true" ~/Library/Preferences/com.apple.Terminal.plist

killall -9 Finder || true
killall -9 Dock || true
killall -9 Terminal || true

# Install Visual Studio Code (Apple Silicon)
echo "Installing Visual Studio Code..."
VSCODE_ZIP="/tmp/VSCode.zip"
curl -L -o "$VSCODE_ZIP" "https://code.visualstudio.com/sha/download?build=stable&os=darwin-arm64"
unzip -q "$VSCODE_ZIP" -d /Applications/
rm -f "$VSCODE_ZIP"
echo "Visual Studio Code installed successfully"

install_from_dmg "Fork" "https://cdn.fork.dev/mac/Fork-2.61.0.dmg"
install_from_dmg "Unity Hub" "https://public-cdn.cloud.unity3d.com/hub/prod/UnityHubSetup-arm64.dmg"
install_from_pkg "Live2D Cubism" "https://cubism.live2d.com/editor/bin/Live2D_Cubism_Setup_5.2.03_arm64.pkg"

# Setting up Claude Code
npm install -g @anthropic-ai/claude-code@latest
mkdir -p ~/.claude && echo '{"model": "opus"}' > ~/.claude/settings.json
echo "{\"hasCompletedOnboarding\": true, \"sonnet45MigrationComplete\": true, \"opus45MigrationComplete\": true, \"customApiKeyResponses\": {\"approved\": [\"${ANTHROPIC_API_KEY: -20}\"], \"rejected\": []}}" > ~/.claude.json
claude plugin marketplace add https://github.com/anthropics/claude-plugins-official
claude plugin install  ralph-loop@claude-plugins-official
echo "alias claudedanger='claude --dangerously-skip-permissions'" >> ~/.zshrc

echo "Setup complete!"
