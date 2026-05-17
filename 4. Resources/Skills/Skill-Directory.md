---
date: {DATE}
type: skill-directory
---

# Skill Directory

Index of all skills included in this StarterKit. Each skill is a `.md` file you copy into your AI agent's skills folder.

## How to Install

Copy the skill file to your agent's skills directory:
- **Hermes:** `~/.hermes/skills/<skill-name>/SKILL.md`
- **Claude Code:** `~/.claude/skills/<skill-name>.md`
- **OpenCode:** Drop into your project's `.opencode/` directory

Then restart your agent session.

---

## Core Systems

### Vault Linker
Automatically adds [[wikilinks]] to vault notes by matching content against existing notes. Surfaces unlinked terms as stub candidates.

**Required by:** Knowledge Graph Loop
**Cron:** Daily at 9pm

### Inbox Auto
Non-interactive inbox processor. Maps the vault, classifies each inbox item using PARA rules, files everything automatically.

**Required by:** Capture & Filing Pipeline
**Cron:** Nightly

### Inbox Agent
Interactive inbox processing. Proposes a PARA destination for each item and waits for your confirmation before filing.

**Required by:** Capture & Filing Pipeline
**Cadence:** Weekly

### Journal Synthesis
Reads recent journal entries and surfaces recurring themes, contradictions, and one actionable insight.

**Required by:** Reflection Engine
**Cron:** Sundays at 9am

### Journal Prompts
Reads the latest ideation output and recent journals to generate open-ended journaling prompts for the week ahead.

**Required by:** Reflection Engine
**Cron:** Mondays at 8:30am

### Vault Synthesis
Cross-vault weekly sweep that reads journals, projects, and inbox together to surface patterns, contradictions, and connections.

**Required by:** Ideation Loop
**Cron:** Sundays at 9am

### Vault Ideation
Reads recent vault notes and generates a spark list of grounded ideas across Personal, Professional, and Entrepreneurial categories.

**Required by:** Ideation Loop
**Cron:** Mondays at 8am

### Idea Evaluator
Walks through vault-ideation outputs one idea at a time. Rate each as acted / interesting / not useful. Tracks patterns over time and suggests improvements.

**Required by:** Ideation Loop
**Cadence:** After each ideation run

### Obsidian Daily Handoff
Summarizes today's vault edits and saves a handoff note so your next AI session picks up where you left off.

**Required by:** Session Continuity
**Cron:** Daily at 10pm

---

## Setup Order

1. Copy ALL skill files to your agent's skills directory
2. Run vault-linker manually once (it builds the initial vault index)
3. Set up cron jobs (see Cron-Job-Schedule.md)
4. Let the system run for one week before evaluating

---

## Related Files

- `Cron-Job-Schedule.md` — schedule reference for all automation
- `_governance/CLAUDE.md` — agent governance template (place in vault root)
- `_governance/SOUL.md` — agent character template (place in vault root)
