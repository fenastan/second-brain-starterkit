#!/usr/bin/env bash
set -e

# ──────────────────────────────────────────────
# Second Brain Starter Kit — Interactive Setup
# ──────────────────────────────────────────────

# --- Colors ---
BOLD=$(tput bold)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
RED=$(tput setaf 1)
CYAN=$(tput setaf 6)
RESET=$(tput sgr0)

info()  { printf "  %s•%s %s\\n" "$CYAN" "$RESET" "$*"; }
ok()    { printf "  %s✓%s %s\\n" "$GREEN" "$RESET" "$*"; }
warn()  { printf "  %s⚠%s %s\\n" "$YELLOW" "$RESET" "$*"; }
fail()  { printf "  %s✗%s %s\\n" "$RED" "$RESET" "$*" >&2; }
header(){ printf "\\n%s==%s %s ==%s\\n" "$BOLD" "$RESET" "$*" "$BOLD"; }

# --- Detect OS ---
detect_os() {
  if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "wsl"
  elif [[ "$(uname)" == "Darwin" ]]; then
    echo "macos"
  elif [[ "$(uname)" == "Linux" ]]; then
    echo "linux"
  else
    echo "unknown"
  fi
}

OS=$(detect_os)

# ──────────────────────────────────────────────
# Header
# ──────────────────────────────────────────────
clear 2>/dev/null || true
cat <<EOF
${BOLD}${CYAN}
  ┌─────────────────────────────────────────────┐
  │   Second Brain × AI Starter Kit — Setup     │
  └─────────────────────────────────────────────┘
${RESET}
EOF

echo "  Detected OS: $OS"
echo

# ──────────────────────────────────────────────
# 1. Check / Install Hermes
# ──────────────────────────────────────────────
header "Step 1: Hermes Agent"

HERMES_FOUND=false
if command -v hermes &>/dev/null; then
  HERMES_VERSION=$(hermes --version 2>/dev/null || echo "unknown")
  ok "Hermes is already installed (${HERMES_VERSION})"
  HERMES_FOUND=true
elif npx --yes hermes --version &>/dev/null 2>&1; then
  ok "Hermes is available via npx"
  HERMES_FOUND=true
else
  warn "Hermes Agent is not installed."
  printf "  Would you like to install it now? [Y/n] "
  read -r INSTALL_HERMES
  if [[ ! "$INSTALL_HERMES" =~ ^[Nn] ]]; then
    echo "  Installing Hermes Agent via npx..."
    npx hermes-agent setup
    ok "Hermes installed. Run 'hermes setup' to configure it."
    HERMES_FOUND=true
  else
    warn "Skipping Hermes installation. You can install later with: npx hermes-agent setup"
  fi
fi

echo

# ──────────────────────────────────────────────
# 2. Vault Name
# ──────────────────────────────────────────────
header "Step 2: Vault Name"

DEFAULT_VAULT="Second-Brain-Vault"
printf "  Enter a name for your vault [${DEFAULT_VAULT}]: "
read -r VAULT_NAME
VAULT_NAME="${VAULT_NAME:-$DEFAULT_VAULT}"
ok "Vault name set to: ${VAULT_NAME}"

echo

# ──────────────────────────────────────────────
# 3. Copy Skill Files
# ──────────────────────────────────────────────
header "Step 3: Copy Skill Files"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STARTERKIT_DIR="$(dirname "$SCRIPT_DIR")"
SKILLS_SRC="${STARTERKIT_DIR}/4. Resources/Skills"

if [[ ! -d "$SKILLS_SRC" ]]; then
  fail "Skills source directory not found at: ${SKILLS_SRC}"
  fail "Make sure this script is in the scripts/ folder of the starter kit repo."
  exit 1
fi

install_skills_hermes() {
  local target="$HOME/.hermes/skills"
  mkdir -p "$target"
  local count=0
  for skill in "$SKILLS_SRC"/*.md; do
    local base
    base="$(basename "$skill" .md)"
    local skill_dir="$target/$base"
    mkdir -p "$skill_dir"
    cp "$skill" "$skill_dir/SKILL.md"
    count=$((count + 1))
  done
  echo "$count"
}

install_skills_claude() {
  local target="$HOME/.claude/skills"
  mkdir -p "$target"
  local count=0
  for skill in "$SKILLS_SRC"/*.md; do
    local base
    base="$(basename "$skill")"
    # Claude Code expects skill_name.md
    cp "$skill" "$target/$base"
    count=$((count + 1))
  done
  echo "$count"
}

SKILL_COUNT=$(ls -1 "$SKILLS_SRC"/*.md 2>/dev/null | wc -l)

echo "  Found ${SKILL_COUNT} skill files in the starter kit."
echo

# Try Hermes first, then Claude Code
INSTALLED=false
HERMES_SKILLS_DIR="$HOME/.hermes/skills"
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"

if [[ -d "$HOME/.hermes" ]] || $HERMES_FOUND; then
  mkdir -p "$HERMES_SKILLS_DIR"
  C=$(install_skills_hermes)
  ok "${C} skill files installed to ${HERMES_SKILLS_DIR}/"
  INSTALLED=true
fi

if [[ -d "$HOME/.claude" ]]; then
  mkdir -p "$CLAUDE_SKILLS_DIR"
  C=$(install_skills_claude)
  ok "${C} skill files installed to ${CLAUDE_SKILLS_DIR}/"
  INSTALLED=true
fi

if ! $INSTALLED; then
  # Install to both locations just in case
  mkdir -p "$HERMES_SKILLS_DIR"
  C1=$(install_skills_hermes)
  ok "${C1} skill files installed to ${HERMES_SKILLS_DIR}/"
  mkdir -p "$CLAUDE_SKILLS_DIR"
  C2=$(install_skills_claude)
  ok "${C2} skill files installed to ${CLAUDE_SKILLS_DIR}/"
fi

echo

# ──────────────────────────────────────────────
# 4. Copy Governance Files
# ──────────────────────────────────────────────
header "Step 4: Copy Governance Files to Vault Root"

GOV_SRC="${STARTERKIT_DIR}/_governance"
GOV_FILES=("CLAUDE.md" "SOUL.md")

if [[ ! -d "$GOV_SRC" ]]; then
  fail "Governance source directory not found at: ${GOV_SRC}"
  exit 1
fi

# Determine vault path
if [[ "$OS" == "wsl" ]]; then
  DEFAULT_VAULT_PATH="$(wslpath "$(wslvar USERPROFILE) 2>/dev/null" || echo "$HOME")/Documents/Obsidian/${VAULT_NAME}"
else
  DEFAULT_VAULT_PATH="$HOME/Documents/Obsidian/${VAULT_NAME}"
fi

printf "  Enter the full path to your vault directory [${DEFAULT_VAULT_PATH}]: "
read -r VAULT_PATH
VAULT_PATH="${VAULT_PATH:-$DEFAULT_VAULT_PATH}"
VAULT_PATH="${VAULT_PATH/#\~/$HOME}"

mkdir -p "$VAULT_PATH"

for file in "${GOV_FILES[@]}"; do
  if [[ -f "${GOV_SRC}/${file}" ]]; then
    cp "${GOV_SRC}/${file}" "${VAULT_PATH}/${file}"
    ok "${file} copied to ${VAULT_PATH}/"
  else
    warn "${file} not found in ${GOV_SRC}, skipping."
  fi
done

# Also copy Welcome.md and Cron-Job-Schedule.md
for extra in "1. Inbox/Welcome.md" "4. Resources/Cron-Job-Schedule.md" "4. Resources/Skills/Skill-Directory.md"; do
  src="${STARTERKIT_DIR}/${extra}"
  dest_dir="$(dirname "${VAULT_PATH}/${extra}")"
  mkdir -p "$dest_dir"
  if [[ -f "$src" ]]; then
    cp "$src" "${VAULT_PATH}/${extra}"
    ok "Copied ${extra} to vault"
  fi
done

echo

# ──────────────────────────────────────────────
# 5. Next Steps
# ──────────────────────────────────────────────
header "Setup Complete!"

cat <<EOF

  ${GREEN}${BOLD}Your Second Brain × AI Starter Kit is ready.${RESET}

  ${BOLD}Next Steps:${RESET}

  1. Open ${CYAN}${VAULT_PATH}${RESET} in Obsidian
     File → Open folder as vault → select that directory

  2. Fill in your personal context
     Open ${CYAN}3. Areas/Personal/YourName.md${RESET} and tell the AI about yourself

  3. Start a session with Hermes inside the vault
     ${CYAN}cd ${VAULT_PATH}${RESET}
     ${CYAN}hermes${RESET}

  4. (Recommended) Set up cron jobs
     Ask Hermes: ${CYAN}"Create a cron job that runs vault-linker every day at 9pm"${RESET}

  ${BOLD}Useful Links:${RESET}
  • README:     https://github.com/fenastan/second-brain-starterkit
  • Full Kit:   https://whop.com/second-brain-starter-kit/
  • Hermes:     https://hermes-agent.nousresearch.com/docs

EOF
