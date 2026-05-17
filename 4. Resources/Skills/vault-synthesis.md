---
name: vault-synthesis
description: Cross-vault weekly sweep that reads journals, projects, and inbox together to surface patterns, contradictions, and opportunities across the entire vault. Use when asked to run a weekly synthesis or find connections across different areas of the vault. Saves output as a dated synthesis note.
---

# Vault Synthesis Skill

## Purpose

Cross-vault version of vault-insight. Reads across all active PARA areas and finds what connects them — recurring themes, contradictions between areas, and opportunities only visible when everything is read together.

## Folders to Read

1. `{VAULT_PATH}/3. Areas/Personal/Journals/` — 7 most recent files
2. `{VAULT_PATH}/2. Projects/` — top-level project files only (no subfolders, no templates)
3. `{VAULT_PATH}/1. Inbox/` — all files (skip section if empty)

Skip always: `5. Archives/`, image files, `_template` prefixed files, `Archive -` prefixed files

## Instructions

1. Read all specified files (see Folders to Read)
2. Scan each file for linked references — Obsidian-style links `[[...]]` or explicit file paths (e.g. `{VAULT_PATH}/...`) — and read those linked files too before synthesizing
3. Build a mental map of: what is being worked on, what is being thought about, what is being avoided
4. Output the synthesis report in the format below
5. Save to `{VAULT_PATH}/3. Areas/Personal/Journals/Vault-Synthesis-[YYYY-MM-DD].md` with frontmatter:

```
---
date: [YYYY-MM-DD]
type: vault-synthesis
author: ai-template
tags: [vault-synthesis, review]
---
```

## Output Format

# Vault Synthesis — [YYYY-MM-DD]

## What Is Currently Active
2-3 sentences. What is actually being worked on and thought about across the vault right now.

## Cross-Vault Patterns
3 patterns appearing in more than one PARA area. Name the specific pattern and exactly where it appears (e.g. journal entry + project file).

## Contradictions
Where what is written in journals conflicts with what is being built or tracked in projects. State plainly — no softening. **Every claim must cite a specific journal date (e.g. "2026-04-04") that appears in the files read in Step 1. If no journal file with that date was read, the claim cannot be made.** Do NOT cite project files, checklists, or task lists — those are unreliable snapshots with unknown dependency states.

## Connections Worth Making
2-3 ideas that emerge only from reading across areas — links between projects, journal insights that should inform a project, captures that belong somewhere they aren't.

## Inbox Items to Process
If `1. Inbox/` has files: list each with a one-line summary and recommended PARA destination. Skip entirely if inbox is empty.

## One Highest-Leverage Action
The single most important thing suggested by the full cross-vault picture. Concrete and specific — not general advice.

## Rules
- Under 400 words total
- No preamble — start directly with the report header
- Patterns must name the actual recurring idea, not a vague category
- Contradictions must be direct — most useful when honest
- Output filename: `Vault-Synthesis-YYYY-MM-DD.md` (no spaces, no emojis, hyphens only)
- Confirm file saved at end of session
- If a linked file cannot be found, skip it silently
