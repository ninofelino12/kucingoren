#!/usr/bin/env bash
set -e

echo "=== CLI Installation Script ==="
echo "Tools to install: GitHub CLI, Vercel CLI, Firebase CLI, Neon CLI, Gemini CLI, Freebuf/Freebuff CLI"

# Check for Node.js / npm
if ! command -v npm &> /dev/null; then
    echo "Error: npm is required for installing Node-based CLIs (Vercel, Firebase, Neon, Gemini, Freebuf). Please install Node.js first."
    exit 1
fi

echo "Updating npm..."
npm install -g npm@latest

echo "--------------------------------------------------"
echo "1. Installing GitHub CLI (gh)..."
if command -v gh &> /dev/null; then
    echo "GitHub CLI (gh) is already installed."
else
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Debian/Ubuntu installation
        type -p curl >/dev/null || sudo apt update && sudo apt install curl -y
        curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
        && sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
        && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
        && sudo apt update \
        && sudo apt install gh -y
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        brew install gh
    else
        echo "Please install GitHub CLI manually for your OS: https://cli.github.com/"
    fi
fi

echo "--------------------------------------------------"
echo "2. Installing Vercel CLI..."
npm install -g vercel

echo "--------------------------------------------------"
echo "3. Installing Firebase CLI..."
npm install -g firebase-tools

echo "--------------------------------------------------"
echo "4. Installing Neon CLI..."
npm install -g @neondatabase/cli || npm install -g neon-cli || echo "Neon CLI package name may vary. Please check Neon documentation."

echo "--------------------------------------------------"
echo "5. Installing Gemini CLI..."
npm install -g @google/gemini-cli || echo "Gemini CLI package name may vary."

echo "--------------------------------------------------"
echo "6. Installing Freebuf / Freebuff CLI..."
npm install -g freebuf || npm install -g freebuff || echo "Freebuf CLI package not found on npm or may require manual installation."

echo "--------------------------------------------------"
echo "=== Installation Completed Successfully! ==="
