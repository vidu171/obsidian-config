#!/usr/bin/env bash
# Apply this repo's Obsidian settings to one or more vaults.
#
#   ./apply.sh [--owner UID:GID] <vault> [<vault>...]     one or more vaults
#   ./apply.sh [--owner UID:GID] --all <folder>           every vault inside <folder>
#
# --all treats each non-hidden subfolder of <folder> as a vault. Both forms can be mixed.
# Copies .obsidian/ into each vault's .obsidian/, replacing files with the same name, and
# adds anything in vault-files/ the vault doesn't already have (it never overwrites notes).
# Replaced settings are saved first in ../obsidian-config-backups/<timestamp>/<vault>/.
# Close or reload Obsidian on those vaults straight afterwards, or it may write its
# in-memory settings back over the new files.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }

OWNER=""
VAULTS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --owner) OWNER=${2:?"--owner needs UID:GID, e.g. 99:100"}; shift 2 ;;
    --all)
      parent=${2:?"--all needs a folder that contains vaults"}; parent=${parent%/}
      [ -d "$parent" ] || { echo "FATAL: $parent is not a folder"; exit 1; }
      [ -d "$parent/.obsidian" ] && echo "warn   $parent is itself a vault; applying to its subfolders as asked"
      found=0
      for sub in "$parent"/*/; do
        [ -d "$sub" ] || continue
        VAULTS+=("${sub%/}"); found=$((found + 1))
      done
      [ "$found" -gt 0 ] || echo "warn   no subfolders in $parent"
      shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1"; usage; exit 1 ;;
    *) VAULTS+=("$1"); shift ;;
  esac
done
[ ${#VAULTS[@]} -gt 0 ] || { usage; exit 1; }

BACKUP="$(dirname "$HERE")/obsidian-config-backups/$(date +%Y%m%d-%H%M%S)"
updated=0

for vault in "${VAULTS[@]}"; do
  vault=${vault%/}
  if [ ! -d "$vault" ]; then echo "skip   $vault  (not a folder)"; continue; fi
  real=$(cd "$vault" && pwd)
  case "$real" in
    "$HERE"|"$(dirname "$HERE")/obsidian-config-backups"*) echo "skip   $vault  (this repo or its backups)"; continue ;;
  esac
  name=$(basename "$vault")
  if [ ! -d "$vault/.obsidian" ]; then
    for sub in "$vault"/*/; do
      if [ -d "${sub}.obsidian" ]; then
        echo "skip   $vault  (no .obsidian here, but its subfolders are vaults: did you mean --all $vault ?)"
        continue 2
      fi
    done
  fi
  mkdir -p "$vault/.obsidian"

  for item in "$HERE/.obsidian/"*; do
    entry=$(basename "$item")
    if [ -e "$vault/.obsidian/$entry" ]; then
      mkdir -p "$BACKUP/$name"
      cp -a "$vault/.obsidian/$entry" "$BACKUP/$name/"
    fi
    cp -a "$item" "$vault/.obsidian/"
  done

  # vault-files: add only what is missing
  (cd "$HERE/vault-files" && find . -type f) | while IFS= read -r f; do
    if [ ! -e "$vault/$f" ]; then
      mkdir -p "$vault/$(dirname "$f")"
      cp -p "$HERE/vault-files/$f" "$vault/$f"
    fi
  done

  if [ -n "$OWNER" ]; then chown -R "$OWNER" "$vault/.obsidian"; for d in "$HERE/vault-files/"*; do chown -R "$OWNER" "$vault/$(basename "$d")"; done; fi
  echo "update $name"
  updated=$((updated + 1))
done

echo "$updated vault(s) updated. Reload Obsidian on them now."
if [ -d "$BACKUP" ]; then echo "Previous settings saved in $BACKUP"; fi
