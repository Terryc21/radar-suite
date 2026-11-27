#!/bin/bash
# verify-manifest.sh: packaging drift check
#
# Claude Code finds skills by folder (skills/<name>/SKILL.md), not from a list in
# plugin.json; its schema REJECTS a top-level "skills" array (removed in 56e5aa7,
# 05/17/2026). So the lists that can still drift are:
#
#   1. install.sh's hand-maintained SKILLS=() array vs the skills/ folders.
#      This is the list behind the 17-day silent install bug (03/24-04/10/2026).
#   2. Each skill's frontmatter `name:` vs its folder name.
#   3. plugin.json growing a "skills" array again (Claude Code fails to load it).
#   4. plugin.json's version vs marketplace.json's version. Marketplace installs
#      only pick up a change after a version bump, so the two must agree.
#
# Until 11/26/2026 this script compared the removed plugin.json array against disk,
# so it failed on every run and install.sh printed a false drift warning each time.
#
# Run manually or as a pre-commit / CI check. Exit 0 = pass.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MANIFEST="$SCRIPT_DIR/plugin.json"
MARKETPLACE="$SCRIPT_DIR/marketplace.json"
INSTALLER="$REPO_ROOT/install.sh"
SKILLS_DIR="$REPO_ROOT/skills"

for f in "$MANIFEST" "$MARKETPLACE" "$INSTALLER"; do
    [ -f "$f" ] || { echo "ERROR: missing $f"; exit 1; }
done
[ -d "$SKILLS_DIR" ] || { echo "ERROR: skills/ directory not found at $SKILLS_DIR"; exit 1; }

PROBLEMS=()

DISK_SKILLS=$(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort)
[ -n "$DISK_SKILLS" ] || PROBLEMS+=("no skill folders found under skills/")

# 1. install.sh SKILLS=() array vs disk. Reads the quoted names between `SKILLS=(` and `)`.
INSTALL_SKILLS=$(awk '/^SKILLS=\(/{on=1; next} on && /^\)/{exit} on' "$INSTALLER" \
    | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' | sort)
if [ -z "$INSTALL_SKILLS" ]; then
    PROBLEMS+=("could not read the SKILLS=() array in install.sh: the check is broken, not the list clean")
else
    while IFS= read -r s; do [ -n "$s" ] && PROBLEMS+=("in install.sh but not on disk: $s"); done \
        < <(comm -23 <(echo "$INSTALL_SKILLS") <(echo "$DISK_SKILLS"))
    while IFS= read -r s; do [ -n "$s" ] && PROBLEMS+=("on disk but not in install.sh (would not install): $s"); done \
        < <(comm -13 <(echo "$INSTALL_SKILLS") <(echo "$DISK_SKILLS"))
fi

# 2. Every skill folder has a SKILL.md whose name: matches the folder.
while IFS= read -r s; do
    [ -n "$s" ] || continue
    f="$SKILLS_DIR/$s/SKILL.md"
    if [ ! -f "$f" ]; then
        PROBLEMS+=("skills/$s has no SKILL.md")
        continue
    fi
    n=$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} /^name:/{sub(/^name:[[:space:]]*/,""); gsub(/["'"'"']/,""); print; exit}' "$f")
    [ "$n" = "$s" ] || PROBLEMS+=("skills/$s/SKILL.md frontmatter name is '${n:-<none>}', expected '$s'")
done <<< "$DISK_SKILLS"

# 3. plugin.json must not carry a top-level "skills" array (Claude Code rejects it).
grep -q '"skills"[[:space:]]*:' "$MANIFEST" \
    && PROBLEMS+=("plugin.json has a \"skills\" field; Claude Code's schema rejects it (see 56e5aa7)")

# 4. plugin.json version == marketplace.json version.
PV=$(sed -n 's/.*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$MANIFEST" | head -1)
MV=$(sed -n 's/.*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$MARKETPLACE" | head -1)
if [ -z "$PV" ] || [ -z "$MV" ]; then
    PROBLEMS+=("could not read a version from plugin.json ('$PV') or marketplace.json ('$MV')")
elif [ "$PV" != "$MV" ]; then
    PROBLEMS+=("version mismatch: plugin.json $PV, marketplace.json $MV")
fi

if [ ${#PROBLEMS[@]} -eq 0 ]; then
    echo "OK: $(echo "$DISK_SKILLS" | wc -l | tr -d ' ') skills; install.sh list, frontmatter names and manifest versions ($PV) agree"
    exit 0
fi

echo "DRIFT DETECTED (${#PROBLEMS[@]}):"
for p in "${PROBLEMS[@]}"; do echo "  - $p"; done
exit 1
