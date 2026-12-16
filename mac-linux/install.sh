#!/usr/bin/env bash
# GitHub Daily Backup - Mac and Linux installer
# Checks Git and GitHub CLI, signs you in to GitHub, schedules the backup every day
# at 12:00 (cron), then runs a first backup.  To uninstall: bash install.sh --uninstall
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="$HOME/GitHub-Backup"
MARK="# github-daily-backup"

if [ "${1:-}" = "--uninstall" ]; then
  ( crontab -l 2>/dev/null | grep -v "$MARK" || true ) | crontab - || true
  rm -f "$BASE/.gh-token"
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
# cron can't reach the system keyring where gh keeps its sign-in: keep a copy only you can read
( umask 077; gh auth token > "$BASE/.gh-token" )
cp "$HERE/backup.sh" "$BASE/backup.sh"
chmod +x "$BASE/backup.sh"
( crontab -l 2>/dev/null | grep -v "$MARK" || true; echo "0 12 * * * \"$BASE/backup.sh\" >>\"$BASE/cron.log\" 2>&1 $MARK" ) | crontab -
echo "Scheduled every day at 12:00 (the computer must be on at that time)."

echo "Running a first backup now..."
"$BASE/backup.sh" || true
echo "All set."
