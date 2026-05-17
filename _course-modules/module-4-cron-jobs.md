# Module 4 — Cron Jobs & Automation

**Duration:** 10-15 minutes
**Format:** Screen share with face picture-in-picture. Start with the Cron-Job-Schedule.md, then create crons live.

## What Students Will Have After This Module
- Understand what a cron job is and how it relates to skills
- Have the vault-linker cron running daily at 9pm
- Have the inbox sweep running nightly
- Have the daily handoff running at 10pm
- Understand the weekly schedule (Sunday synthesis, Monday ideation)
- The system now runs itself

## Setup Check
- Hermes session open
- 4. Resources/Cron-Job-Schedule.md open in Obsidian
- Have walked through the Cron-Job-Schedule.md content earlier in the course (it was shown in Intro B, referenced in Module 3)

## Script / Walkthrough

**[Full face]**

"Module 3 was manual. You typed commands and watched things happen. Module 4 makes it automatic. You set it up once and it runs forever."

**[Share screen — Obsidian, open Cron-Job-Schedule.md]**

"Open `4. Resources/Cron-Job-Schedule.md`. This is your automation blueprint. It tells you exactly what should run and when."

[scroll through]

"Let me call out the key schedule:"

- "**Daily 9pm:** vault-linker. Your notes get linked every night."
- "**Nightly:** inbox sweep. Everything in your inbox gets filed while you sleep."
- "**Daily 10pm:** daily handoff. Your AI remembers what happened today."
- "**Sunday 9am:** vault synthesis + journal synthesis. Weekly reflection."
- "**Monday 8am:** ideation. Grounded ideas for the week."

[pause]

"All of this runs automatically. You don't type anything. You just wake up to results."

**[Share screen — Hermes terminal]**

"Let's create our first cron. In your Hermes session, say:"

"Create a cron job that runs vault-linker every day at 9pm"

[show Hermes responding — the cron gets created]

"That's it. Two seconds. Now it runs every night."

"Next: Create a cron job that runs inbox-auto every night at 11pm"

[show it]

"Next: Create a cron job that runs obsidian-daily-handoff every day at 10pm"

[show it]

**[Full face]**

"Three crons. Three sentences. Your vault now runs itself."

**[Share screen — show the weekly ones if they want]**

"The weekly ones work the same way:"

"Create a cron job that runs journal-synthesis every Sunday at 9am"
"Create a cron job that runs vault-ideation every Monday at 8am"
"Create a cron job that runs journal-prompts every Monday at 8:30am"

[pause]

"That's the full schedule. About 5 minutes to set up. After that, the system runs on its own."

**[Full face]**

"What this means practically: you drop things in your Inbox during the day. The next morning, everything is filed, linked, and your AI knows where you left off. On Monday, you have fresh ideas. On Sunday, you see patterns in your week."

"The system compounds. It gets smarter every cycle."

## Demo Checklist
- [ ] Show Cron-Job-Schedule.md in Obsidian
- [ ] Create vault-linker cron (9pm daily)
- [ ] Create inbox-auto cron (11pm nightly)
- [ ] Create obsidian-daily-handoff cron (10pm daily)
- [ ] Optionally create weekly synthesis/ideation crons
- [ ] Verify crons are listed

## Common Issues / Pitfalls
- **"The cron didn't run"** — Hermes needs to be running for crons to fire. If you shut down your computer, crons won't run while it's off. This is expected for a local-first system.
- **"Can I change the time?"** — Yes. Just say "change the vault-linker cron to run at 8pm instead."
- **"Can I see all my crons?"** — Say "list my cron jobs" in any Hermes session.
- **"What if I don't want inbox-auto running nightly?"** — Set it to weekly instead, or use inbox-agent (interactive, asks for confirmation before filing).

## Links / Resources Referenced
- 4. Resources/Cron-Job-Schedule.md (in your vault)
