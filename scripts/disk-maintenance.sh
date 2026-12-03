#!/bin/bash
# Regenerable space only. Build products, caches and downloads macOS can rebuild. Never a person's
# documents, music, pictures, or an application's own data — Flaccy's Remote cache and Steam's
# library are the app's to evict, and this script only says so when the disk is nearly gone.
set -uo pipefail

LOG="$HOME/Library/Logs/disk-maintenance.log"
mkdir -p "$(dirname "$LOG")"
NOW=$(date '+%Y-%m-%d %H:%M:%S')
free_kb() { df -k /System/Volumes/Data | awk 'NR==2 {print $4}'; }
say() { printf '%s %s\n' "$NOW" "$*" >>"$LOG"; }

say "start free=$(( $(free_kb) / 1048576 ))GB"

# Xcode build products no project has touched in a fortnight, and the symbol stores of phones that
# have not been plugged in for two months: both are rebuilt on the next build or attach.
find "$HOME/Library/Developer/Xcode/DerivedData" -mindepth 1 -maxdepth 1 -type d -mtime +14 \
    -exec rm -rf {} + 2>/dev/null
for store in "iOS DeviceSupport" "watchOS DeviceSupport" "tvOS DeviceSupport"; do
    find "$HOME/Library/Developer/Xcode/$store" -mindepth 1 -maxdepth 1 -type d -mtime +60 \
        -exec rm -rf {} + 2>/dev/null
done

# Simulators whose device type no longer exists, and half-finished work under ~/tmp.
xcrun simctl delete unavailable >/dev/null 2>&1
find "$HOME/tmp" -type f -mtime +14 -delete 2>/dev/null
find "$HOME/tmp" -mindepth 1 -type d -empty -delete 2>/dev/null

# Package caches older than a month, the Trash a month after somebody meant to empty it, and
# Homebrew's own downloads.
[ -d "$HOME/.npm/_cacache" ] && find "$HOME/.npm/_cacache" -mtime +30 -delete 2>/dev/null
find "$HOME/.Trash" -mindepth 1 -mtime +30 -exec rm -rf {} + 2>/dev/null
command -v brew >/dev/null 2>&1 && brew cleanup --prune=30 >/dev/null 2>&1

say "end free=$(( $(free_kb) / 1048576 ))GB"

# Under ten gigabytes nothing builds, so name the two stores that are a person's to shrink rather
# than quietly deleting either of them.
if [ "$(free_kb)" -lt 10485760 ]; then
    say "LOW: $(( $(free_kb) / 1048576 ))GB free — Flaccy's Remote cache and Steam's library are the big ones, and neither is this script's to delete"
fi
