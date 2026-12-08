#!/bin/bash
# Script untuk push ke GitHub
set -euo pipefail

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "[WARN] GITHUB_TOKEN belum diset. Push akan menggunakan autentikasi default (HTTPS/credential helper)."
fi

if [[ -z "${GITHUB_BRANCH:-}" ]]; then
  echo "[WARN] GITHUB_BRANCH belum diset. Default ke 'main'."
  GITHUB_BRANCH="main"
fi

# Autentikasi GitHub pakai token
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  GIT_URL="https://x-access-token:${GITHUB_TOKEN}@github.com/${GITHUB_REPO:-ninofelino12/kucingoren}.git"
  git remote set-url origin "$GIT_URL"
fi

git status --short
git add -A
git commit -m "Update via push script" || true
git push -u origin "$GITHUB_BRANCH"
echo "[DONE] Push selesai ke branch: $GITHUB_BRANCH"
