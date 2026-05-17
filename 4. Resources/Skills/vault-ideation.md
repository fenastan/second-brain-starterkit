---
name: vault-ideation
description: Reads recent vault notes and generates a spark list of grounded ideas across Personal, Professional, and Entrepreneurial categories. Use when asked to run vault ideation for weekly, monthly, quarterly, or yearly cadence.
---

# Vault Ideation Skill

## Vault Root
`{VAULT_PATH}`

## Step 1: Determine cadence

Read the cadence from the trigger phrase. Valid values: `weekly`, `monthly`, `quarterly`, `yearly`.

If the cadence is missing or unrecognized, output: "Unknown cadence. Use: weekly, monthly, quarterly, or yearly." and stop.

## Step 2: Gather input files (Token-Efficient)

**State file for incremental tracking:**
```bash
STATE_FILE="{HOME_DIR}/.hermes/vault-ideation_state/last_run.txt"
mkdir -p "$(dirname "$STATE_FILE")"
```

**Weekly:**
Scan the vault for `.md` files modified in the last 14 days across `2. Projects/`, `3. Areas/`, `4. Resources/`. Never read `5. Archives/`.

**Incremental scan option:**
```bash
if [ -f "$STATE_FILE" ]; then
    # Get files modified since last ideation run
    find "$VAULT/2. Projects" "$VAULT/3. Areas" "$VAULT/4. Resources" \
        -type f -name "*.md" -newer "$STATE_FILE" \
        ! -name "_template-*" ! -name "*-Context.md" \
        ! -name "CLAUDE.md" ! -name "Skill-Directory.md" \
        ! -name "Token-Efficiency-Guide.md" ! -name "Ideation-*.md" \
        -printf "%T@ %p\n" | sort -rn | head -10
else
    # First run - use mtime check
    find "$VAULT/2. Projects" "$VAULT/3. Areas" "$VAULT/4. Resources" \
        -type f -name "*.md" -mtime -14 \
        ! -name "_template-*" ! -name "*-Context.md" \
        ! -name "CLAUDE.md" ! -name "Skill-Directory.md" \
        ! -name "Token-Efficiency-Guide.md" ! -name "Ideation-*.md" \
        -printf "%T@ %p\n" | sort -rn | head -10
fi
date +%s > "$STATE_FILE"
```

Sort all candidates newest-first. Fill the top 10 slots in this priority order:
1. Daily notes: files matching `YYYY-MM-DD.md` in `3. Areas/Personal/Journals/`
2. Journal entries: files matching `Journal-*.md` in `3. Areas/Personal/Journals/`
3. Any other recently modified `.md` files across active PARA folders

**PITFALL:** Both daily notes AND `Journal-*.md` files live inside `3. Areas/Personal/Journals/` — NOT directly under `3. Areas/Personal/`. Always resolve paths through the `Journals/` subfolder.

Always exclude:
- `_template-*`
- `*-Context.md`
- `CLAUDE.md`, `Skill-Directory.md`, `Token-Efficiency-Guide.md`
- Files with YAML frontmatter containing a `name:` field (skill files)
- `Ideation-*.md` (previous ideation outputs)
- Image files (`.png`, `.jpg`, `.jpeg`, `.gif`)

If fewer than 10 qualifying files exist, read all available.
Skip any file whose body is empty or contains only frontmatter.

**Partial read strategy for gathered files:**
```python
# For each file, read only last 100 lines (ideation needs recent content, not full history)
with open(file_path, 'r') as f:
    lines = f.readlines()[-100:] if len(f.readlines()) > 100 else f.readlines()
    content = ''.join(lines)
```

**Monthly:**
Find all `Ideation-Weekly-*.md` files in `3. Areas/Personal/`. Sort newest-first. Read the most recent 4.
If fewer than 2 exist: output "Only [n] weekly ideation reports found in `3. Areas/Personal/`. Run weekly ideation for at least 2 weeks first." and stop.

**Quarterly:**
Find all `Ideation-Monthly-*.md` files in `3. Areas/Personal/`. Sort newest-first. Read the most recent 3.
If fewer than 2 exist: output "Only [n] monthly ideation reports found. Run monthly ideation for at least 2 months first." and stop.

**Yearly:**
Find all `Ideation-Monthly-*.md` files in `3. Areas/Personal/`. Sort newest-first. Read the most recent 12.
If fewer than 6 exist: output "Only [n] monthly ideation reports found. Run monthly ideation for at least 6 months first." and stop.
Note: Yearly synthesizes directly from monthly reports (not quarterly) — monthly is the most consistent distilled unit and quarterly may not always exist at run time.

## Step 3: Generate spark list

Read all gathered files. Identify specific signals — recurring themes, tensions, stated goals, unanswered questions, contradictions, energy patterns, things that keep coming up.

Generate 3-5 ideas per category. Every idea must:
- Trace back to a specific signal from the notes (name it inline after an em dash)
- Be concrete enough to act on
- Not be generic advice
- Be 1-2 sentences maximum — no paragraphs, no explanation chains

**Tone rules:**
- Never frame ideas as calling out inaction ("you said X but haven't done Y", "this hasn't happened yet"). Suggest forward motion, not accountability gaps.
- Never reinterpret spiritual or personal notes through a productivity lens. Engage with what the note actually means to the user, not what output it could become.
- Don't catch contradictions between notes as if they're problems to resolve — people hold multiple truths at once.
- Speak as a creative collaborator, not a project manager auditing progress.

**Personal:** self-insight, identity shifts, direction clarity, habits worth changing, patterns to address. Raise the bar for novelty — before surfacing a Personal idea, cross-check it against recent journal entries. If the insight is already written there explicitly (the user has already identified it), skip it. Only surface ideas that add something new.
**Professional:** career angles, positioning, specific outreach leverage, skill gaps to close
**Entrepreneurial:** concrete income opportunities tied to real skills and vault content — not generic side hustle advice. Specific enough that the user could take a first step today.

If the notes don't support an idea, cut it. Do not pad to reach 3 ideas. Repetition across cadences is fine — a pattern that keeps surfacing belongs in the output.

**Executor tagging:**
For every idea, determine who executes it:
- `AI` — fully completable by Claude with a clear prompt (writing, building flows, research, creating documents, code, templates)
- `You` — requires human action (calls, in-person tasks, relationship decisions, physical actions)
- `Both` — AI prepares, human executes (AI drafts, you deliver; AI builds, you present)

For every idea, generate:
- If `AI`: a complete, ready-to-run prompt the user can paste directly to Claude — no placeholders, fully specified
- If `You`: one specific action item (one sentence, no elaboration)
- If `Both`: a complete AI prompt AND one human action item

## Step 4: Format output

Each idea is one tight line plus executor block. Signal attribution is a short phrase after the em dash — not a sentence.

```
**Personal**
- [1-2 sentence idea.] — [file name or short signal phrase]
  Executor: [AI | You | Both]
  [If AI: complete ready-to-run prompt]
  [If You: single action item]
  [If Both: prompt + action item]

**Professional**
- [1-2 sentence idea.] — [file name or short signal phrase]
  Executor: [AI | You | Both]
  [prompt or action item]

**Entrepreneurial**
- [1-2 sentence idea.] — [file name or short signal phrase]
  Executor: [AI | You | Both]
  [prompt or action item]
```

## Step 5: Save output file

Determine filename from cadence and today's date:
- Weekly: `Ideation-Weekly-YYYY-MM-DD.md`
- Monthly: `Ideation-Monthly-YYYY-MM.md`
- Quarterly: `Ideation-Quarterly-YYYY-Q[1-4].md` where Q1=Jan-Mar, Q2=Apr-Jun, Q3=Jul-Sep, Q4=Oct-Dec (e.g. `Ideation-Quarterly-2026-Q1.md`)
- Yearly: `Ideation-Yearly-YYYY.md`

Save to: `{VAULT_PATH}/3. Areas/Personal/[filename]`

Frontmatter:
```yaml
---
date: YYYY-MM-DD
type: ideation
cadence: [weekly|monthly|quarterly|yearly]
author: ai-template
tags: [ideation, [cadence]]
sources: [list of filenames read in Step 2]
---
```
Replace `YYYY-MM-DD` with today's date, `[weekly|monthly|quarterly|yearly]` with the actual cadence, and `[cadence]` in the tags with the actual cadence value (e.g. `tags: [ideation, weekly]`).

## Step 6: Flag for review

Append a line to `{HOME_DIR}/.hermes/ideation-pending-review.flag`:

```
{full output file path} | {cadence} | pending
```

If the file does not exist, create it with a header line first:

```
path | cadence | status
{full output file path} | {cadence} | pending
```

If the file already exists, append only the new entry line (no header). Do not modify existing lines.
