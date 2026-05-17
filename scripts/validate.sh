#!/usr/bin/env bash
set -e

# ──────────────────────────────────────────────
# Second Brain Starter Kit — Vault Structure Validator
# ──────────────────────────────────────────────

# --- Colors ---
BOLD=$(tput bold)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
RED=$(tput setaf 1)
CYAN=$(tput setaf 6)
RESET=$(tput sgr0)

PASS="${GREEN}✓${RESET}"
FAIL="${RED}✗${RESET}"
WARN="${YELLOW}⚠${RESET}"

# --- Helpers ---
header() { printf "\\n${BOLD}%s${RESET}\\n" "$*"; }
check() {
  if eval "$1"; then
    printf "  ${PASS}  %s\\n" "$2"
  else
    printf "  ${FAIL}  %s\\n" "$2"
    FAILS=$((FAILS + 1))
  fi
}
warn_check() {
  if eval "$1"; then
    printf "  ${PASS}  %s\\n" "$2"
  else
    printf "  ${WARN}  %s\\n" "$2 (optional — see note)"
    WARNS=$((WARNS + 1))
  fi
}

# --- Usage ---
usage() {
  cat <<EOF
${BOLD}USAGE${RESET}
  $(basename "$0") [path-to-vault]

  Validates a Second Brain Starter Kit vault structure.

  If no path is given, the current directory is used.

${BOLD}EXAMPLE${RESET}
  $(basename "$0") ~/Documents/Obsidian/My-Second-Brain

EOF
  exit 0
}

VAULT_PATH="${1:-.}"
VAULT_PATH="${VAULT_PATH/#\~/$HOME}"

if [[ "$1" == "-h" || "$1" == "--help" ]]; then
  usage
fi

if [[ ! -d "$VAULT_PATH" ]]; then
  printf "${RED}${BOLD}ERROR${RESET}  Directory not found: ${VAULT_PATH}\\n"
  printf "  Check the path and try again.\\n"
  exit 1
fi

FAILS=0
WARNS=0

# ──────────────────────────────────────────────
cat <<EOF
${BOLD}${CYAN}
  ┌─────────────────────────────────────────────┐
  │   Second Brain Vault — Structure Validator  │
  └─────────────────────────────────────────────┘
${RESET}
EOF

VAULT_NAME="$(basename "$VAULT_PATH")"
printf "  Vault: ${CYAN}${VAULT_PATH}${RESET}\\n"
printf "  Checking: folders, required files, skill frontmatter, git remote\\n\\n"

# ──────────────────────────────────────────────
# Required Folders
# ──────────────────────────────────────────────
header "Required Folders"

REQUIRED_FOLDERS=(
  "0. Source"
  "1. Inbox"
  "2. Projects"
  "3. Areas"
  "4. Resources"
  "5. Archives"
  "_governance"
  "_templates"
  "4. Resources/Skills"
)

for folder in "${REQUIRED_FOLDERS[@]}"; do
  check "[[ -d \"${VAULT_PATH}/${folder}\" ]]" "Folder exists: ${folder}"
done

# Optional sub-folders
warn_check "[[ -d \"${VAULT_PATH}/1. Inbox/to sort\" ]]" "Sub-folder exists: 1. Inbox/to sort"
warn_check "[[ -d \"${VAULT_PATH}/1. Inbox/to research\" ]]" "Sub-folder exists: 1. Inbox/to research"
warn_check "[[ -d \"${VAULT_PATH}/1. Inbox/to keep handy\" ]]" "Sub-folder exists: 1. Inbox/to keep handy"
warn_check "[[ -d \"${VAULT_PATH}/3. Areas/Personal\" ]]" "Sub-folder exists: 3. Areas/Personal"

# ──────────────────────────────────────────────
# Required Files
# ──────────────────────────────────────────────
header "Required Files"

REQUIRED_FILES=(
  "CLAUDE.md"
  "SOUL.md"
  "1. Inbox/Welcome.md"
  "4. Resources/Cron-Job-Schedule.md"
  "4. Resources/Skills/Skill-Directory.md"
)

for file in "${REQUIRED_FILES[@]}"; do
  check "[[ -f \"${VAULT_PATH}/${file}\" ]]" "File exists: ${file}"
done

warn_check "[[ -f \"${VAULT_PATH}/3. Areas/Personal/YourName.md\" ]]" "File exists: 3. Areas/Personal/YourName.md"

# ──────────────────────────────────────────────
# Skill Files — Frontmatter Validation
# ──────────────────────────────────────────────
header "Skill Files — Frontmatter (--- blocks)"

SKILL_FILES=(
  "4. Resources/Skills/Skill-Directory.md"
  "4. Resources/Skills/idea-evaluator.md"
  "4. Resources/Skills/inbox-agent.md"
  "4. Resources/Skills/inbox-auto.md"
  "4. Resources/Skills/journal-prompts.md"
  "4. Resources/Skills/journal-synthesis.md"
  "4. Resources/Skills/obsidian-daily-handoff.md"
  "4. Resources/Skills/vault-ideation.md"
  "4. Resources/Skills/vault-linker.md"
  "4. Resources/Skills/vault-synthesis.md"
)

for skill in "${SKILL_FILES[@]}"; do
  f="${VAULT_PATH}/${skill}"
  if [[ ! -f "$f" ]]; then
    printf "  ${FAIL}  %s — file not found\\n" "$skill"
    FAILS=$((FAILS + 1))
    continue
  fi
  # Check frontmatter: file must start with "---" and have a closing "---"
  first_line=$(head -1 "$f")
  if [[ "$first_line" != "---" ]]; then
    printf "  ${FAIL}  %s — missing opening '---' frontmatter\\n" "$skill"
    FAILS=$((FAILS + 1))
    continue
  fi
  # Count occurrences of "---" at line start
  delim_count=$(grep -c '^---' "$f" || true)
  if [[ "$delim_count" -lt 2 ]]; then
    printf "  ${FAIL}  %s — missing closing '---' frontmatter\\n" "$skill"
    FAILS=$((FAILS + 1))
    continue
  fi
  # Extract frontmatter content between first pair of --- markers
  fm_content=$(sed -n '/^---/,/^---/p' "$f" | sed '1d;$d' 2>/dev/null)
  if [[ -z "$fm_content" ]]; then
    printf "  ${FAIL}  %s — frontmatter is empty\\n" "$skill"
    FAILS=$((FAILS + 1))
    continue
  fi
  printf "  ${PASS}  %s — valid frontmatter\\n" "$skill"
done

# ──────────────────────────────────────────────
# Git Remote
# ──────────────────────────────────────────────
header "Git Remote"

if [[ -d "${VAULT_PATH}/.git" ]]; then
  REMOTE=$(cd "$VAULT_PATH" && git remote -v 2>/dev/null | head -2)
  if [[ -n "$REMOTE" ]]; then
    printf "  ${PASS}  Git remote is configured\\n"
    printf "  %s\\n" "$REMOTE" | sed 's/^/         /'
  else
    printf "  ${FAIL}  No git remote configured\\n"
    printf "         Run: git remote add origin <your-repo-url>\\n"
    FAILS=$((FAILS + 1))
  fi
else
  printf "  ${WARN}  No .git directory found — not a git repository\\n"
  printf "         Run: git init && git remote add origin <your-repo-url>\\n"
  WARNS=$((WARNS + 1))
fi

# ──────────────────────────────────────────────
# Summary
# ──────────────────────────────────────────────
header "Summary"

if [[ $FAILS -eq 0 && $WARNS -eq 0 ]]; then
  printf "  ${PASS}${BOLD} All checks passed!${RESET} Your vault is ready to use.\\n"
elif [[ $FAILS -eq 0 && $WARNS -gt 0 ]]; then
  printf "  ${PASS}${BOLD} All required checks passed.${RESET} ${WARN}${WARNS} optional items flagged.\\n"
else
  printf "  ${FAIL}${BOLD} ${FAILS} check(s) failed.${RESET} Fix the issues above and re-run.\\n"
  printf "  ${WARN}${WARNS} optional warning(s).\\n"
  exit 1
fi

echo
