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

git status --short
git add -A
git commit -m "Update via push script" || true
git push origin "$GITHUB_BRANCH"
echo "[DONE] Push selesai ke branch: $GITHUB_BRANCH"
