---
name: vault-linker
description: Automatically adds [[wikilinks]] to vault notes by matching content against existing notes. Surfaces unlinked named entities as stub candidates for review. Run manually on a single note or via nightly cron across recently modified notes.
---

# Vault Linker Skill

## Vault Root
`{VAULT_PATH}`

## Usage
- **Manual:** invoked with a single file path argument — runs on that note only
- **Cron:** no argument — targets all notes whose mtime falls within the 24 hours prior to run time

---

## Step 1: Determine Target Notes

**Manual mode:**
The target is the single file path provided as the argument. Read that file only.

**Cron mode:**
Scan all `.md` files in:
- `2. Projects\`
- `3. Areas\`
- `4. Resources\`

(The `1. Inbox\` folder is never scanned for link candidates — it is write-only for this skill.)

For each file, check if its file system mtime falls within the 24 hours prior to the current run time. Collect qualifying files as candidates.

**Hash check (both modes):**
Load `{VAULT_PATH}/.claude/vault-linker-hashes.json`. If the file does not exist, create it as an empty JSON object `{}` and save it.

For each candidate file, compute an MD5 hash of the file body (everything after the closing `---` of the frontmatter block, or the full file if no frontmatter). Compare to the stored hash for that file's absolute path.

- If hash matches stored value: skip this file (body unchanged since last run)
- If hash differs or path is absent from store: process this file

If no files remain after hash check (cron mode): exit silently with no output.

---

## Step 2: Build Vault Index

Scan all `.md` files in `2. Projects\`, `3. Areas\`, `4. Resources\` (full scan, not just today's files).

**Always exclude from index:**
- All files in `4. Resources\AI Tools\Skill Directory\`
- Files whose name starts with `_template-`
- Anything in `5. Archives\` — never read or write this folder

For each included file, extract:
- **Primary term**: the filename stem (e.g., `Ra-Material.md` → primary term is "Ra-Material", normalized to "Ra Material" for matching, link target is `Ra-Material`)
- **Aliases**: any values listed under `aliases:` in the file's frontmatter. Each alias is an independent match term for the same link target.

Build the index as a lookup structure:
```
{
  "ra material": { "link_target": "Ra-Material", "display_form": "Ra Material" },
  "ra": { "link_target": "Ra-Material", "display_form": "Ra" },   // if "Ra" is an alias
  "scispot": { "link_target": "Scispot", "display_form": "Scispot" }
}
```
All keys are lowercase. Hyphens and underscores in primary terms are converted to spaces for the key.

---

## Step 3: Apply Links (in-place, no review)

For each target note:

1. Read the file. Split into two parts:
   - **Frontmatter**: the block between the opening `---` and closing `---` (if present)
   - **Body**: everything after the frontmatter

2. Only operate on the body. Do not touch frontmatter.

3. Identify body sections to skip entirely:
   - Fenced code blocks: content between ` ``` ` delimiters
   - Inline code: content between single backtick `` ` `` delimiters
   - Existing wikilinks: content already inside `[[...]]`

4. Scan the remaining body text for matches against the vault index. Apply these rules for every match:

   **Word-boundary rule (applies to all match types):** the matched term must begin and end at a word boundary — it must not be a substring of a larger word. Use regex word boundaries (`\b`) or equivalent. Example: "Ra" must not match inside "dramatic" or "extra."

   **`.md` suffix rule:** if the matched term appears immediately followed by `.md` in the source text (e.g., "CLAUDE.md"), treat the full string including `.md` as the display text and use a pipe alias: `[[CLAUDE|CLAUDE.md]]`. Do not wrap only the stem and leave `.md` dangling outside the link.

   **Exact match (case-insensitive):** matched text is wrapped as-is.
   - "scispot" → `[[scispot]]`
   - "Scispot" → `[[Scispot]]`
   - "SCISPOT" → `[[SCISPOT]]`
   (Obsidian resolves wikilinks case-insensitively — no pipe alias needed for exact matches.)

   **Alias match:** the alias text is wrapped with the canonical filename as the link target.
   - If `Ra-Material.md` has alias "Ra" and text says "according to Ra" → `[[Ra-Material|Ra]]`

   **Normalized match (hyphen↔space variant):** matched text is wrapped with canonical filename as link target.
   - "Ra material" → `[[Ra-Material|Ra material]]`

5. **First occurrence only per term per note.** Once a term has been linked in this note, skip all subsequent occurrences. Track linked terms in a set for the current note.

6. Write the modified body back to the file. Preserve the frontmatter block exactly — do not alter it.

7. Count total links added across all processed notes.

8. Update hash store: set `{ "absolute/path/to/file.md": "new_md5_hash" }` for each processed file. Save updated `{VAULT_PATH}/.claude/vault-linker-hashes.json`.

---

## Step 4: Surface Stub Candidates

After processing all target notes, identify terms that:
- Are named entities: a person, company, tool, project, concept, or place — use judgment
- Have no existing note in the vault index
- Meet the frequency threshold:
  - **Manual mode:** appears more than once in the single target note
  - **Cron mode:** appears more than once in any single target note, OR appears in at least 2 different target notes (even once each)

For each candidate, record: the term, total mention count, and which source notes it appeared in.

Exclude generic words, common nouns, and terms that are clearly not note-worthy entities.

Also surface **near-matches** here: phrases encountered in Step 3 that seemed to refer to an existing vault note but did not meet the confidence threshold for auto-linking (e.g., "the Ra channelings" when `Ra-Material.md` exists). Flag these with a note: "possible match for [[Ra-Material]] — confirm?"

**Near-match heuristic:** flag a phrase if it contains all the tokens of an indexed term but with filler words between them, different word order, or a possessive/plural form (e.g. "Ra material teachings" or "the Law of One's teachings" when `Ra-Material` and `Law-Of-One` are indexed). Do NOT flag based on phonetic similarity alone or single-word overlap with common terms.

---

## Step 5: Write Stubs File to Inbox

If there are zero stub candidates: skip this step.

Target file: `1. Inbox\vault-linker-stubs-YYYY-MM-DD.md` (use today's date).

**If the file does not exist:** create it with this frontmatter, then append the run section:
```yaml
---
date: YYYY-MM-DD
type: vault-linker-review
author: ai-template
tags: [vault-linker, review]
---
```

**If the file already exists:** append only — do not overwrite. Previous pending stubs must be preserved.

Append the following section:
```markdown
## vault-linker run — YYYY-MM-DD HH:MM

1. [Term] (mentioned Nx in [source note(s)]) — create [[Title-Case-Term]]?
2. [Term] (mentioned Nx across N notes) — create [[Title-Case-Term]]?

3. [Phrase] — possible match for [[Existing-Note]]? (confirm before linking)
```

Near-matches appear as a separate set at the bottom of the section.

---

## Step 6: Print Run Summary

Print to the conversation:
```
vault-linker — YYYY-MM-DD
Notes processed: N
Links added: N
Stub candidates: N (appended to Inbox for review)
```

If stub candidates is 0, omit the third line.

---

## Stub Approval Flow

When the user says "approve stubs [numbers] from vault-linker-stubs-[date]":

1. Read `1. Inbox\vault-linker-stubs-[date].md`
2. Identify the stub entries matching the approved numbers
3. For each approved stub:
   a. **Before creating the stub:** if the term appears to be a person or active project (rather than a concept, tool, or resource), ask the user which PARA folder to use before writing. Otherwise default to `4. Resources\`.
    b. Create a new note at the approved location with this exact format:
       ```yaml
       ---
       date: YYYY-MM-DD
       type: stub
       author: ai-template
       tags: []
       ---

       # Term Name
       ```
   c. Before running the back-link pass: clear the stored hash for each source note by removing its entry from `vault-linker-hashes.json`. This forces Step 3 to process those files even though they were already processed in the current run.
    d. Run Step 3 (linking pass) on all source notes listed for that stub — the term is now in the vault index and will be auto-linked in those notes. The hash for each source note will be re-recorded after the pass.

4. Print: "Created [N] stub notes. Applied links in [N] source notes."



---

## Rules
- Never read or write `5. Archives\`
- Never create root-level files in the vault
- Stub notes default to `4. Resources\` — ask the user if a different folder is more appropriate
- Hash store lives at `{VAULT_PATH}/.claude/vault-linker-hashes.json` — outside the vault
- Stubs file is always appended, never overwritten
- First occurrence only per term per note
