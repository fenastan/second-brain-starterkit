# Module 2 — Hermes Install + LLM Connection

**Duration:** 15-20 minutes
**Format:** Screen share with face picture-in-picture. This is the highest-friction module — go slow, cover every edge case.

## What Students Will Have After This Module
- Hermes installed and running in their terminal
- Connected to an LLM provider (OpenRouter recommended)
- Run their first successful AI session
- Updated the vault path in their governance files

## Setup Check
- Terminal open with clean prompt
- Browser open to hermes-agent.nousresearch.com/docs and openrouter.ai
- Your own running Hermes session ready to show
- The vault template's _governance/CLAUDE.md open in an editor

## Script / Walkthrough

**[Full face]**

"This is the hardest module in the course. I'm not going to pretend it's easy. Installing a terminal-based AI agent requires some technical comfort. But I'm going to walk you through every single step — and by the end, you'll be talking to your vault."

**[Share screen — browser]**

"Step one: open the Hermes documentation at hermes-agent.nousresearch.com/docs. Scroll to the installation section. Copy the install command."

[pause]

"This is a one-liner that installs everything Hermes needs. Paste it into your terminal and hit enter."

[Show the install running successfully]

"Once it's done, verify with: `hermes --version`"

**[Full face]**

"Now you need an API key. Hermes is free, but the AI models it calls cost money. You need a provider that sells API access."

**[Share screen — openrouter.ai]**

"I recommend OpenRouter. It's a single place where you can access every major AI model — Claude, GPT, Gemini, open-source models. One account, one API key, pay-per-use."

"Sign up at openrouter.ai. Go to your dashboard and copy your API key. It'll look like a long string of random characters."

[pause]

"Now go back to your terminal. Run: `hermes config set api_key sk-or-v1-YOUR_KEY_HERE`"

[pause — show this working]

"Then run: `hermes config set default_model openrouter/anthropic/claude-sonnet-4`"

**[Full face]**

"Or pick whatever model you want. Claude Sonnet is a good balance of quality and cost. For most tasks, it costs a fraction of a cent."

**[Share screen — terminal]**

"One more config step. Let's tell Hermes where your vault lives. Run:"

```
hermes config set vault_path /Users/YourName/Second-Brain-Vault
```

"Use your actual vault path."

**[Full face]**

"Now for the most important step. Open your vault's _governance/CLAUDE.md file. You'll see `{VAULT_PATH}` scattered throughout. Replace every instance with your actual vault path."

[show this live — search and replace]

"Do the same with `{HOME_DIR}` if there are any instances. This is how the AI knows where your files are. If you skip this, nothing will work."

**[Full face]**

"Now copy the CLAUDE.md file to the root of your vault. It needs to be right in the vault folder, not in _governance/. And copy SOUL.md there too."

[show this]

**[Share screen — terminal]**

"Alright. Moment of truth. Type `hermes` in your terminal and hit enter."

[show Hermes loading — the banner, memory loading, context loading]

"You should see Hermes load up. It'll pull in your vault context, read your CLAUDE.md and SOUL.md, and be ready to talk."

[type a test: "What's in my vault right now?"]

"This is your vault, talking back to you through an AI. That's the foundation."

## Demo Checklist
- [ ] Show Hermes install from docs
- [ ] Show OpenRouter signup and API key creation
- [ ] Show `hermes config set` commands
- [ ] Show finding and replacing {VAULT_PATH} in CLAUDE.md
- [ ] Show `hermes` running successfully
- [ ] Show a test conversation with the vault

## Common Issues / Pitfalls
- **"Command not found"** — close and reopen your terminal after installing. Or run `source ~/.bashrc`.
- **"Node.js not installed"** — Hermes needs Node.js. Download from nodejs.org if the install script prompts you.
- **"Can't find my vault path"** — right-click the vault folder in Obsidian, click "Show in Explorer/Finder", copy the full path from the address bar.
- **"API calls failing"** — check your OpenRouter balance. You need at least $1 in credits.
- **"It looks different than the video"** — Hermes updates frequently. The commands are the same. If something looks off, refer to the docs.
- **"WSL / Windows issues"** — use Windows paths with forward slashes. Install Hermes inside WSL, not on Windows directly.

## Links / Resources Referenced
- hermes-agent.nousresearch.com/docs
- openrouter.ai
- nodejs.org (if needed)