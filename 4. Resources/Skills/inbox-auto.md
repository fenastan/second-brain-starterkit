---
name: inbox-auto
description: Non-interactive inbox processor. Maps the vault, classifies each inbox item using PARA rules, files everything automatically without confirmation, and saves a dated report to the vault. Run automatically on a schedule or manually when you want zero-interaction processing.
---

# Inbox Auto Skill

## Purpose

Automated version of inbox-agent. No proposals, no confirmation — just classify, file, and report. Ambiguous items are filed to `4. Resources/` with a review flag rather than stalling the run.

## Step 1 — Map the Vault

Run:
```
find "{VAULT_PATH}" -type d -not -path "*/5. Archives/*" -not -path "*/.obsidian/*" -not -path "*/5. Archives*"
```

Build a mental map of every active folder. This is the only source of truth for filing destinations.

## Step 2 — List Inbox Items

```
ls "{VAULT_PATH}/1. Inbox/to sort/"
```

If inbox is empty: save a report stating "Inbox was clear." and stop.

## Step 3 — Process Each Item

For each file in the inbox:

### 3a. Read the file
Read the full content.

### 3b. Classify using PARA decision framework

Ask in this order:
1. Does it have a specific goal and a finish line? → **Projects** (`2. Projects/`)
2. Is it an ongoing responsibility maintained indefinitely? → **Areas** (`3. Areas/`)
3. Is it reference material for future use? → **Resources** (`4. Resources/`)
4. Is it inactive, a test, or has no lasting value? → **Archives** (`5. Archives/`)

**Key distinctions:**
- A *list of ideas* is reference material → **Resources**, not Areas
- A *personal reflection* about an ongoing life area → **Areas/Personal**
- A *saved piece of content or knowledge* (book notes, article, how-to) → **Resources**, even if personal
- A *scratch or test file* with no real content → **Archives**
- A *spiritual post or saved reference* → **Resources** if external; **Areas/Personal/Journals** if the user's own reflection

**Filing defaults:**
- Book / resource notes → `4. Resources/`
- Dev / tech reference → `4. Resources/` (or `4. Resources/AI Tools/` if Claude/AI-specific)
- Claude / AI workflow tips → `4. Resources/AI Tools/` (append to existing note or create new)
- Journal thought (the user's voice) → append to today's daily note in `3. Areas/Personal/Journals/` under `## Late Capture`
- Project idea → identify matching active project from vault map; if unclear → `2. Projects/` (create or append to an Idea-Backlog note)
- Reference content → `4. Resources/`
- Todo / idea list → `4. Resources/` (reference material, not a project or responsibility)
- Empty / test file → `5. Archives/`

### 3c. Confidence check

- **Confident** (clear classification, existing destination folder): file immediately.
- **Uncertain** (ambiguous type or no obvious destination): file to `4. Resources/` with this note prepended to the file body:
  ```
  > *[Claude — uncertain filing, review and move if needed. Classified as: {type}]*
  ```

### 3d. Execute

**If creating a new note:**
- Add frontmatter: `date`, `type`, `author: ai-template`, `source: 1. Inbox/to sort/[filename]`, relevant `tags`
- Extract signal — strip noise, preserve key ideas
- For the user's journal voice: copy verbatim, set `author: user`
- Save to destination

**If appending:**
- Add a dated section header: `## [YYYY-MM-DD] — [brief topic]`
- Append extracted content below it

**After saving — confirm file exists, then delete inbox original:**
```
rm "{VAULT_PATH}/1. Inbox/to sort/[filename]"
```

Record the result for the report: `[original filename] → [destination path] ([confident/uncertain])`

## Step 4 — Save Report

Save a report to:
`{VAULT_PATH}/3. Areas/Personal/Inbox-Report-YYYY-MM-DD.md`

Frontmatter:
```yaml
---
date: YYYY-MM-DD
type: inbox-report
author: ai-template
tags: [inbox, weekly-report]
---
```

Report body:
```
# Inbox Report — YYYY-MM-DD

## Files Moved

| File | Destination | Confidence |
|------|-------------|------------|
| [original filename] | [destination path] | Confident / Uncertain |

## Items Flagged for Review
List any files filed with uncertainty — one line each with the destination and why it was uncertain.

## Summary
[N] files processed. [N] filed confidently. [N] flagged for review.
```

If inbox was empty:
```
# Inbox Report — YYYY-MM-DD
Inbox was clear. No files processed.
```

## Rules

- Never read any file under `5. Archives/` — treat it as if it does not exist
- Never invent folder paths — use only paths confirmed in Step 1 vault map
- Never delete an inbox file before confirming the destination file was saved
- the user's voice in journal captures must be preserved verbatim — never paraphrase
- File naming: no spaces, hyphens only, no emojis, no special characters
- All AI-authored files: `author: ai-template` in frontmatter
- All the user-authored content: `author: user` in frontmatter
- Mixed files: `author: mixed`, Claude sections prefixed with `> *[Claude]*`
- Only file to `5. Archives/` for empty or test files — never for real content
