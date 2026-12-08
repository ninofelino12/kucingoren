#!/usr/bin/env bash
set -e

echo "=== CLI Configuration & Authentication Restore Script ==="
echo "This script will help you restore/re-authenticate your CLI tools securely."
echo "Note: For security reasons, sensitive credentials and tokens are never stored in plaintext scripts."
echo "Instead, this script uses official interactive login commands for each service."
echo ""

# 1. GitHub CLI
echo "--------------------------------------------------"
echo "1. Restoring GitHub CLI Authentication..."
if command -v gh &> /dev/null; then
    echo "Running 'gh auth login'..."
    gh auth login
else
    echo "GitHub CLI (gh) is not installed."
fi

# 2. Vercel CLI
echo "--------------------------------------------------"
echo "2. Restoring Vercel CLI Authentication..."
if command -v vercel &> /dev/null; then
    echo "Running 'vercel login'..."
    vercel login
else
    echo "Vercel CLI is not installed."
fi

# 3. Firebase CLI
echo "--------------------------------------------------"
echo "3. Restoring Firebase CLI Authentication..."
if command -v firebase &> /dev/null; then
    echo "Running 'firebase login'..."
    firebase login
else
    echo "Firebase CLI is not installed."
fi

# 4. Neon CLI
echo "--------------------------------------------------"
echo "4. Restoring Neon CLI Authentication..."
if command -v neon &> /dev/null; then
    echo "Running Neon login (if supported)..."
    neon auth login || neon login || echo "Please check Neon CLI documentation for authentication."
else
    echo "Neon CLI is not installed."
fi

# 5. Gemini CLI
echo "--------------------------------------------------"
echo "5. Restoring Gemini CLI Configuration..."
if command -v gemini &> /dev/null; then
    echo "Checking Gemini CLI configuration..."
    gemini --version || echo "Gemini CLI ready."
else
    echo "Gemini CLI is not installed."
fi

echo "--------------------------------------------------"
echo "=== Restore / Authentication Process Completed ==="
