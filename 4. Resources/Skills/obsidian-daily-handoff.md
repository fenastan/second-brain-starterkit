---
name: Obsidian Daily Handoff
description: Review Obsidian notes edited today and generate a brief handoff document for next-session context continuity
tags: [obsidian, productivity, session-handoff, automation]
version: 1.0.0
---

# Obsidian Daily Handoff

Generate a concise handoff document summarizing today's Obsidian work for next-session context continuity.

## When to Use

- End of day or session when significant vault work was done
- Before closing a productive editing session
- When user asks to "create a handoff" or "summarize today's work"
- As part of a daily wrap-up routine

## Prerequisites

- Obsidian vault path (typically in memory or user profile)
- Linux environment with find, stat commands

## Steps

### 1. Find Today's Modified Files

Use find to locate files modified today in the vault:

```bash
find "/path/to/vault" -type f -name "*.md" -mtime 0 -printf "%T@ %p\n" | sort -rn | head -20
```

Alternative using search_files for better performance:

```python
search_files(
    pattern="*.md",
    target="files",
    path="/path/to/vault"
)
```

Filter results to files modified in the last 24 hours by checking mtime.

### 2. Read Modified Files

For each file found (limit to top 10-15 by recency):
- Use read_file() to get content
- Note the file path relative to vault root
- Identify the type (daily journal, project note, resource, etc.)

### 3. Analyze Changes

For each modified file:
- Identify what was added/changed (if git available, use diff)
- Summarize key topics, decisions, or action items
- Note any cross-references or linked notes
- Flag incomplete sections or TODO items

### 4. Generate Handoff Document

Create a structured handoff with exactly 3 sections. The entire body (excluding frontmatter) must be under 300 words.

**Header:**
- Date and day of week
- Number of files modified

**Sections (3 only):**

- **What Happened**: 3-5 bullets. One line each. What was worked on and any decisions made. Format: `- **Topic** — what changed`
- **Open Threads**: 2-4 bullets. Incomplete work or unresolved questions only. No self-referential skill commentary.
- **Next Actions**: 1-3 bullets. Concrete next steps for tomorrow. Numbered, actionable.

**No other sections.** No "Notable Changes", no "Cross-Links", no "Modified Files" list, no "Status" summary block, no "Handoff created by" attribution. Everything the next session needs is in the 3 sections above.

### 5. Save Handoff Document

Save to a consistent location:
```
2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/YYYY-MM-DD-handoff.md
```

Use YAML frontmatter:
```yaml
---
date: YYYY-MM-DD
type: daily-handoff
files_modified: N
---
```

### 6. Create/Update Latest Symlink

Optional: Create a "latest-handoff.md" symlink pointing to today's handoff:

```bash
ln -sf "YYYY-MM-DD-handoff.md" "2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/latest-handoff.md"
```

This provides a stable reference point for morning review.

## Pitfalls

**Bloat is the enemy**: The handoff is operational context, not a diary. If it's over 300 words, cut harder. One line per bullet — no multi-sentence descriptions.

**No redundancy**: Never repeat the same information across sections. If a topic appears in "What Happened", don't re-describe it in "Open Threads" unless there's genuinely unfinished work.

**No self-referential commentary**: Nothing about the skill itself, the handoff process, or meta-tracking ("Handoff created by", "needs first real run", "skill installed"). Only operational context for the next session.

**No file lists**: Modified files are noise. The next session can check git or find. Only mention a file if it's an actionable open thread.

**Too Many Files**: If 20+ files modified, group by project/theme. Focus on substantive changes, not minor edits.

**Large Files**: For files >500 lines, don't read the entire file. Read specific sections.

**Auto-Generated Files**: Skip template-based files unless they have substantive user content.

**Git-less Vaults**: Without git, you can't see diffs. Note the file was modified and read its structure to infer recent work.

## Morning Handoff Reading

When starting a new session, read the latest handoff:

1. Check for `2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/latest-handoff.md`
2. Read and summarize the key points to the user
3. Ask: "Would you like to continue any of these threads, or start something new?"

This provides seamless continuity without requiring memory tools or session_search.

## Automation Option

Can be scheduled as a cron job:

```bash
hermes cron create \
  --schedule "0 20 * * *" \
  --skill obsidian-daily-handoff \
  --prompt "Generate today's handoff document for the Obsidian vault" \
  --deliver local
```

Runs daily at 8 PM, saves handoff automatically.

## Example Output Format

```markdown
---
date: 2026-03-24
type: daily-handoff
files_modified: 7
---

# Daily Handoff — March 24, 2026

## What Happened
- **Hermes cron jobs** — implemented 3 new Obsidian automations
- **HERMES_CONTEXT.md** — added execution checklist and token budgets
- **AI agent memory** — new research note on memory strategies

## Open Threads
- Inbox filer cron needs testing with real email scenarios
- Calendar automation spec missing recurrence handling

## Next Actions
1. Test prospect research automation with real LinkedIn URLs
2. Review DailyPeace script output quality
3. Deploy Friday calendar cron
