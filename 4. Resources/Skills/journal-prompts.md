---
name: journal-prompts
description: Reads the latest ideation output and recent journal entries to generate open-ended journaling prompts for the upcoming week. Appends a dated section to a persistent prompt file. Run weekly, after vault-ideation.
---

# Journal Prompts Skill

## Vault Root
`{VAULT_PATH}`

## Output File
`3. Areas/Personal/Journals/Journal-Prompts.md`

---

## Step 1: Read source material

Read in this order:

**1. Latest ideation output**
Find all `Ideation-Weekly-*.md` files in `3. Areas/Personal/`. Sort newest-first. Read the most recent one.
If none exists: skip this source silently.

**2. Recent journal entries**
Scan `3. Areas/Personal/Journals/` for `.md` files modified in the last 14 days.
Sort newest-first. Fill up to 7 slots in this priority order:
1. Daily notes matching `YYYY-MM-DD.md`
2. Journal entries matching `Journal-*.md`

Always exclude:
- `_template-*`
- `Journal-Prompts.md` (the output file itself)
- `Ideation-*.md`
- Files with YAML frontmatter containing a `name:` field (skill files)

If fewer than 2 qualifying files exist, output: "Not enough recent journal material to generate prompts. Write some entries first." and stop.

**3. Prior prompts (redundancy guard)**
Read `Journal-Prompts.md` if it exists. Extract the two most recent `##` sections (weekly entries). These are used to avoid re-asking questions that have already been surfaced recently.

---

## Step 2: Identify patterns

Read all gathered source material. Look for:

- **Recurring tensions** — things named across multiple entries that remain unresolved or unexamined
- **Noticed but not explored** — observations or feelings stated briefly then moved past
- **Gaps between stated values and actual behavior** — not framed as failures, just territory worth entering
- **Emerging clarity** — something crystallizing across entries that deserves to be articulated fully
- **Spiritual/inner patterns** — only surface when the source material itself carries that register; never project it onto practical entries

For each genuine pattern, form one open-ended question. Apply these rules:

**Tone:**
- Practical/professional patterns → grounded, direct questions
- Personal/inner-life patterns → reflective, spacious questions that honor the spiritual register if present
- The goal is to provoke insight, not audit behavior

**Redundancy:**
- Cross-reference against the two prior weekly sections from Step 1
- Skip any question that is too close in substance to one asked in the last 2 weeks
- Exception: if the same pattern has surfaced again despite being asked about recently, re-ask with a different angle — going deeper rather than repeating

**Count:**
- No minimum, no maximum
- If only 2 patterns are genuinely present this week, write 2 questions
- Do not pad to reach a number. Do not cut strong patterns to stay short.

---

## Step 3: Write output

**If `Journal-Prompts.md` does not exist**, create it with this frontmatter, then append the new section:

```yaml
---
type: journal-prompts
author: ai-template
tags: [journal, prompts]
---
```

**Append a new section at the top** of the file body (after frontmatter), before any existing content. Use today's date:

```markdown
## YYYY-MM-DD

- [Question 1?]
- [Question 2?]
- [Question 3?]

---

```

The trailing `---` separator keeps weeks visually distinct as the file grows.

Preserve all existing content below the new section exactly as-is.

---

## Step 4: Confirm

Print to the conversation:

```
journal-prompts — YYYY-MM-DD
Prompts written: N
File: 3. Areas/Personal/Journals/Journal-Prompts.md
```
