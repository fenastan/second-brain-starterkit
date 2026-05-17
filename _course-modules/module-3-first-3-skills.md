# Module 3 — Your First 3 Skills

**Duration:** 15-20 minutes
**Format:** Screen share with face picture-in-picture. Show each skill being installed and run.

## What Students Will Have After This Module
- Know what a skill is and how to install one
- Have vault-linker installed and running (most visible impact)
- Have inbox-auto installed (core automation)
- Have obsidian-daily-handoff installed (session continuity)
- Understand how skills talk to the vault

## Setup Check
- Your own Hermes session running (to demo live)
- The vault template's 4. Resources/Skills/ folder open in file manager
- A test file ready in your Inbox (for the inbox-auto demo)
- Have the Cron-Job-Schedule.md open for reference

## Script / Walkthrough

**[Full face]**

"Module 3 is where things get real. You have Obsidian. You have Hermes. Now we give Hermes instructions — these are called skills."

**[Share screen — show the Skills folder]**

"Open your vault's `4. Resources/Skills/` folder. Every skill file you see here is a set of instructions the AI follows to do a specific job. Think of them as recipe cards. The AI reads the card and follows the steps."

[open vault-linker.md briefly — scroll through it]

"This one is vault-linker. It tells the AI: scan my notes for potential connections, and add wikilinks between related content. It's my favorite skill because it has the most visible effect."

**[Full face]**

"We're going to install three skills today. In order of impact."

**[Share screen — terminal + Hermes]**

**Skill 1: vault-linker**

"Copy the vault-linker.md file to where your Hermes skills live. If you're using Hermes, that's `~/.hermes/skills/vault-linker/SKILL.md`."

[show the copy command]

"Now run it manually. In your Hermes session, say: run vault-linker"

[pause — let the AI process]

"Watch what happens. It scans your vault. It finds notes that could link to each other. It adds [[wikilinks]]."

[after it runs, open a note in Obsidian to show the new links]

"See those links? Every one of them was added by the AI. You didn't do anything. It read your content, understood the connections, and made them permanent."

**[Full face]**

"The first time you run this, it's impressive. After a week of daily runs, your vault is a rich web of connected ideas. That's the Knowledge Graph System."

**Skill 2: inbox-auto**

"Copy inbox-auto.md to your skills folder the same way."

[show the copy]

"Now drop a test file into your vault's Inbox folder. Anything — a link, a thought, a screenshot. Let me do it right now."

[create a quick test file: "# Ideas for my website" in 1. Inbox/]

"Now run `inbox-auto`."

[show it processing and filing the test note]

"It reads the file, classifies it using the PARA system, and moves it to the right folder. You'll get a report of what was filed where."

[pause]

"This is the Capture & Filing System. From now on, anything you drop in your Inbox gets processed while you sleep."

**Skill 3: obsidian-daily-handoff**

"Copy obsidian-daily-handoff.md to your skills folder."

[show the copy]

"Now run it: `obsidian-daily-handoff`."

[show it creating a handoff note]

"This creates a note summarizing what happened in your vault today. When you start a new Hermes session tomorrow, it reads this handoff and picks up exactly where you left off."

**[Full face]**

"That's the Session Continuity System. Your AI never forgets what you were working on. Every session has context from every previous session."

**[Full face — summarizing]**

"You now have three skills running. vault-linker connects your notes. inbox-auto keeps your vault clean. obsidian-daily-handoff gives your AI memory. In Module 4, we automate all of them so you never have to type a command again."

## Demo Checklist
- [ ] Show vault-linker installation and run
- [ ] Show vault-linker results in Obsidian (new wikilinks)
- [ ] Show inbox-auto installation — drop test file in Inbox
- [ ] Show inbox-auto filing the test file
- [ ] Show obsidian-daily-handoff installation and run
- [ ] Show the handoff note created

## Common Issues / Pitfalls
- **"The skill wasn't found"** — make sure the file is in the right place. For Hermes: `~/.hermes/skills/<skill-name>/SKILL.md`. Check the filename matches.
- **"vault-linker didn't add any links"** — first run often produces few results if your vault is new. Add some content and run it again.
- **"inbox-auto filed to the wrong place"** — the initial filing defaults are conservative. Use inbox-agent (interactive mode) instead until you trust the automated decisions.
- **"Where do I copy the files?"** — the skills live alongside your Hermes configuration, not inside your Obsidian vault. The 4. Resources/Skills/ folder in your vault is the reference copy.

## Links / Resources Referenced
- 4. Resources/Skills/ (in your vault)
- ~/.hermes/skills/ (Hermes skills directory)
