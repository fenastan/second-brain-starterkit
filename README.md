# Agent Brain — Vault Template

A PARA-compatible Obsidian vault starter with AI governance files, ready to use.

```
Second-Brain-Vault/      ← your vault (rename this)
├── 0. Source/           ← raw captures, AI outputs
├── 1. Inbox/            ← everything unprocessed
├── 2. Projects/         ← active work with deadlines
├── 3. Areas/            ← ongoing responsibilities
├── 4. Resources/        ← reference material
├── 5. Archives/         ← completed or inactive
├── _governance/         ← CLAUDE.md, SOUL.md
├── _templates/          ← daily note, project note, meeting note, etc.
├── Welcome.md           ← explains the whole system
└── Cron-Job-Schedule.md ← automation blueprint
```

## Quick Start

1. **Open in Obsidian** — Open Obsidian → "Open folder as vault" → select this folder
2. **Make it yours** — Open `3. Areas/Personal/YourName.md` and write a few sentences about who you are and what you're working on
3. **Install Hermes Agent** — Run `npx hermes-agent setup` in your terminal, then `hermes` inside your vault directory
4. **Run a skill** — The skills are in `4. Resources/Skills/`. To use one, tell Hermes to load it: e.g., "Run vault-linker on my vault"

That's it. You now have a vault with AI governance baked in. The AI reads CLAUDE.md, SOUL.md, and YourName.md before it does anything — so it knows who you are, how you think, and what you're working on.

## What's Inside

| Item | What It Is |
|------|-----------|
| `_governance/CLAUDE.md` | Agent operational rules — navigation, naming, authorized actions |
| `_governance/SOUL.md` | Agent character — tone, values, interaction style |
| `3. Areas/Personal/YourName.md` | Your context — fill this in, it's the highest-leverage file |
| `4. Resources/Skills/` | 10 AI skill files for automation |
| `_templates/` | Daily note, project note, meeting note, book note, idea capture |
| `1. Inbox/Welcome.md` | Full system walkthrough in one page |
| `4. Resources/Cron-Job-Schedule.md` | Automation blueprint for recurring AI tasks |
| `_course-modules/` | 5 written guides covering setup from zero to running |
| `_sample-outputs/` | Real examples of what the system produces |
| `TROUBLESHOOTING.md` | Common issues and fixes |

## Get the Full Course

The free template gives you the structure. The full course on Whop gives you:
- 10 production-ready skill files (inbox-auto, vault-linker, journal-synthesis, etc.)
- 5 video walkthroughs (90 min total)
- Community access + monthly live Q&A

**👉 [Agent Brain on Whop](https://whop.com/second-brain-starter-kit/)**

---

*Built for people who want their AI to actually understand them — not just index their files.*
