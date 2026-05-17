# Hermes + Claude Integration Guide

How to connect your vault to an AI agent that actually reads it.

---

## What You're Setting Up

- **Hermes** — the AI agent CLI that runs in your terminal and talks to your vault
- **Claude (via OpenRouter)** — the AI model that powers the agent
- **CLAUDE.md + SOUL.md** — governance files that tell the agent who you are and how to behave

Once set up, you type `hermes` and an AI is inside your vault within seconds — it reads your notes, knows your context, and can run skills (vault-linker, inbox-auto, etc.) on command.

---

## Step 1 — Install Hermes

Open your terminal and run:

```bash
npx hermes-agent setup
```

This installs everything. When it finishes, verify:

```bash
hermes --version
```

If you see `command not found`, close and reopen your terminal, then try again.

> **No Node.js?** The installer prompts you. Say yes. If it fails, download Node.js from nodejs.org and rerun.

---

## Step 2 — Get an API Key (OpenRouter)

Hermes is free. AI models cost a few cents per session.

1. Go to **openrouter.ai** and sign up
2. Go to **Keys** → create a new key
3. Copy the key (starts with `sk-or-...`)

---

## Step 3 — Configure Hermes

```bash
# Set your API key
hermes config set api_key sk-or-...PASTE-YOUR-KEY-HERE

# Set the model (Claude Sonnet is the best balance of quality/cost)
hermes config set default_model openrouter/anthropic/claude-sonnet-4

# Set your vault path (use YOUR actual path)
hermes config set vault_path /Users/YourName/Second-Brain-Vault
```

Windows/WSL example:
```bash
hermes config set vault_path /mnt/c/Users/YourName/Second-Brain-Vault
```

> Not sure of your vault path? Right-click the vault folder in Obsidian → "Show in Explorer" — that's the path.

---

## Step 4 — Update the Governance Files

The vault template has placeholder paths (`{VAULT_PATH}`) that need to be replaced with your actual path.

1. Open `_governance/CLAUDE.md` in any text editor
2. Replace `{VAULT_PATH}` with your actual vault path (e.g., `/Users/YourName/Second-Brain-Vault`)
3. **Copy CLAUDE.md to the root of your vault folder** (it needs to be at the top level, not inside `_governance/`)
4. Open `3. Areas/Personal/YourName.md` and write 3-4 sentences about who you are, what you're working on, and how you think

**YourName.md is the single most important file.** The AI reads it before every conversation. The more you put in it, the better the AI understands you.

---

## Step 5 — Run Hermes

```bash
cd /path/to/your/vault
hermes
```

You should see:
- The Hermes banner
- Memory loading
- A prompt where you can type

Test it:

```
> What's in my vault right now?
```

If it answers with actual notes from your vault, you're live.

---

## Step 6 — Run a Skill

Try vault-linker (scans your notes and adds [[wikilinks]] to related content):

```
> Run vault-linker on my vault
```

Or try inbox-auto:

```
> Run inbox-auto
```

The skills are in `4. Resources/Skills/`. The Skill-Directory.md file explains what each one does.

---

## How Claude and Hermes Work Together

| Component | What It Does |
|-----------|-------------|
| **Hermes** | The CLI agent. Installed on your machine. It reads your vault, loads your skills, manages cron jobs, and talks to the AI model. |
| **Claude (AI model)** | The brain. Hermes sends it your vault context + a task, Claude thinks about it, and sends back a response. You pay for Claude's API usage (~$0.01-0.03 per typical vault session). |
| **OpenRouter** | The middleman. One API key that gives you access to Claude, GPT, Gemini, and dozens of other models. Instead of managing separate accounts for each. |
| **CLAUDE.md** | The agent's operating instructions. Tells Hermes how to navigate your vault, what it's allowed to do, naming conventions, etc. |
| **SOUL.md** | The agent's personality. Tells Hermes how to talk to you — direct, concise, opinionated, no filler. |

You talk to Hermes. Hermes talks to Claude (via OpenRouter). Claude reads your vault (governed by CLAUDE.md + SOUL.md + YourName.md). You get answers grounded in your actual notes.

---

## Quick Reference

```bash
# Install
npx hermes-agent setup

# Configure API key and model
hermes config set api_key sk-or-...
hermes config set default_model openrouter/anthropic/claude-sonnet-4

# Set vault path
hermes config set vault_path /path/to/your/vault

# Start a session
cd /path/to/your/vault
hermes
```

---

## Common Issues

| Problem | Fix |
|---------|-----|
| `command not found` | Close and reopen terminal, or run `source ~/.bashrc` |
| `Node.js not found` | Install from nodejs.org, then rerun the setup |
| API calls failing | Check your OpenRouter balance — need at least $1 |
| `Can't find vault path` | Right-click vault folder in Obsidian → Show in Explorer |
| On Windows/WSL | Install Hermes *inside* WSL, not on Windows native |
| Hermes looks different | It updates frequently. The commands above are stable. |

---

*Full documentation: hermes-agent.nousresearch.com/docs*
*OpenRouter: openrouter.ai*