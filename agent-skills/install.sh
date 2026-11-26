#!/usr/bin/env sh
# Symlink every personal skill (<name>/SKILL.md) into all agent skill directories
# and prune broken symlinks when skills are renamed or removed.
set -e

SRC="$(cd "$(dirname "$0")" && pwd)"

for dir in \
  "$HOME/.agents/skills" \
  "$HOME/.gemini/config/skills" \
  "$HOME/.claude/skills"
do
  mkdir -p "$dir"
  for link in "$dir"/*; do
    [ -L "$link" ] && [ ! -e "$link" ] && rm "$link"
  done
  for skill in "$SRC"/*/; do
    [ -f "${skill}SKILL.md" ] || continue
    name="$(basename "$skill")"
    ln -sfn "${skill%/}" "$dir/$name"
  done
done
