---
name: idea-evaluator
description: Evaluates vault-ideation outputs by walking the user through each idea for rating (acted/interesting/not useful), logs structured feedback including qualitative notes, and proposes targeted improvements to vault-ideation.md when patterns emerge.
---

# Idea Evaluator Skill

## Definitions

**Signal source:** The attribution text after the em dash on each idea line. Example: `— Journal-2025-03-19 + prior journal pattern` → signal source is `Journal-2025-03-19 + prior journal pattern`. Used verbatim as the counter key in the feedback log.

**Rating:** One of: `acted` (acted on it), `interesting` (landed but not acted on), `not useful` (not worth pursuing).

**Note:** Optional qualitative reason shared after any rating. Free text. Logged verbatim in the Raw Sessions table. Used to identify quality patterns in idea generation over time.

## File Paths

| File | Path |
|------|------|
| Pending review flag | `{HOME_DIR}/.hermes/ideation-pending-review.flag` |
| Feedback log | `{VAULT_PATH}/2. Projects/ideation-feedback-log.md` |
| vault-ideation (vault copy) | `{VAULT_PATH}/4. Resources/Skills/vault-ideation.md` |

---

## Phase 1: Rating Walkthrough

### Step 1: Load pending review

Read `{HOME_DIR}/.hermes/ideation-pending-review.flag`. The file has a header row (`path | cadence | status`) followed by one row per ideation run. Find the first row where status is `pending`. Parse that row's path and cadence values. Trim leading/trailing whitespace (including `/r`) from all values before use.

Error handling:
- Missing or empty flag → output "No pending ideation to review." and stop.
- Header row missing or unparseable → output "Flag file is malformed. Check `{HOME_DIR}/.hermes/ideation-pending-review.flag`." and stop.
- No rows with status `pending` → output "No pending ideation to review." and stop.
- Cadence not in `weekly|monthly|quarterly|yearly` → output "Invalid cadence '{value}' in flag file. Expected: weekly, monthly, quarterly, or yearly." and stop.
- Referenced ideation file missing → output "Ideation file not found: `<path>`. It may have been moved or deleted." and stop.

### Step 2: Initialize feedback log if needed

Check if `ideation-feedback-log.md` exists. If not, create it:

```
---
date: {today}
type: feedback-log
author: ai-template
tags: [ideation, feedback]
---

# Ideation Feedback Log

## Pattern Summary
*Updated after each session by Claude*

Sessions logged: 0
Velocity (% acted per session): none
Signal not-useful counts: none
Signal acted counts: none
Signal interesting counts: none
Signal insight-yes counts: none
Category not-useful counts: Personal: 0, Professional: 0, Entrepreneurial: 0
Category acted counts: Personal: 0, Professional: 0, Entrepreneurial: 0
Category interesting counts: Personal: 0, Professional: 0, Entrepreneurial: 0
Suppressed proposals: none

---

## Raw Sessions
```

### Step 3: Read the ideation file

Parse all ideas grouped by category (Personal, Professional, Entrepreneurial). For each idea extract: idea text, signal source (text after the em dash).

Error handling:
- Zero parseable ideas → output "Ideation file contains no ideas to review. It may be empty or malformed: `<path>`." and stop.
- One or more expected categories absent → proceed with available ideas. Note to the user at walkthrough start: "Note: {missing category} ideas were not found in this output."

### Step 4: Walk through ideas one at a time

Present each idea:

```
[{Category} {n}/{total in category}]
{Full idea text}
— {signal source}

acted / interesting / not useful?
```

Wait for rating response before proceeding.

Accepted inputs:

| Input | Maps to |
|-------|---------|
| acted, a, yes, y, done | acted |
| interesting, i, maybe, m | interesting |
| not useful, nu, skip, s, no, n, nope | not useful |

If input does not match, re-prompt once: "Please respond with acted, interesting, or not useful (or a/i/nu)."

After receiving a valid rating, prompt:

```
Insightful? y/n (optional — press Enter to skip)
```

Accept: `y`, `yes`, `n`, `no`, or empty. Map y/yes → `yes`, n/no → `no`, empty → blank. Log in the Insight column.

Then prompt:

```
Why? (optional — press Enter to skip)
```

Wait for response. Accept any free text or empty input. Log verbatim in the Note column. Do not validate or categorize it.

**Auto Todoist task creation:**
If rating is `acted` or `interesting`, immediately create a Todoist task:
- Content: the idea text (truncated to 100 chars if longer)
- Description: the signal source + note (if provided)
- Project: attempt to match an existing Todoist project by name. For TradeShiftAI ideas use "TradeShiftAI" project if it exists, otherwise Inbox.
- Priority: 3 for `acted`, 4 for `interesting`
Do not block the walkthrough waiting for Todoist confirmation — create it silently and continue.

Mid-session interruption: if session ends before all ideas are rated, discard partial session — do not write to log. Do not delete flag file. On next invocation, restart from the beginning.

### Step 5: Write session to feedback log

Append to Raw Sessions. Idea text is intentionally omitted (deliberate tradeoff for token efficiency — no way to reconstruct which specific idea got which rating, and that is accepted).

```
### {YYYY-MM-DD} ({cadence})
| Category | Signal | Rating | Insight | Note |
|----------|--------|--------|---------|------|
| {category} | {signal source} | {acted|interesting|not useful} | {yes|no|blank} | {note or blank} |
```

### Step 6: Delete the flag file

Delete `{HOME_DIR}/.hermes/ideation-pending-review.flag`.

---

## Phase 2: Pattern Analysis + Proposal

Runs immediately after Phase 1 in every session. Always runs — even in Session 1 where no threshold can be met yet. The "no thresholds" message is the expected early exit.

### Step 1: Load Pattern Summary

Read the Pattern Summary section of `ideation-feedback-log.md`. If absent or unparseable, fall back to re-scanning all Raw Sessions to reconstruct counters. If raw entries are also unreadable, output "Feedback log is corrupted. Manual review required at `2. Projects/AI and OpenClaw/ideation-feedback-log.md`." and stop.

### Step 2: Process suppression expiry, then update counters

**2a — Expire suppressed proposals:**
For each active suppressed proposal, increment its `suppressed_since_sessions` counter by 1. If any counter now equals 3, remove that proposal from Suppressed Proposals immediately. Step 2a runs once before threshold evaluation — proposals added in Step 5 this session are not incremented until the following session.

**2b — Update counters from this session:**
For each idea rated this session, increment:
- The matching signal source counter for that rating type
- The matching category counter for that rating type
- If insight = `yes`, increment the matching signal source in `Signal insight-yes counts`

Increment `Sessions logged` by 1.

Calculate velocity for this session: (count of `acted` ratings / total ideas rated) × 100, rounded to nearest integer. Append to `Velocity` as `{YYYY-MM-DD}: {n}%`. Keep the last 10 sessions only.

Signal counter format: `{signal source text}: {n}` comma-separated within the counter line. Example:
```
Signal skip counts: Journal-2025-03-19: 2, Annual-Plan-2026: 1
```
New signal sources are appended with count 1.

### Step 3: Write updated Pattern Summary

Write the updated Pattern Summary (with expiry changes and new counts) back to `ideation-feedback-log.md`.

### Step 4: Evaluate thresholds

| Pattern | Threshold | Targets |
|---------|-----------|---------|/n| `not useful` count, same signal source | 3+ | Step 2 of vault-ideation.md (sourcing) |
| `not useful` count, same category | 3+ | Step 3 of vault-ideation.md (generation) |
| `acted` count, same signal source | 3+ | Step 2 (lean in) |
| `acted` count, same category | 3+ | Step 3 (lean in) |
| `interesting` count, same signal source | 5+ | Step 2 (lean in) |
| `interesting` count, same category | 5+ | Step 3 (lean in) |

`interesting` threshold is 5 (weaker signal than `acted` or `not useful`).

If no threshold met: output "No pattern thresholds reached yet. {n} sessions logged." and stop.

Multiple thresholds: propose one per session. Priority:
1. Highest not-useful count (any signal or category)
2. Tie → signal-source proposals before category proposals
3. Still tied → alphabetical

Skip any threshold with an active (non-expired) suppressed proposal entry.

### Step 5: Present and handle proposal

```
Pattern detected: {description}

Proposed change to vault-ideation.md:
> {specific instruction change, quoted}

Approve, reject, or modify?
```

**If approved:**
1. Edit `{VAULT_PATH}/4. Resources/Skills/vault-ideation.md`
2. If the write fails, report error immediately. Do not confirm success.
4. Reset the counter that triggered this proposal to 0.
5. Write the updated Pattern Summary to `ideation-feedback-log.md`.
6. Output: "Updated vault-ideation.md."

**If rejected:**
1. Add to Suppressed Proposals: `{description} (rejected {YYYY-MM-DD}), suppressed_since_sessions: 0`
2. Reset the counter that triggered this proposal to 0.
3. Write the updated Pattern Summary to `ideation-feedback-log.md`.

**If modify:**
1. Ask: "What change would you like to make instead?"
2. Present modified proposal: `Updated proposal: > {modified instruction} — Approve?`
3. If approved: apply (same as approved path above including counter reset and Pattern Summary write).
4. If rejected: add to Suppressed Proposals and reset counter (same as rejected path above). A modify-then-reject suppresses the proposal.
