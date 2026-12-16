#!/usr/bin/env bash
# GitHub Daily Backup - Mac and Linux
# Copies every GitHub repository of your account (private ones included) and keeps
# a dated copy of each day. Read-only on GitHub: it never changes anything there.
#
# Usage: backup.sh [--dest FOLDER] [--keep-days 30] [--owner USER_OR_ORG]...
set -uo pipefail

DEST=""
KEEP_DAYS=30
OWNERS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --dest) DEST="$2"; shift 2 ;;
    --keep-days) KEEP_DAYS="$2"; shift 2 ;;
    --owner) OWNERS+=("$2"); shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# cron starts with a tiny PATH: add the usual install places
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
export GIT_TERMINAL_PROMPT=0   # never wait for a password prompt

case "$KEEP_DAYS" in ''|*[!0-9]*) echo "--keep-days must be a number"; exit 1 ;; esac

BASE="$HOME/GitHub-Backup"
# Sign-in saved by the installer, for runs started by cron
if [ -z "${GH_TOKEN:-}" ] && [ -f "$BASE/.gh-token" ]; then export GH_TOKEN="$(cat "$BASE/.gh-token")"; fi
MIRRORS="$BASE/mirrors"
TODAY="$(date +%Y-%m-%d)"

# Destination: Google Drive for desktop on Mac if present, else ~/GitHub Backup
if [ -z "$DEST" ]; then
  for d in "$HOME"/Library/CloudStorage/GoogleDrive-*/"My Drive" "$HOME"/Library/CloudStorage/GoogleDrive-*/"Mon Drive"; do
    if [ -d "$d" ]; then DEST="$d/GitHub Backup"; break; fi
  done
fi
[ -z "$DEST" ] && DEST="$HOME/GitHub Backup"

mkdir -p "$MIRRORS" "$DEST"
LOG="$DEST/log.txt"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S')  $*" | tee -a "$LOG"; }

log "=== Start. Destination: $DEST"
command -v git >/dev/null || { log "ERROR: Git is not installed."; exit 1; }
command -v gh  >/dev/null || { log "ERROR: GitHub CLI (gh) is not installed."; exit 1; }

if [ ${#OWNERS[@]} -eq 0 ]; then
  me="$(gh api user --jq .login 2>/dev/null)" || { log "ERROR: not signed in to GitHub. Run: gh auth login"; exit 1; }
  OWNERS=("$me")
fi

gh auth setup-git >/dev/null 2>&1   # let git use the gh sign-in for private repositories

REPOS=()
for o in "${OWNERS[@]}"; do
  list="$(gh repo list "$o" --limit 1000 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null)" \
    || { log "ERROR: cannot list the repositories of $o"; continue; }
  while IFS= read -r r; do [ -n "$r" ] && REPOS+=("$r"); done <<< "$list"
done
# remove duplicates when several owners overlap
if [ ${#REPOS[@]} -gt 0 ]; then
  mapfile_tmp="$(printf '%s\n' "${REPOS[@]}" | sort -u)"; REPOS=()
  while IFS= read -r r; do [ -n "$r" ] && REPOS+=("$r"); done <<< "$mapfile_tmp"
fi
[ ${#REPOS[@]} -eq 0 ] && { log "Nothing to back up."; exit 1; }

DAY="$DEST/$TODAY"
mkdir -p "$DAY"
ok=0; failed=()
for repo in "${REPOS[@]}"; do
  safe="${repo//\//__}"
  mirror="$MIRRORS/$safe.git"
  if [ ! -d "$mirror" ]; then
    out="$(git clone --mirror --quiet "https://github.com/$repo.git" "$mirror" 2>&1)"
  else
    out="$(git -C "$mirror" remote update 2>&1)"   # no prune: deleted branches are kept
  fi
  if [ $? -ne 0 ]; then failed+=("$repo"); log "  $repo : ERROR git: $out"; continue; fi
  if [ -z "$(git -C "$mirror" for-each-ref --count=1)" ]; then log "  $repo : empty, skipped"; ok=$((ok+1)); continue; fi
  if out="$(git -C "$mirror" bundle create "$DAY/$safe.bundle" --all 2>&1)"; then
    size="$(du -k "$DAY/$safe.bundle" | cut -f1)"
    log "  $repo : OK (${size} KB)"; ok=$((ok+1))
  else
    failed+=("$repo"); log "  $repo : ERROR bundle: $out"
  fi
done

# Delete dated copies older than KEEP_DAYS (folder names are dates, so compare as text)
limit="$(date -d "-$KEEP_DAYS days" +%Y-%m-%d 2>/dev/null || date -v-"$KEEP_DAYS"d +%Y-%m-%d)"
for d in "$DEST"/????-??-??; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  if [[ "$name" < "$limit" ]]; then rm -rf "$d"; log "  Old copy deleted: $name"; fi
done

tail=""; [ ${#failed[@]} -gt 0 ] && tail=": ${failed[*]}"
log "=== Done. $ok/${#REPOS[@]} repositories saved, ${#failed[@]} error(s)$tail"
[ ${#failed[@]} -eq 0 ]
