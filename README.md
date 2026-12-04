# Personal Agent Skills & Rules

A personal repository of reusable AI agent **skills**, **rules**, and **custom agents**, wired globally into Antigravity via discovery manifests (`~/.gemini/config/{skills,rules,agents}.json`).

## Layout

```text
agent-skills/
├── rules/                           # Global rules (one .md file per rule, flat)
│   └── personal-preferences.md      # Always-on personal baseline preferences
├── skills/                          # On-demand skills (one folder per skill)
│   └── manage-personal-skills/
│       └── SKILL.md                 # Meta-skill for adding/syncing personal skills & rules
├── agents/                          # Reusable custom subagents (one .md file per agent)
├── setup.sh                         # Registers this repo in ~/.gemini/config/*.json
└── README.md
```

> **Note:** Keep `rules/` and `agents/` free of non-customization `.md` files (like `README.md`), since Antigravity scans every `.md` file directly inside those folders.

## Quick Setup (New Machine)

```bash
git clone <your-github-repo-url> ~/Documents/AGY/agent-skills
cd ~/Documents/AGY/agent-skills
./setup.sh
```

Changes take effect on your next Antigravity turn—no restart required.

Other `setup.sh` commands:

```bash
./setup.sh --status      # Check whether this repo is registered globally
./setup.sh --uninstall   # Remove this repo's entries from ~/.gemini/config/*.json
```

## Authoring Guide

### 1. Rules (`rules/<name>.md`)

Every `.md` file in `rules/` **must** start with YAML frontmatter specifying a `trigger`:

```markdown
---
trigger: model_decision   # always_on | model_decision | glob | manual
description: "When the agent should load this rule."
# globs: "*.ts, *.tsx"    # Required only when trigger is glob (quote leading *)
---

# My Rule
...
```

- Use `always_on` sparingly (keep total always-on rules short).
- Use `model_decision` for domain-specific rules so they load only when relevant.
- Use `glob` for language/file-specific conventions.
- Use `manual` for checklists you only want when explicitly `@`-mentioned.

### 2. Skills (`skills/<skill-name>/SKILL.md`)

Skills are multi-step procedures or runbooks loaded on demand (or invoked via `/<skill-name>`):

```text
skills/my-workflow/
├── SKILL.md        # Required (YAML frontmatter: name + description)
├── references/     # Optional deep docs loaded only when needed
└── scripts/        # Optional executable helpers
```

```markdown
---
name: my-workflow
description: >-
  Does X for Y. Use when the user asks to do X.
  Don't use for Z.
---

# My Workflow
...
```

### 3. Syncing Across Machines

```bash
# Pull latest changes
git pull --rebase

# Push new or edited skills/rules
git add .
git commit -m "Add <skill-or-rule-name>"
git push
```

## Using With Other AI Tools (Optional)

Because `skills/<name>/SKILL.md` follows the open Agent Skills format, you can also reuse the same `skills/` directory with other tools (e.g., Claude Code, Cursor, Codex, or `npx skills add <user>/<repo>`).
