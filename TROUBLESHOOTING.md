# Troubleshooting Guide — Second Brain × AI Starter Kit

This guide covers the most common problems users encounter with the Second Brain × AI Starter Kit, organized by category. Each entry follows the format: **Problem** → **Likely cause** → **Solution** (in order of likelihood).

---

## Table of Contents

1. [Hermes Install](#hermes-install)
2. [WSL Issues](#wsl-issues)
3. [Templater Conflicts](#templater-conflicts)
4. [Skill Loading](#skill-loading)
5. [Cron Delivery](#cron-delivery)
6. [LLM Rate Limits](#llm-rate-limits)
7. [Vault Size](#vault-size)
8. [Session Continuity](#session-continuity)

---

## Hermes Install

### "command not found: hermes" after running the install script

**Likely cause #1:** The install script modified your shell config (`~/.bashrc`, `~/.zshrc`) but your current terminal session hasn't reloaded it.

**Solution:** Run `source ~/.bashrc` (or `source ~/.zshrc`) to reload the config in your current session. Alternatively, close and reopen your terminal window.

**Likely cause #2:** The Node.js binary directory isn't in your PATH.

**Solution:** Check with `echo $PATH`. If `/usr/local/bin` or `~/.npm-global/bin` isn't listed, add it:
```bash
export PATH="$PATH:/usr/local/bin"
export PATH="$PATH:$(npm config get prefix)/bin"
```
Then add those lines to `~/.bashrc` (or `~/.zshrc`) to make them permanent.

**Likely cause #3:** The install script couldn't write to the default location due to permissions.

**Solution:** Re-run the install with explicit permissions:
```bash
npx hermes-agent setup
```
If that fails, install manually:
```bash
npm install -g @nousresearch/hermes-agent
```

### "Node.js not found" or "npm not found" during install

**Likely cause:** Node.js is not installed on your system. Hermes requires Node.js v18 or later.

**Solution #1 (Linux/Windows):** Download from [nodejs.org](https://nodejs.org) (v18 LTS or newer).

**Solution #2 (Linux):** Install via package manager:
```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

**Solution #3 (macOS):**
```bash
brew install node
```

**Solution #4 (WSL):** Node.js on Windows does NOT work for WSL. Install Node.js *inside* WSL:
```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node --version   # verify
```

### "hermes" command works but "hermes-agent" doesn't

**Likely cause:** Only the `hermes` binary was installed; `hermes-agent` is a separate CLI from an older version. The install script creates the `hermes` command but `hermes-agent` was the previous name.

**Solution:** Use `hermes` directly for all commands:
- `hermes --version` (not `hermes-agent --version`)
- `hermes setup` (not `hermes-agent setup`)
- `hermes` to start a session

### Install hangs or times out

**Likely cause #1:** Network issues downloading dependencies (especially behind a corporate firewall or VPN).

**Solution:** Set a faster npm registry:
```bash
npm config set registry https://registry.npmmirror.com
npx hermes-agent setup
```

**Likely cause #2:** Corrupted npm cache from a previous failed install.

**Solution:** Clean cache and retry:
```bash
npm cache clean --force
npx hermes-agent setup
```

**Likely cause #3:** Network is completely blocked. Fall back to manual install from source:
```bash
git clone https://github.com/nousresearch/hermes-agent
cd hermes-agent
npm install
npm run build
npm install -g .
```

### API calls fail with "401 Unauthorized" or "403 Forbidden"

**Likely cause #1:** The API key is missing or misconfigured.

**Solution:** Check your current config:
```bash
hermes config get api_key
```
If empty or wrong, set it:
```bash
hermes config set api_key sk-or-...   # your actual key
```

**Likely cause #2:** Your OpenRouter account has insufficient balance.

**Solution:** Log in to [openrouter.ai](https://openrouter.ai) and check your credits. You need at least $1 in credits for most models. Add funds if needed.

**Likely cause #3:** The model name in your config doesn't match what the provider expects.

**Solution:** Check the exact model name:
```bash
hermes config get default_model
```
Set it to a known working model:
```bash
hermes config set default_model openrouter/anthropic/claude-sonnet-4-20250514
```

**Likely cause #4:** Your API key has expired or been revoked.

**Solution:** Generate a new key on OpenRouter and update your config.

### API calls succeed but responses are extremely slow

**Likely cause #1:** You're using a large model (Claude Opus, GPT-4) that takes longer to respond.

**Solution:** Switch to a faster model like Claude Sonnet or GPT-4o-mini:
```bash
hermes config set default_model openrouter/anthropic/claude-sonnet-4-20250514
```

**Likely cause #2:** Hermes is trying to process the entire vault context on every call.

**Solution:** Reduce the context limit:
```bash
hermes config set max_context_tokens 32000
```

**Likely cause #3:** You're on a metered or throttled connection.

**Solution:** Check your network speed and consider running cron jobs during off-peak hours.

---

## WSL Issues

### Hermes can't find my vault on the Windows filesystem

**Likely cause #1:** Using a Windows-style path (backslashes, `C:\`) inside WSL.

**Solution:** Always use the WSL-equivalent path. Windows `C:\Users\Name\Vault` maps to `/mnt/c/Users/Name/Vault` inside WSL. Set the vault path accordingly:
```bash
hermes config set vault_path /mnt/c/Users/YourName/Documents/Obsidian/Second-Brain-Vault
```

**Likely cause #2:** {VAULT_PATH} wasn't replaced in CLAUDE.md.

**Solution:** Open `_governance/CLAUDE.md` in the vault. Search for `{VAULT_PATH}` and replace every occurrence with your actual vault path using WSL-format forward slashes (e.g., `/mnt/c/Users/Name/Second-Brain-Vault`).

### Files created by Hermes inside WSL don't appear in Obsidian on Windows

**Likely cause:** The vault is stored inside the WSL filesystem (`~/...` or `/home/...`) but Obsidian on Windows can't see Linux paths.

**Solution #1 (recommended):** Store your vault on the Windows filesystem under `/mnt/c/...`:
```bash
# Move your vault to Windows
mv ~/Second-Brain-Vault /mnt/c/Users/YourName/Documents/Obsidian/Second-Brain-Vault

# Update Hermes config
hermes config set vault_path /mnt/c/Users/YourName/Documents/Obsidian/Second-Brain-Vault

# Update CLAUDE.md vault path references
```

**Solution #2:** Open the WSL filesystem path in Obsidian using the `\\wsl$\` network path:
```
\\wsl$\Ubuntu\home\yourname\Second-Brain-Vault
```
But this is slower and less reliable — avoid it if possible.

### Symbolic links not working on Windows filesystem

**Likely cause:** WSL can't create symlinks on the Windows filesystem (drvfs) without extra configuration.

**Solution #1:** Enable symlink support in WSL:
```bash
sudo bash -c 'echo -e "[automount]\noptions = \"metadata,umask=22,fmask=11\"" > /etc/wsl.conf'
```
Then restart WSL (in PowerShell on Windows): `wsl --shutdown`

**Solution #2:** If obsidian-daily-handoff fails on the symlink step, it's non-essential. The handoff still works without the `latest-handoff.md` symlink.

### WSL is extremely slow when processing vault files

**Likely cause:** The vault is on the Windows filesystem (`/mnt/c/...`) and cross-filesystem I/O is slow.

**Solution #1 (performance):** Move the vault into the WSL filesystem for faster processing:
```bash
cp -r /mnt/c/Users/YourName/Documents/Obsidian/Second-Brain-Vault ~/Second-Brain-Vault
hermes config set vault_path ~/Second-Brain-Vault
```
Then open the WSL path in Obsidian (via `\\wsl$\...`).

**Solution #2 (band-aid):** Reduce the scope of cron jobs by editing the skill file to scan fewer folders.

### "wslpath: command not found" in setup script

**Likely cause:** The `wslpath` utility is missing (some minimal WSL installs don't include it).

**Solution:** This is non-critical — the setup script falls back to `$HOME`. Just enter your vault path manually when prompted. Or install `wslu`:
```bash
sudo apt install wslu
```

### Permissions errors creating files in /mnt/c/

**Likely cause:** WSL writes files as the Linux user, but Windows user permissions don't map directly.

**Solution:** Create the vault with explicit permissions in WSL:
```bash
mkdir -p /mnt/c/Users/YourName/Documents/Obsidian/Second-Brain-Vault
# Files created here will be owned by your WSL user but accessible from Windows
```

---

## Templater Conflicts

### The AI keeps writing `{{date}}` or `{{title}}` literally into notes

**Likely cause #1:** The AI is treating Templater syntax as literal text rather than processing it as template variables.

**Solution:** Remove or comment out the Templater syntax from your vault templates and CLAUDE.md. Replace `{{date}}` with a fixed placeholder like `YYYY-MM-DD` and let the AI generate actual dates. Alternatively, update the governance files to tell the AI to use fixed dates instead of Templater placeholders.

**Likely cause #2:** The AI is following the template frontmatter literally (e.g., `date: {{date}}`) and writing the raw placeholder.

**Solution:** In `_templates/Daily Note.md` and `_templates/Project Note.md`, replace Templater syntax with static examples or clear instructions:
```yaml
# Instead of:
date: {{date}}
# Use:
date: YYYY-MM-DD  # AI will replace this with today's date
```

### Templater plugin is overwriting AI-written frontmatter

**Likely cause:** The Templater plugin is configured to trigger on file creation and automatically inserts template content, overwriting what the AI wrote.

**Solution #1:** Disable Templater's "Trigger Templater on new file creation" in Obsidian settings. Only use Templater's hotkey-based insertion.

**Solution #2:** If you need auto-trigger, create a separate template directory for Obsidian-generated notes (like daily notes opened from the Calendar plugin) and use different templates than the AI uses.

### {VAULT_PATH} placeholder appearing in generated notes

**Likely cause:** The CLAUDE.md file still contains `{VAULT_PATH}` placeholders that the AI is copying into notes.

**Solution:** Search your entire vault for `{VAULT_PATH}` and `{HOME_DIR}` and replace every occurrence with your actual path:
```bash
grep -rn "{VAULT_PATH}" /path/to/your/vault/
grep -rn "{HOME_DIR}" /path/to/your/vault/
```
Edit each file to replace the placeholders with your actual vault path.

---

## Skill Loading

### "skill not found: vault-linker" (or any skill name)

**Likely cause #1:** The skill file isn't in the correct directory for your AI agent.

**Solution for Hermes:** Skills must go in `~/.hermes/skills/<skill-name>/SKILL.md`. The folder name must match the skill name exactly.
```bash
mkdir -p ~/.hermes/skills/vault-linker
cp "4. Resources/Skills/vault-linker.md" ~/.hermes/skills/vault-linker/SKILL.md
```

**Solution for Claude Code:** Skills go in `~/.claude/skills/<skill-name>.md`:
```bash
mkdir -p ~/.claude/skills
cp "4. Resources/Skills/vault-linker.md" ~/.claude/skills/vault-linker.md
```

**Likely cause #2:** You copied the skill file to the right place but then renamed it.

**Solution:** The skill filename (without extension) must match the name used in commands. `vault-linker.md` → you run it with `vault-linker`. Don't rename the files.

**Likely cause #3:** You haven't restarted your AI agent session after copying skills.

**Solution:** Exit your current Hermes session and start a new one. Skills are loaded at session start:
```bash
hermes
```

**Likely cause #4:** You copied the skill file to your Obsidian vault instead of the agent's skills directory.

**Solution:** The skills in `4. Resources/Skills/` inside your vault are the *source files*. They need to be copied to `~/.hermes/skills/<name>/SKILL.md` to be loaded by Hermes. They're not auto-detected from inside the vault.

### Skill loads but doesn't do anything when invoked

**Likely cause #1:** The skill file references `{VAULT_PATH}` which hasn't been replaced with your actual vault path.

**Solution:** Open the skill file at `~/.hermes/skills/<skill-name>/SKILL.md` and search for `{VAULT_PATH}`. Replace every occurrence with your actual vault path. The AI needs to know where your vault is to read and write files.

**Likely cause #2:** The skill expects a specific directory structure that doesn't exist in your vault yet.

**Solution:** Run the validate script to check your vault structure:
```bash
bash scripts/validate.sh /path/to/your/vault
```
Create any missing folders that the skill expects.

**Likely cause #3:** The skill requires a hash store or state file that doesn't exist yet.

**Solution:** Run the skill manually first. Many skills (like vault-linker) create their state files on first run:
```bash
# In a Hermes session, say:
run vault-linker
```

### "inbox-auto" filed notes to the wrong PARA folder

**Likely cause #1:** The AI's classification heuristic is conservative and files to a default location when uncertain.

**Solution:** Use `inbox-agent` (interactive mode) instead of `inbox-auto` for difficult items. You can also add clearer context to your `YourName.md` file so the AI understands your project structure better.

**Likely cause #2:** Your vault doesn't have enough notes yet for the AI to understand the PARA structure.

**Solution:** Add a few notes to each PARA folder manually first. The AI uses existing notes as context for where to file things. As your vault grows, classification accuracy improves.

### Skills install via setup.sh but Hermes doesn't see them

**Likely cause:** The `setup.sh` script copies skills to the correct location, but the `SKILL.md` naming convention might not match what the Hermes version on your system expects.

**Solution:** Verify the skill directory structure:
```bash
ls ~/.hermes/skills/vault-linker/
```
You should see a file named `SKILL.md` (not `vault-linker.md`). If the filename is wrong, rename it:
```bash
mv ~/.hermes/skills/vault-linker/vault-linker.md ~/.hermes/skills/vault-linker/SKILL.md
```

---

## Cron Delivery

### Cron job didn't run at the scheduled time

**Likely cause #1:** Hermes was not running at the scheduled time. Cron jobs only fire when the Hermes process is active.

**Solution:** Hermes is not a system daemon — it runs in your terminal. If your computer is off or Hermes isn't open, cron jobs won't execute. Options:
- Keep a persistent Hermes session running (e.g., on a server, Raspberry Pi, or cloud VM)
- Run Hermes on a machine that stays on 24/7
- Trigger skills manually when you open Hermes

**Likely cause #2:** The cron schedule expression is wrong.

**Solution:** List your cron jobs and verify the schedule:
```bash
hermes cron list
```
If the time is wrong, delete and recreate the cron with the correct schedule. Use standard cron syntax or natural language like "daily at 9pm".

**Likely cause #3:** Timezone mismatch. Your system timezone differs from the time you intended.

**Solution:** Check your system timezone:
```bash
timedatectl
# or
date
```
Set the cron using your local timezone. If you're in UTC+2 and set "at 9pm", it runs at 9pm local time.

### Cron job ran but produced no output

**Likely cause #1:** The skill's hash check determined nothing changed (vault-linker, for example, skips files whose content hasn't changed).

**Solution:** This is normal behavior. vault-linker stores MD5 hashes of processed files and skips unchanged files. If the vault hasn't had new content, the cron runs successfully but produces no output. Add new notes and it will process them on the next run.

**Likely cause #2:** The skill ran but found nothing to process (empty inbox, no modified files).

**Solution:** Check the skill's output by running it manually:
```bash
# In a Hermes session:
run vault-linker
```
If it works manually but shows nothing in cron, the vault hasn't had changes between runs.

### Cron output is delivered to the wrong place

**Likely cause:** The cron job was created without a `--deliver` flag, or with the wrong delivery target.

**Solution:** When creating a cron, specify where output should go:
```bash
# Deliver to your Hermes session
hermes cron create --schedule "0 21 * * *" --skill vault-linker --deliver local

# Deliver by email (if configured)
hermes cron create --schedule "0 21 * * *" --skill vault-linker --deliver email
```
Check existing crons with `hermes cron list` to see their delivery targets.

### "Can I see what my crons are doing?"

**Solution:** List all cron jobs and their status:
```bash
hermes cron list
```
For detailed output from recent runs, check Hermes logs (if available for your version) or run the skill manually.

---

## LLM Rate Limits

### "Rate limit exceeded" or "429 Too Many Requests" errors

**Likely cause #1:** You're sending requests faster than the provider allows.

**Solution:** Stagger your cron jobs by at least 30 minutes. The recommended schedule in Cron-Job-Schedule.md already accounts for this (9pm vault-linker, 10pm handoff, 11pm inbox sweep). If you're running multiple skills manually, wait 30-60 seconds between them.

**Likely cause #2:** You're on a free/limited OpenRouter tier.

**Solution:** Check your OpenRouter rate limits on their dashboard. Add payment method or upgrade to a paid plan for higher limits.

**Likely cause #3:** Multiple cron jobs are firing simultaneously.

**Solution:** Ensure no two crons are scheduled within 30 minutes of each other. If you have conflicting crons, reschedule one:
```bash
hermes cron update <cron-id> --schedule "0 22 * * *"
```

### "Context length exceeded" or token limit errors

**Likely cause #1:** Your vault is too large for the model's context window.

**Solution:** Reduce the max context tokens Hermes loads:
```bash
hermes config set max_context_tokens 16000
```
This limits how much vault context the AI reads before processing.

**Likely cause #2:** A skill is trying to read too many files at once.

**Solution:** Run skills in narrower scope. For vault-linker, run it on a single file instead of the whole vault:
```bash
# In a Hermes session:
run vault-linker path/to/specific/note.md
```

**Likely cause #3:** You're using a model with a small context window (e.g., some open-source models have 8K or 16K limits).

**Solution:** Switch to a model with a larger context window:
```bash
hermes config set default_model openrouter/anthropic/claude-sonnet-4-20250514
# Claude models typically have 100K+ context windows
```

### Costs are higher than expected

**Likely cause #1:** You're running cron jobs with expensive models (Claude Opus, GPT-4).

**Solution:** Use cheaper models for automation:
```bash
hermes config set default_model openrouter/anthropic/claude-sonnet-4-20250514
# or even cheaper:
hermes config set default_model openrouter/meta-llama/llama-3.1-70b-instruct
```

**Likely cause #2:** A skill is repeatedly processing the same files due to missing hash store.

**Solution:** Check that vault-linker's hash store exists and is working:
```bash
cat ~/Second-Brain-Vault/.claude/vault-linker-hashes.json
```
If missing or empty, run vault-linker manually once to build it. This prevents re-processing unchanged files.

**Likely cause #3:** You're running weekly synthesis skills more often than scheduled.

**Solution:** Only run vault-synthesis and journal-synthesis once per week (Sunday 9am) as recommended. These skills process the entire vault and are token-intensive.

---

## Vault Size

### Hermes is slow to start or respond with a large vault

**Likely cause #1:** The vault has hundreds or thousands of notes, and Hermes is reading them all for context.

**Solution:** Reduce the context Hermes loads:
```bash
hermes config set max_context_tokens 16000
```
This forces the AI to work with a smaller window of your vault.

**Likely cause #2:** Too many files in the vault root or in Inbox.

**Solution:** Run inbox-auto to clear the Inbox. Keep the vault structure clean — files should be in their PARA folders, not in the root. The validate script can check:
```bash
bash scripts/validate.sh /path/to/your/vault
```

### A skill times out because there are too many files to process

**Likely cause #1:** The vault has grown past what the AI can process in a single run.

**Solution:** Archive old projects to `5. Archives/`. The AI is instructed to never read or write to Archives, so moving old notes there immediately reduces scope:
```bash
mv "2. Projects/Completed-Project" "5. Archives/Completed-Project"
```

**Likely cause #2:** The vault-linker is scanning too many files in its index pass.

**Solution:** Add files you don't want linked to the exclude list in the skill file, or move reference material you don't want linked to Archives.

### Vault has duplicates or conflicting notes

**Likely cause #1:** Multiple cron runs created overlapping output files.

**Solution:** Check the Cron-Job-Schedule.md timing recommendations. Stagger jobs by 30+ minutes. If inbox-auto and vault-linker run too close together, they can create conflicting versions.

**Likely cause #2:** You manually filed a note that inbox-auto also processed.

**Solution:** inbox-auto processes everything in `1. Inbox/`. If you file something manually, move it to the correct PARA folder before inbox-auto runs, or mark it as processed.

---

## Session Continuity

### New Hermes session doesn't remember what happened yesterday

**Likely cause #1:** obsidian-daily-handoff hasn't been installed or hasn't run yet.

**Solution:** Check if the skill is installed:
```bash
ls ~/.hermes/skills/obsidian-daily-handoff/SKILL.md
```
If missing, install it:
```bash
mkdir -p ~/.hermes/skills/obsidian-daily-handoff
cp "4. Resources/Skills/obsidian-daily-handoff.md" ~/.hermes/skills/obsidian-daily-handoff/SKILL.md
```
Then run it manually once:
```bash
# In a Hermes session:
run obsidian-daily-handoff
```

**Likely cause #2:** The handoff note exists but the AI isn't reading it automatically.

**Solution:** This is expected — the AI needs a prompt to read the handoff. When starting a new session, ask: "Read the latest handoff and tell me what I was working on." For automatic reading, add a startup behavior to CLAUDE.md:
```
On session start, read the latest handoff note from 2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/latest-handoff.md and summarize it.
```

**Likely cause #3:** The handoff path uses {VAULT_PATH} which wasn't replaced.

**Solution:** Check the skill file and replace any remaining `{VAULT_PATH}` placeholders with your actual vault path.

### Daily handoff was created but says "No files modified today"

**Likely cause #1:** The vault is on the WSL filesystem and the find/stat command can't see file modification times properly.

**Solution:** If using WSL with a vault on `/mnt/c/`, file modification times may not report correctly. Move the vault inside the WSL filesystem, or run the handoff manually with a specific vault path.

**Likely cause #2:** No vault files were actually modified that day.

**Solution:** This is correct behavior. The handoff only reports on files that changed. If you didn't write anything in Obsidian that day, there's nothing to hand off. Consider writing a daily journal entry even if brief.

### Handoff notes are piling up and making the vault bloated

**Likely cause:** The handoff is creating a new file every day in `2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/`.

**Solution #1 (move to Archives):** Monthly, move old handoffs to Archives:
```bash
# Move handoffs older than 30 days
find "2. Projects/Handoffs and Session Summaries/Handoffs/Daily Handoffs/" -name "*.md" -mtime +30 -exec mv {} "5. Archives/Handoffs/" \;
```
Create the `5. Archives/Handoffs/` directory first.

**Solution #2 (automatic pruning):** Add a cleanup step to your governance files or create a monthly cron that archives old handoffs.

---

## General Debugging Tips

### Run the vault validator first

If something seems broken, run the validator to check your vault structure:
```bash
bash scripts/validate.sh /path/to/your/vault
```
This catches missing folders, missing required files, and invalid skill frontmatter.

### Check Hermes version

Know what version you're running:
```bash
hermes --version
```

### Check Hermes config

See all current settings:
```bash
hermes config list
```

### Run a skill manually

Bypass cron issues by running the skill directly in a Hermes session:
```
run vault-linker
```

### Check your API balance

If API calls are failing, check your OpenRouter balance first. This is the most common cause of "silent failures" in cron jobs.

### Still stuck?

Open a GitHub Issue at [github.com/fenastan/second-brain-starterkit](https://github.com/fenastan/second-brain-starterkit/issues) with:
- Your OS and WSL version (if applicable)
- Your Hermes version (`hermes --version`)
- The exact error message or unexpected behavior
- Your vault structure (output of `ls -la` in vault root)

---

*Last updated: 2026-05-03*
