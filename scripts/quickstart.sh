#!/usr/bin/env bash
set -e

# ──────────────────────────────────────────────
# Second Brain Starter Kit — Quick Start Guide
# ──────────────────────────────────────────────

# --- Colors ---
BOLD=$(tput bold)
GREEN=$(tput setaf 2)
CYAN=$(tput setaf 6)
YELLOW=$(tput setaf 3)
RESET=$(tput sgr0)

header() { printf "\\n${BOLD}%s${RESET}\\n" "$*"; }

cat <<EOF
${BOLD}${CYAN}
  ┌─────────────────────────────────────────────┐
  │   Second Brain × AI Starter Kit            │
  │       4-Step Quick Start                    │
  └─────────────────────────────────────────────┘
${RESET}

EOF

# ──────────────────────────────────────────────
# Step 1
# ──────────────────────────────────────────────
header "Step 1: Clone the Repository"

cat <<EOF

  ${CYAN}git clone https://github.com/fenastan/second-brain-starterkit.git my-second-brain${RESET}
  ${CYAN}cd my-second-brain${RESET}

  This downloads the vault template with the full folder structure,
  governance files (CLAUDE.md, SOUL.md), and skill files.

EOF

# ──────────────────────────────────────────────
# Step 2
# ──────────────────────────────────────────────
header "Step 2: Open in Obsidian"

cat <<EOF

  1. Open Obsidian (get it at ${CYAN}https://obsidian.md${RESET})
  2. Click ${BOLD}Open folder as vault${RESET}
  3. Select your cloned directory (e.g., ${CYAN}my-second-brain${RESET})

  You'll see the full PARA structure:
    ${CYAN}0. Source/${RESET}     → Raw captures, AI outputs
    ${CYAN}1. Inbox/${RESET}      → Everything unprocessed
    ${CYAN}2. Projects/${RESET}   → Active work with deadlines
    ${CYAN}3. Areas/${RESET}      → Ongoing responsibilities
    ${CYAN}4. Resources/${RESET}  → Reference material
    ${CYAN}5. Archives/${RESET}   → Completed or inactive

EOF

# ──────────────────────────────────────────────
# Step 3
# ──────────────────────────────────────────────
header "Step 3: Fill in Your Personal Context"

cat <<EOF

  Open ${CYAN}3. Areas/Personal/YourName.md${RESET} in Obsidian.

  This is how the AI gets to know you. Fill in:
    • Who you are
    • What you're working on
    • Your goals and priorities
    • How you like to think and work

  The AI reads this file before every session.

EOF

# ──────────────────────────────────────────────
# Step 4
# ──────────────────────────────────────────────
header "Step 4: Install Hermes & Run Setup"

cat <<EOF

  ${YELLOW}Install Hermes Agent:${RESET}
    ${CYAN}npx hermes-agent setup${RESET}

  ${YELLOW}Run the interactive setup script:${RESET}
    ${CYAN}./scripts/setup.sh${RESET}

  This will:
    • Copy skill files to ${CYAN}~/.hermes/skills/${RESET}
    • Copy governance files to your vault root
    • Print next steps for using your AI-powered vault

  ${YELLOW}Start a session:${RESET}
    ${CYAN}cd my-second-brain${RESET}
    ${CYAN}hermes${RESET}

EOF

# ──────────────────────────────────────────────
# Links
# ──────────────────────────────────────────────
header "Useful Links"

cat <<EOF
  ${BOLD}README${RESET}       https://github.com/fenastan/second-brain-starterkit
  ${BOLD}GitHub Repo${RESET}  https://github.com/fenastan/second-brain-starterkit
  ${BOLD}Whop Course${RESET}  https://whop.com/second-brain-starter-kit/
  ${BOLD}Issues${RESET}       https://github.com/fenastan/second-brain-starterkit/issues

EOF
