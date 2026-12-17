#!/usr/bin/env bash
# Copy a vault's Obsidian settings into this repo, ready to commit.
#
#   ./export.sh <vault>
#
# Also copies the template folders listed in TEMPLATE_DIRS into vault-files/.
#
# THIS REPO IS PUBLIC. The export refuses to finish if anything looks like a credential,
# and drops Iconize folder icons for folders that aren't in vault-files/ (folder names in a
# personal vault can be private). Review `git diff` before every commit.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
VAULT=${1:?"usage: ./export.sh <vault>"}
VAULT=${VAULT%/}
[ -d "$VAULT/.obsidian" ] || { echo "FATAL: $VAULT/.obsidian not found"; exit 1; }
command -v python3 >/dev/null || { echo "FATAL: python3 is needed for the safety checks"; exit 1; }

rsync -a --delete \
  --exclude 'workspace*.json' --exclude '*.bak*' --exclude '.DS_Store' \
  "$VAULT/.obsidian/" "$HERE/.obsidian/"

# Template folders: copied from the vault too. Only these, never inbox or notes folders.
TEMPLATE_DIRS="99_template"
for d in $TEMPLATE_DIRS; do
  if [ -d "$VAULT/$d" ]; then
    mkdir -p "$HERE/vault-files/$d"
    rsync -a --delete --include '*.md' --exclude '*' "$VAULT/$d/" "$HERE/vault-files/$d/"
  fi
done

python3 -I - "$HERE" <<'PY'
import json, os, re, sys
root = sys.argv[1]
conf = os.path.join(root, ".obsidian")

# 1. Iconize: keep folder icons only for folders shipped in vault-files/
p = os.path.join(conf, "plugins", "obsidian-icon-folder", "data.json")
if os.path.exists(p):
    keep = set(os.listdir(os.path.join(root, "vault-files")))
    d = json.load(open(p))
    dropped = [k for k in d if k != "settings" and k not in keep]
    for k in dropped:
        del d[k]
    json.dump(d, open(p, "w"), indent=2)
    if dropped:
        print(f"dropped {len(dropped)} Iconize folder icon(s) not in vault-files/")

# 2. Credentials: fail on anything that looks like one
PATTERNS = re.compile(
    r"(AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{30,}"
    r"|xox[abprs]-[A-Za-z0-9-]+|AIza[0-9A-Za-z_-]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY)")
KEYNAME = re.compile(r"(api[_-]?key|token|secret|password|passwd|bearer|cookie)$", re.I)
problems = []

def walk(o, path):
    if isinstance(o, dict):
        for k, v in o.items():
            if KEYNAME.search(k) and isinstance(v, str) and v.strip():
                problems.append(f"{path}.{k} has a value")
            walk(v, f"{path}.{k}")
    elif isinstance(o, list):
        for i, v in enumerate(o):
            walk(v, f"{path}[{i}]")

for dirpath, _, files in [w for top in (conf, os.path.join(root, "vault-files")) for w in os.walk(top)]:
    for f in files:
        full = os.path.join(dirpath, f)
        rel = os.path.relpath(full, root)
        if f.endswith(".json"):
            try:
                walk(json.load(open(full)), rel)
            except ValueError:
                pass
        if f.endswith((".json", ".css", ".md", ".txt")):
            if PATTERNS.search(open(full, errors="ignore").read()):
                problems.append(f"{rel} contains a credential-like string")

if problems:
    print("FATAL: possible credentials found. Nothing is committed, but they are now in this working copy: DO NOT commit. Remove them in the vault and run the export again:")
    for x in problems:
        print("  -", x)
    sys.exit(1)
print("safety checks passed")
PY

git -C "$HERE" status --short
echo "Review with: git -C \"$HERE\" diff   then commit and push."
