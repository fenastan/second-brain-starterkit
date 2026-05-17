---
name: inbox-agent
description: Interactive inbox processing agent. Maps the actual vault structure, reads each inbox item, proposes a PARA-compliant filing destination with reasoning, waits for confirmation, then moves the file. Run when asked to process the inbox or clear 1. Inbox/.
---

# Inbox Agent

## Purpose

Process raw captures from `{VAULT_PATH}/1. Inbox/` into structured notes filed to the correct PARA location. This agent maps the vault before deciding anything, proposes each filing decision before executing, and confirms success before clearing the inbox.

## Step 1 — Map the Vault

Before reading any inbox items, run:
```
find "{VAULT_PATH}" -type d -not -path "*/5. Archives/*" -not -path "*/.obsidian/*" -not -path "*/5. Archives*"
```

Build a mental map of every active folder. This is the only source of truth for filing destinations. Do not guess or invent paths.

## Step 2 — List Inbox Items

```
ls "{VAULT_PATH}/1. Inbox/"
```

If inbox is empty: report "Inbox is clear." and stop.

## Step 3 — Process Each Item (One at a Time)

For each file in the inbox, in order:

### 3a. Read the file
Read the full content.

### 3b. Classify the capture

| Type | Signals |
|---|---|
| **Book / resource notes** | Structured summary, framework, key ideas from external content |
| **Project idea** | Something to build, explore, or ship with a clear next action |
| **Journal thought** | Personal reflection, emotional content, in the user's own voice |
| **Dev / tech reference** | Code concepts, tool explanations, technical how-tos |
| **Claude / AI workflow** | Tips, prompts, skill ideas, Claude Code patterns |
| **Reference content** | Saved article, guide, how-to, or external knowledge |
| **Todo / idea list** | Mixed list of tasks, app ideas, and future concepts |
| **Empty / test file** | No meaningful content, scratch test, throwaway |

### 3c. Determine PARA destination

**PARA decision framework — ask in this order:**

1. Does it have a specific goal and a finish line? → **Projects** (`2. Projects/`)
2. Is it an ongoing responsibility that must be maintained indefinitely? → **Areas** (`3. Areas/`)
3. Is it reference material that might be useful in the future? → **Resources** (`4. Resources/`)
4. Is it inactive, irrelevant, or a test with no lasting value? → **Archives** (`5. Archives/`)

**Key distinctions that commonly cause misfiling:**
- A *list of ideas* is reference material, not an ongoing responsibility → **Resources**, not Areas
- A *personal reflection* about an ongoing life area (relationships, health, identity) → **Areas/Personal**
- A *saved piece of content or knowledge* (book notes, article, how-to) → **Resources**, even if the topic is personal
- A *scratch or test file* with no real content → **Archives**, not Areas or Resources
- A *spiritual post or saved reference* → **Resources** if it's external content; **Areas/Personal/Journals** if it's the user's own reflection

Use the vault map from Step 1. Match to the closest existing folder. Prefer appending to an existing note over creating a new one.

**Filing defaults:**
- Book / resource notes → `4. Resources/`
- Dev / tech reference → `4. Resources/` (or `4. Resources/AI Tools/` if Claude/AI-specific)
- Claude / AI workflow tips → `4. Resources/AI Tools/` (append to existing note or create new)
- Journal thought (the user's voice) → append to today's daily note in `3. Areas/Personal/Journals/` under `## Late Capture`
- Project idea → identify which active project from vault map it belongs to; if unclear, create or append to an Idea-Backlog note in `2. Projects/`
- Reference content → `4. Resources/`
- Todo / idea list → `4. Resources/` (it is reference material — a list of future possibilities, not an active project or ongoing responsibility)
- Empty / test file → `5. Archives/`

### 3d. Propose to the user

Output exactly this format for each item:

---
**[filename]**
Type: [classification]
Proposed destination: `[exact full path]`
Action: [Create new file / Append to existing / Delete (empty)]
Reason: [one sentence explaining why this destination]

Confirm? (yes / skip / override: [new path])
---

### 3e. Wait for confirmation

Do not file anything until the user responds. Accept:
- `yes` — proceed with proposed filing
- `skip` — leave in inbox, move to next item
- `override: [path]` — use the path the user specifies instead

### 3f. Execute

On confirmation:

**If creating a new note:**
- Add frontmatter: `date`, `type`, `author: ai-template`, `source: 1. Inbox/[filename]`, relevant `tags`
- Extract signal from the raw capture — strip noise, preserve key ideas
- For the user's journal voice: copy verbatim, set `author: user`
- Save to confirmed destination

**If appending:**
- Add a dated section header: `## [YYYY-MM-DD] — [brief topic]`
- Append extracted content below it
- Preserve source reference

**After saving — confirm the file exists, then delete the inbox original:**
```
rm "{VAULT_PATH}/1. Inbox/[filename]"
```

## Step 4 — Summary Report

After all items processed, output:

---
**Inbox Processing Complete**

| File | Action | Destination |
|---|---|---|
| [filename] | Created / Appended / Skipped / Deleted | [path] |

Items remaining in inbox: [n]
---

## Rules

- Only file to `5. Archives/` for empty or test files — never for real content
- Never invent folder paths — use only paths confirmed in Step 1 vault map
- Never delete an inbox file before confirming the destination file was saved
- the user's voice in journal captures must be preserved verbatim — never paraphrase
- Empty files: propose deletion, confirm before deleting
- File naming: no spaces, hyphens only, no emojis, no special characters
- All AI-authored files: `author: ai-template` in frontmatter
- All the user-authored content: `author: user` in frontmatter
- Mixed files: `author: mixed`, Claude sections prefixed with `> *[Claude]*`
