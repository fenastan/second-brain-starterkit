---
name: journal-synthesis
description: Reads recent journal entries and surfaces recurring themes, contradictions, and insights. Use when asked to synthesize or find patterns in recent journal entries.
---

# Journal Synthesis Skill

## Vault Path

VAULT = `{VAULT_PATH}`

Journals live at:
`$VAULT/3. Areas/Personal/Journals/`

## Instructions

### Step 1: Find 5 Most Recent Journals (Token-Efficient)

State file for incremental tracking:
```python
import os, time, subprocess

STATE_FILE = os.path.expanduser("{HERMES_DIR}journal_state/last_synthesis.txt")
os.makedirs(os.path.dirname(STATE_FILE), exist_ok=True)

VAULT = "{VAULT_PATH}"
journals_dir = f"{VAULT}/3. Areas/Personal/Journals"

result = subprocess.run(['find', journals_dir, '-type', 'f', '-name', '*.md'], capture_output=True, text=True)
files = [(os.stat(f).st_mtime, f) for f in result.stdout.strip().split('\n') if f]
files.sort(reverse=True)
top5 = [f for _, f in files[:5]]
```

### Step 2: Read Journals (Partial Read)

For each file, read only the last 100 lines (full file if under 100 lines):
```python
with open(file_path, 'r', errors='replace') as fh:
    all_lines = fh.readlines()
    content = ''.join(all_lines[-100:]) if len(all_lines) > 100 else ''.join(all_lines)
```


### Step 2b: Read Completions Log

Also read the last 50 lines of the Completions Log:
`$VAULT/3. Areas/Personal/Journals/Completions-Log.md`

This gives you a concrete record of what the user has actually shipped recently. Use it to ground the synthesis in real output, not just emotional tone.

### Step 3: Extract Execution Outcomes

Scan the 5 journal entries and Completions Log for any mentions of outcomes from ideas that were acted upon recently. Look for phrases like:
- Any explicit result or reaction from an executed idea
- Notes on what landed well or didn't move the needle
- Feedback received on work delivered

Extract these as 1-2 line execution notes. Format: `[Idea/action name]: [outcome in 1-2 lines]`. If none found, skip this section in output.

### Step 4: DO NOT follow wikilinks

Do NOT follow `[[...]]` Obsidian-style links into other notes. Only read the 5 source journal files selected above. Following wikilinks pulls in months-old notes and distorts the synthesis toward the past instead of the present. Ignore all wikilinks entirely.

### Step 5: Update State File

```python
with open(STATE_FILE, 'w') as f:
    f.write(str(int(time.time())))
```

### Step 6: Save Output to Vault

Save the synthesis to:
`$VAULT/3. Areas/Personal/Journals/Synthesis-YYYY-MM-DD.md`

Use frontmatter:
```yaml
---
date: YYYY-MM-DD
type: journal-synthesis
author: ai-template
tags: [journal, synthesis]
---
```

Then append the synthesis content below the frontmatter.

### Step 7: Output Synthesis

Output in this exact format (no preamble, start directly):

**Recurring Themes**
2-3 themes appearing across multiple entries. Specific, not vague.

**Contradiction**
One place where what the user says conflicts with what they do. State it plainly.

**Execution Outcomes** (optional — include only if outcomes found)
Results from recently acted-upon ideas. Format: `[Idea/action name]: [outcome in 1-2 lines]`. If none found, omit this section.

**One Thing Worth Acting On**
One concrete next step. Name a specific person, company, or thing. Include a deadline (today, this week, before X). Not advice.

## Rules
- Under 200 words total
- No preamble — start directly with the synthesis
- Synthesize, don't summarize or quote back
- NEVER use these phrases: "there's a tension", "there seems to be", "might suggest", "could indicate", "perhaps", "consider", "might be worth", "when you feel ready", "some tension"
