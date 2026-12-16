#!/usr/bin/env bash
# GitHub Daily Backup - Mac and Linux installer
# Checks Git and GitHub CLI, signs you in to GitHub, schedules the backup every day
# at 12:00 (cron), then runs a first backup.  To uninstall: ./install.sh --uninstall
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="$HOME/GitHub-Backup"
MARK="# github-daily-backup"

if [ "${1:-}" = "--uninstall" ]; then
  ( crontab -l 2>/dev/null | grep -v "$MARK" ) | crontab - || true
  echo "The daily backup is turned off. Your existing copies were not touched."
  exit 0
fi

for tool in git gh; do
  if ! command -v "$tool" >/dev/null; then
    if command -v brew >/dev/null; then brew install "$tool"
    else
      echo "Please install '$tool' first:"
      echo "  Git: https://git-scm.com/downloads   GitHub CLI: https://cli.github.com"
      exit 1
    fi
  fi
done

if ! gh auth status >/dev/null 2>&1; then
  echo "Sign in to GitHub: follow the steps in your browser."
  gh auth login --hostname github.com --git-protocol https --web
fi
echo "Signed in as $(gh api user --jq .login)."

mkdir -p "$BASE"
cp "$HERE/backup.sh" "$BASE/backup.sh"
chmod +x "$BASE/backup.sh"
( crontab -l 2>/dev/null | grep -v "$MARK"; echo "0 12 * * * \"$BASE/backup.sh\" >/dev/null 2>&1 $MARK" ) | crontab -
echo "Scheduled every day at 12:00 (the computer must be on at that time)."

echo "Running a first backup now..."
"$BASE/backup.sh" || true
echo "All set."
