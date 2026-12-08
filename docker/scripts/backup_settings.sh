#!/usr/bin/env bash
set -e

BACKUP_DIR="/home/ninofelino12/felino/cli_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "=== Starting CLI Settings Backup ==="

# 1. Gemini CLI configs
if [ -d "$HOME/.gemini" ]; then
    echo "Backing up Gemini CLI configs (.gemini)..."
    mkdir -p "$BACKUP_DIR/gemini"
    cp -r "$HOME/.gemini" "$BACKUP_DIR/gemini/"
fi

# 2. GitHub CLI configs
if [ -d "$HOME/.config/gh" ]; then
    echo "Backing up GitHub CLI configs (.config/gh)..."
    mkdir -p "$BACKUP_DIR/config"
    cp -r "$HOME/.config/gh" "$BACKUP_DIR/config/"
fi

# 3. Neon CLI configs
if [ -d "$HOME/.config/neon" ]; then
    echo "Backing up Neon CLI configs (.config/neon)..."
    mkdir -p "$BACKUP_DIR/config"
    cp -r "$HOME/.config/neon" "$BACKUP_DIR/config/"
fi

# 4. Firebase CLI configs (stored in .config/configstore)
if [ -d "$HOME/.config/configstore" ]; then
    echo "Backing up Firebase / Configstore configs (.config/configstore)..."
    mkdir -p "$BACKUP_DIR/config"
    cp -r "$HOME/.config/configstore" "$BACKUP_DIR/config/"
fi

# 5. Vercel CLI configs
if [ -d "$HOME/.vercel" ]; then
    echo "Backing up Vercel CLI configs (.vercel)..."
    cp -r "$HOME/.vercel" "$BACKUP_DIR/"
fi
if [ -d "$HOME/.config/vercel" ]; then
    echo "Backing up Vercel CLI configs (.config/vercel)..."
    mkdir -p "$BACKUP_DIR/config"
    cp -r "$HOME/.config/vercel" "$BACKUP_DIR/config/"
fi

# Create tarball archive
ARCHIVE_PATH="/home/ninofelino12/felino/cli_settings_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
tar -czf "$ARCHIVE_PATH" -C "$(dirname "$BACKUP_DIR")" "$(basename "$BACKUP_DIR")"
rm -rf "$BACKUP_DIR"

echo "--------------------------------------------------"
echo "Backup successfully created at:"
echo "$ARCHIVE_PATH"
echo "IMPORTANT: Keep this backup file secure as it contains authentication tokens and settings!"
