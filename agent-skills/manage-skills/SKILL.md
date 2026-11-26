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
and are symlinked per-skill into every agent's global skills directory.

- **Canonical source:** `~/code/dotfiles/agent-skills/`
- **Skill layout:** `~/code/dotfiles/agent-skills/<skill-name>/SKILL.md`
  (YAML frontmatter with lowercase hyphenated `name` and third-person
  `description` stating when to activate; optional `scripts/` and
  `references/` subdirectories).
- **Sync script:** `~/code/dotfiles/agent-skills/install.sh`
  - Symlinks each `<skill-name>/` into:
    - `~/.agents/skills/` (shared Agent Skills / Codex)
    - `~/.gemini/config/skills/` (Antigravity)
    - `~/.claude/skills/` (Claude Code)
  - Prunes broken symlinks automatically without touching other folders (such
    as `~/.claude/skills/synced/`).
  - Also called automatically by `~/code/dotfiles/scripts/dotfiles.sh` during
    new-machine `setup.sh`.

## Rules

1. Always create, edit, or delete skills inside
   `~/code/dotfiles/agent-skills/` — never create standalone copies inside
   `~/.gemini/`, `~/.claude/`, or `~/.agents/`.
2. After adding, renaming, or removing a skill, run:
   ```sh
   sh ~/code/dotfiles/agent-skills/install.sh
   ```
3. Verify symlinks exist in all three target directories and point back to
   `~/code/dotfiles/agent-skills/<skill-name>`.
4. Keep each `SKILL.md` concise and procedural; avoid duplicating general
   knowledge. Commit in `~/code/dotfiles` only when the user asks.
