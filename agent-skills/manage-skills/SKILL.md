---
name: manage-skills
description: >-
  Manage the user's canonical multi-agent personal skills in dotfiles. Use
  whenever the user asks to save a workflow as a skill, or create, edit,
  rename, delete, or sync personal skills across agents (Antigravity, Claude
  Code, Codex).
---

# Personal Multi-Agent Skills

All personal skills live in one canonical Git-tracked folder inside dotfiles
and are synced into every agent's global skills directory.

- **Canonical source:** `~/code/dotfiles/agent-skills/`
- **Skill layout:** `~/code/dotfiles/agent-skills/<skill-name>/SKILL.md`
  (YAML frontmatter with lowercase hyphenated `name` and third-person
  `description` stating when to activate; optional `scripts/` and
  `references/` subdirectories).
- **Sync script:** `~/code/dotfiles/agent-skills/install.sh`
  - Symlinks each `<skill-name>/` into:
    - `~/.agents/skills/` (shared Agent Skills / Codex)
    - `~/.claude/skills/` (Claude Code)
    pruning broken symlinks automatically without touching other folders (such
    as `~/.claude/skills/synced/`).
  - Materializes real skill directories with file-level hardlinks (`ln`, with
    `cp -p` cross-device fallback) in `~/.gemini/config/skills/` (Antigravity),
    so `read_file`'s `realpath` check stays inside `~/.gemini/config/skills/`
    instead of following symlinks into `~/code/dotfiles/`.
  - Also called automatically by `~/code/dotfiles/scripts/dotfiles.sh` during
    new-machine `setup.sh`.

## Rules

1. Always create, edit, or delete skills inside
   `~/code/dotfiles/agent-skills/` — never create standalone copies inside
   `~/.gemini/`, `~/.claude/`, or `~/.agents/`.
2. After adding, editing, renaming, or removing a skill, run:
   ```sh
   sh ~/code/dotfiles/agent-skills/install.sh
   ```
   (Re-running on edits refreshes `~/.gemini/config/skills/` hardlinks after
   atomic-rename saves.)
3. Verify symlinks in `~/.agents/skills/` and `~/.claude/skills/` point back to
   `~/code/dotfiles/agent-skills/<skill-name>`, and files in
   `~/.gemini/config/skills/<skill-name>/` are real/hardlinked (not symlinks).
4. Keep each `SKILL.md` concise and procedural; avoid duplicating general
   knowledge. Commit in `~/code/dotfiles` only when the user asks.
