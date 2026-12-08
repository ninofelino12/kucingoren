#!/usr/bin/env bash
set -e

if [ -z "$1" ]; then
    echo "Usage: bash restore_backup_settings.sh <path_to_backup_tar_gz>"
    exit 1
fi

BACKUP_TAR="$1"

if [ ! -f "$BACKUP_TAR" ]; then
    echo "Error: Backup file '$BACKUP_TAR' not found."
    exit 1
fi

TEMP_RESTORE_DIR="/tmp/cli_restore_$(date +%s)"
mkdir -p "$TEMP_RESTORE_DIR"

echo "=== Extracting Backup Archive ==="
tar -xzf "$BACKUP_TAR" -C "$TEMP_RESTORE_DIR"

EXTRACTED_FOLDER=$(ls -d "$TEMP_RESTORE_DIR"/* | head -n 1)

if [ -z "$EXTRACTED_FOLDER" ]; then
    echo "Error: Failed to extract backup or empty archive."
    exit 1
fi

echo "=== Restoring Configurations to $HOME ==="

# Restore Gemini
if [ -d "$EXTRACTED_FOLDER/gemini/.gemini" ]; then
    echo "Restoring Gemini CLI configs..."
    mkdir -p "$HOME/.gemini"
    cp -r "$EXTRACTED_FOLDER/gemini/.gemini/." "$HOME/.gemini/"
fi

# Restore .config items (gh, neon, configstore, vercel)
if [ -d "$EXTRACTED_FOLDER/config" ]; then
    mkdir -p "$HOME/.config"
    for config_item in "$EXTRACTED_FOLDER/config"/*; do
        if [ -d "$config_item" ]; then
            item_name=$(basename "$config_item")
            echo "Restoring $item_name to ~/.config/..."
            mkdir -p "$HOME/.config/$item_name"
            cp -r "$config_item/." "$HOME/.config/$item_name/"
        fi
    done
fi

# Restore Vercel root folder if present
if [ -d "$EXTRACTED_FOLDER/.vercel" ]; then
    echo "Restoring Vercel CLI root config (.vercel)..."
    mkdir -p "$HOME/.vercel"
    cp -r "$EXTRACTED_FOLDER/.vercel/." "$HOME/.vercel/"
fi

rm -rf "$TEMP_RESTORE_DIR"

echo "--------------------------------------------------"
echo "=== Restoration Completed Successfully! ==="
