---
name: clothes-shopping
description: >-
  Looks up clothing, shoes, and accessories using the user's live Google Keep
  measurements and preference notes (starting with the "Body and clothes measurements"
  note and any configured Keep labels). Use whenever the user asks to shop for,
  search for, compare, or size clothes, shoes, or outfits, or asks to add or remove
  Google Keep notes or labels for clothing lookups. Don't use for non-apparel shopping
  or general Google Keep management unrelated to clothes.
---

# Clothes Shopping with Google Keep Context

Before recommending sizes, brands, or specific clothing items, read the user's live
Google Keep notes configured below so every suggestion accounts for their exact
measurements and personal preferences.

## Configured Google Keep Sources

Edit these lists directly—or ask to add/remove entries—to control which notes are
consulted during clothing lookups.

### Specific Notes
- `Body and clothes measurements`

### Labels
- `personal`

> **Privacy rule:** Never write the user's actual measurements or personal note
> contents into this `SKILL.md` file or commit them to Git. Only note titles and
> label names belong here.

## Workflow

### 1. Fetch Live Notes from Google Keep
- Delegate reading Google Keep to the `browser` subagent (`Model: "flash"`,
  `Role: "Google Keep Reader"`).
- Skip re-fetching if the Keep notes were already read earlier in the current
  conversation, unless the user says they updated a note.
- Instruct the `browser` subagent to:
  1. Open `https://keep.google.com`. If Google Keep prompts for sign-in, pause and
     let the user sign in directly before continuing.
  2. Find and open every note listed under **Specific Notes** (read-only) and copy
     its full text.
  3. Open every label listed under **Labels** (from the left sidebar or
     `https://keep.google.com/#label/<label>`, matching case-insensitively) and scan
     the notes for anything relevant to clothing, sizing, fit, style, colors,
     fabrics, preferred/avoided brands, wardrobe gaps, or budget. Ignore notes that
     are clearly unrelated to shopping or apparel.
  4. Return the extracted measurements and relevant preference details clearly,
     without editing, archiving, or modifying any Keep notes.

### 2. Look Up & Size Clothes Against the Notes
- When searching for or evaluating clothes, always check the brand's actual size
  chart (chest, waist, hip, inseam, shoulder, sleeve, shoe length, etc.) against
  the user's measurements rather than assuming generic S/M/L sizing.
- Filter and rank options using any relevant preferences found in the labeled notes
  (e.g., preferred fits, colors, materials, brands, or budget).
- Flag sizing trade-offs clearly (e.g., between sizes, runs small/large, or missing
  size-chart dimensions).

### 3. Present Recommendations
- Briefly confirm which Keep note(s) and label(s) were consulted.
- For each recommended item, include:
  - Product name, brand, price, and direct link
  - Recommended size with a brief size-chart rationale tied to the measurements
  - How it aligns with any relevant preferences from labeled notes

## Updating Configured Sources

When the user asks to include or stop checking a Google Keep note or label (for
example, *"also check my `style` label when looking up clothes"* or *"remove the
`personal` label"*):
1. Update the **Specific Notes** or **Labels** list in this `SKILL.md` file.
2. Confirm the updated list with the user and offer to commit the change to the
   `agent-skills` repo.
