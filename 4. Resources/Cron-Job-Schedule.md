---
date: {DATE}
type: reference
---

# Cron Job Schedule

Walk through your vault with the AI agent and create these cron jobs using natural language prompts.

Example prompt:
> "Create a cron job that runs vault-linker every day at 9pm and delivers the output to me"

---

## Daily Schedule

| Time | Job | Skill | What It Does |
|------|-----|-------|-------------|
| 9:00 PM | Vault Linker | vault-linker | Adds [[wikilinks]] to notes modified in the last 24h. Surfaces stub candidates for new notes. |
| 10:00 PM | Daily Handoff | obsidian-daily-handoff | Summarizes today's vault edits and saves a handoff note for session continuity. |
| Nightly | Inbox Sweep | inbox-auto | Files everything in the inbox automatically using PARA rules. |

## Weekly Schedule

| Day | Time | Job | Skill |
|-----|------|-----|-------|
| Sunday | 9:00 AM | Vault Synthesis | vault-synthesis + journal-synthesis |
| Monday | 8:00 AM | Ideation | vault-ideation |
| Monday | 8:30 AM | Journal Prompts | journal-prompts |
| Weekly | (your choice) | Inbox Review | inbox-agent (interactive) |

---

## How to Create Cron Jobs

In any Hermes session, say:
- "Create a cron job that runs vault-linker every day at 9pm"
- "Schedule vault-ideation for Mondays at 8am"
- "Create a daily handoff cron that runs at 10pm every night"

Your agent will handle the scheduling. You just describe what you want.

---

## Notes

- Stagger your cron jobs by at least 30 minutes so they don't run simultaneously
- The inbox sweep can run nightly OR you can use inbox-agent weekly (interactive) — pick one style
- Start with vault-linker and daily handoff first, then layer in the weekly reflection/ideation jobs
