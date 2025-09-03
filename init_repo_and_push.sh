#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./init_repo_and_push.sh <github-username> <repo-name>
# Example:
#   ./init_repo_and_push.sh daniel-kolasa arcade-landing-next
#
# Requirements:
#   - git installed
#   - SSH key configured for GitHub (ssh -T git@github.com works)
#   - (optional) GitHub CLI 'gh' for automatic repo creation

if [ $# -lt 2 ]; then
  echo "Usage: $0 <github-username> <repo-name>"
  exit 1
fi

USER_NAME="$1"
REPO_NAME="$2"

echo "[1/6] Ensuring we're inside the project dir..."
if [ ! -f "package.json" ]; then
  echo "[!] package.json not found. Run this script from your Next.js project root."
  exit 1
fi

echo "[2/6] Writing a .gitignore (if missing)"
if [ ! -f .gitignore ]; then
  cat > .gitignore << 'EOF'
node_modules
.next
dist
out
.env
.DS_Store
EOF
  echo "[✓] .gitignore created"
else
  echo "[i] .gitignore already exists"
fi

echo "[3/6] Git init + first commit (if needed)"
if [ ! -d .git ]; then
  git init
fi

git add -A

if ! git diff --cached --quiet; then
  git commit -m "chore: initial commit (Next.js neon arcade + canvas background)"
else
  echo "[i] Nothing to commit"
fi

git branch -M main || true

echo "[4/6] Create repo on GitHub (if gh is available)"
REMOTE_SSH="git@github.com:${USER_NAME}/${REPO_NAME}.git"
if command -v gh >/dev/null 2>&1; then
  if gh repo view "${USER_NAME}/${REPO_NAME}" >/dev/null 2>&1; then
    echo "[i] Repo already exists on GitHub: ${USER_NAME}/${REPO_NAME}"
  else
    gh repo create "${USER_NAME}/${REPO_NAME}" --public --source=. --remote=origin --push
    echo "[✓] Created and pushed with GitHub CLI"
    raise_system_exit = 0
  fi
else
  echo "[i] 'gh' not found; will set remote manually."
fi

echo "[5/6] Set remote 'origin' to ${REMOTE_SSH}"
if git remote | grep -q '^origin$'; then
  git remote set-url origin "${REMOTE_SSH}"
else
  git remote add origin "${REMOTE_SSH}"
fi

echo "[6/6] Push to GitHub"
git push -u origin main

echo
echo "[Done] Repo synchronized."
echo "GitHub: https://github.com/${USER_NAME}/${REPO_NAME}"
