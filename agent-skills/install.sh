#!/usr/bin/env sh
# Sync every personal skill (<name>/SKILL.md) into all agent skill directories:
# - Symlink per-skill into ~/.agents/skills and ~/.claude/skills (pruning broken symlinks).
# - Materialize real directories with file hardlinks in ~/.gemini/config/skills so
#   Antigravity's read_file realpath check stays inside ~/.gemini/config/skills.
set -e

SRC="$(cd "$(dirname "$0")" && pwd)"

for dir in \
  "$HOME/.agents/skills" \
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

GEMINI_DIR="$HOME/.gemini/config/skills"
if [ -L "$GEMINI_DIR" ]; then
  rm "$GEMINI_DIR"
fi
mkdir -p "$GEMINI_DIR"
for entry in "$GEMINI_DIR"/*; do
  [ -e "$entry" ] || [ -L "$entry" ] || continue
  rm -rf "$entry"
done
for skill in "$SRC"/*/; do
  [ -f "${skill}SKILL.md" ] || continue
  name="$(basename "$skill")"
  (
    cd "$skill"
    find . -type d -exec mkdir -p "$GEMINI_DIR/$name/{}" \;
    find . -type f ! -name '.DS_Store' -exec sh -c '
      dst="$1"; shift
      for f do
        ln "$f" "$dst/$f" 2>/dev/null || cp -p "$f" "$dst/$f"
      done
    ' _ "$GEMINI_DIR/$name" {} +
  )
done
