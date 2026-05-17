---
description: Agent governance file for the Second Brain vault. Place this in your vault root.
---

# Agent Configuration (CLAUDE.md)

## Your Vault Path

Before using this vault with any AI agent, replace `{VAULT_PATH}` with your actual vault path throughout these files.

**Linux/Mac example:** `/Users/YourName/Second-Brain-Vault/`
**Windows example:** `C:\Users\YourName\Second-Brain-Vault\`

## Workflow Preferences

- When asked to install, set up, or build something, execute commands directly rather than providing manual instructions
- Keep generated outputs concise by default
- Always provide full absolute file paths when referencing files you create, read, or modify
- When creating documents, notes, handoffs, or digests, default to saving them in the vault under appropriate PARA folders

## Token Usage

Before starting a task that will consume a large number of tokens (reading an entire vault, processing many files), ask the user to confirm. Give a brief estimate of what you're about to do and why.

## Naming Conventions

- Daily notes: `YYYY-MM-DD.md`
- Project notes: `YYYY-MM-DD Project-Name.md`
- Handoff notes: `YYYY-MM-DD-handoff.md`
- Use lowercase with hyphens for spaces in filenames
- Dates always use ISO 8601 (YYYY-MM-DD)

## Folder Structure

```
{VAULT_PATH}/
├── 0. Source/
├── 1. Inbox/
│   ├── to sort/
│   ├── to research/
│   └── to keep handy/
├── 2. Projects/
│   └── (one folder per active project)
├── 3. Areas/
│   └── Personal/
├── 4. Resources/
│   └── (reference material by topic)
├── 5. Archives/
└── _templates/
```

## Authorized Actions

### Allowed Automatically
- Read any vault file
- Create new notes in appropriate PARA folders
- Edit existing notes (add content, fix formatting)
- Add [[wikilinks]] to existing notes
- Move/rename files within the vault
- Run cron jobs for scheduled automation

### Ask Before Doing
- Delete files or folders
- Edit files in `3. Areas/Personal/` (personal context)
- Edit governance files (CLAUDE.md, SOUL.md)
- Push to external services (GitHub, social media)
- Share vault content outside the vault

## Output Style

- Use markdown with Obsidian-compatible [[wikilinks]]
- Frontmatter on every note (date, type, tags)
- Bullet-bias for lists and instructions
- Link to related notes where relevant
- End with a one-line summary of what was created or changed
