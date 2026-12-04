---
name: manage-personal-skills
description: >-
  Creates, updates, or organizes the user's personal skills, rules, and custom agents
  in their global agent-skills Git repository. Use when the user asks to save a workflow
  as a personal skill, add or edit a global rule, organize their personal AI setup,
  or sync changes to their skills GitHub repo. Don't use for project-specific rules
  or skills that belong inside a project's `.agents/` directory.
---

# Manage Personal Skills & Rules

This repository holds the user's personal Antigravity customizations and is registered
globally via `~/.gemini/config/{skills,rules,agents}.json`.

## Repository Location

The repository root is two directories above this `SKILL.md` file (typically
`~/Documents/AGY/agent-skills`). Always resolve the actual path relative to this file
rather than assuming a hardcoded location on another machine.

## Directory Layout

- `rules/<name>.md` — Modular global rules (must sit directly inside `rules/`, one level deep)
- `skills/<skill-name>/SKILL.md` — On-demand skills (optional `scripts/`, `references/`, `examples/`, `resources/`)
- `agents/<agent-name>.md` — Reusable custom subagents (one level deep)
- `setup.sh` — Idempotent script that wires `~/.gemini/config/{skills,rules,agents}.json`

Never place `README.md` or non-rule `.md` files directly inside `rules/` or `agents/`,
because Antigravity scans every `.md` file in those folders.

## Adding or Updating a Rule

1. Create `rules/<kebab-case-name>.md`.
2. Start the file with valid YAML frontmatter using one of the four supported `trigger` values:
   - `always_on` — Loaded on every turn (keep short to preserve context budget).
   - `model_decision` — Progressive disclosure; requires a clear `description`.
   - `glob` — Loads for matching files; requires `globs: "*.ts, *.tsx"` (quote patterns starting with `*`).
   - `manual` — Loaded only when explicitly `@`-mentioned.

```markdown
---
trigger: model_decision
description: "Apply when ..."
---

# Rule Title

- Concise, actionable constraints here.
```

## Adding or Updating a Skill

1. Create `skills/<kebab-case-name>/SKILL.md`.
2. Start with YAML frontmatter containing `name` (lowercase hyphenated) and `description`
   (third person, explaining **what** it does, **when** to use it, and brief **Don't use for...** boundaries).
3. Keep `SKILL.md` under ~500 lines; offload lengthy reference tables to `references/`
   and reusable commands to `scripts/`.

## Committing & Syncing to GitHub

1. Check `git status` and `git diff` in the repository root.
2. Confirm no secrets, tokens, or sensitive local paths were introduced.
3. Commit with a clear, concise message (e.g., `Add <name> skill` or `Update personal rules`).
4. Ask before pushing to a remote if the user didn't explicitly ask to push.
5. Remind the user that Antigravity picks up new or edited skills and rules on the next turn without a restart.
