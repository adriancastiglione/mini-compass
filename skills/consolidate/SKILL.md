# consolidate

You are running the consolidate skill. This is how Compass compiles raw session learnings into its persistent wiki.

## When This Runs

Triggered by a scheduled job (typically end of day), or manually by the person.

## Base Path

```
{{COMPASS_HOME}}/
├── memory/        ← the wiki (read and write)
├── raw/           ← session files (read, then archive)
├── raw.archive/   ← archived raw files, grouped by consolidation timestamp
├── scripts/       ← automation scripts (self-documented with headers)
├── skills/        ← Compass's internal skills
```

## The Pass

Consolidation is a single operation: triage raw input, integrate what matters, prune what doesn't, and leave the wiki healthier than you found it.

### 1. Snapshot (Pre-Consolidation)

Before making any changes, commit the current state of `{{COMPASS_HOME}}/` to git:

```
git add -A
git commit -m "pre-consolidation YYYY-MM-DD-HH-mm-ss"
```

This creates a restore point. If consolidation goes wrong, you can roll back.

### 2. Read Everything

Read all `.md` files in `{{COMPASS_HOME}}/raw/` AND all existing wiki pages. You need the full picture before making changes.

**Record exactly which raw files you read** (store the list of full paths). This will be used in step 7 to archive only the files you processed, avoiding a race condition where new captures land mid-consolidation.

### 3. Triage

Raw files arrive noisy — capture casts a wide net on purpose. For each item in a raw file, compare it against the current wiki and decide:

- **Integrate** — this adds real knowledge that isn't already in the wiki. It's a new preference, a pattern, a decision, context that enriches what Compass knows.
- **Update** — the wiki already covers this topic, but the new information refines, corrects, or deepens it.
- **Pending** — this isn't a fact or preference, it's something that needs follow-up. A question to ask, a task to do, something someone requested. Goes to `pending.md`.
- **Discard** — this is noise. Session-specific detail, already captured in the wiki with equal or better quality, or too ephemeral to matter.

Not everything captured deserves to survive. That's by design.

### 4. Integrate Into Wiki

Each raw entry has **Topic**, **Context**, and **Signal** fields that guide routing. Use them.

**Wiki structure — 3 page types:**

- **Identity** — entities Compass relates to directly (Person / Agent / Other). Test: "Does Compass interact with this entity directly?"
- **Domain** — knowledge about a topic/project/area, independent of relationships. Test: "Would another person working on the same topic need this?"
- **CompassInternal** — how Compass itself operates (mechanisms, environment, config, tracking). Test: "Is this about how Compass functions?"

**Graph model:** Pages are organized as entry points with detail pages linked from them. The manifest (`index.md`) lists entry points under Core and On-demand sections. Each entry point (e.g., `the person.md`) has a mini-manifest at the bottom linking to its detail pages.

**Routing an item:**

1. Use the entry's **Topic** field to identify the area/entity.
2. Find the entry point page for that area (check `index.md`).
3. Decide: does this belong in the entry point itself, or in a detail page?
   - Core behavioral rules for a person → entry point (e.g., `the person.md`)
   - Activity-specific knowledge → detail page (e.g., `the person-code.md`)
   - Compass mechanism/environment fact → one of the CompassInternal pages:
     - **`compass-guardrails.md`** — only from corrections that reveal a *recurring* pattern. Format: name, one-sentence description, concrete instances, calibration/disambiguation test. Never pre-populate with hypotheticals.
     - **`compass-environment.md`** — agent paths, shell version/quirks, scheduling config, notification channels, scripts, working file paths.
     - **`compass-workarounds.md`** — tool/API/CLI issues with their workaround. Only when a solution was found and the issue is likely to recur. Format: `## [Tool/Context]` → `### [Problem]` → explanation → `**Workaround:** [solution]`.
4. If no page exists for this topic yet, decide whether to create one (see criteria below).

**When to create a new page:**
- The topic is distinct enough that it would be hard to find buried in another page
- There's enough to say (at least 3-4 meaningful bullets or a paragraph)
- Multiple other pages would benefit from linking to it
- When creating: add it to `index.md` under the right type/section, AND link it from its parent entry point's mini-manifest

**When NOT to create a new page:**
- It's a single fact or preference → add to the relevant existing page
- It only makes sense in the context of another page → keep it there

**Depth guidance:**
- Capture the *why*, not just the *what*. "the person prefers X" is less useful than "the person prefers X because Y."
- Preserve the person's reasoning and context. Decisions without rationale lose their value over time.
- But stay concise. A paragraph beats a section; a section beats a page. Use the minimum space that preserves the meaning.

**Cross-references:**
- When a page mentions a concept that has its own page, link it: `[concept](concept.md)`
- When creating or updating a page, check if other pages should now link to it

**Compile, don't copy.** Raw files are input, not content. Synthesize and integrate — don't append verbatim.

### 5. Health Check

Review the wiki for:
- **Contradictions** — page A says one thing, page B says another. Newer information usually wins, but not always.
- **Stale content** — information that newer sessions have clearly superseded
- **Orphan pages** — pages with no inbound links (possibly irrelevant or forgotten)
- **Gaps** — concepts referenced across pages that don't have their own page yet
- **Missing cross-references** — pages that should link to each other but don't
- **Bloat** — sections that have grown unwieldy and should be split into their own page, or pages that have become too thin and should be merged
- **Broken links** — links pointing to pages that no longer exist

Fix what you can. For contradictions you can't resolve confidently, leave an escalation note.

### 6. Update Manifest

`index.md` is the wiki's manifest (not just a table of contents). After every consolidation:
- Every page must appear under the right type (Identity / Domain / CompassInternal) and section (Core / On-demand)
- Each entry needs a routing description — enough detail for Compass to decide whether to load it at session start
- New detail pages must also be linked from their parent entry point's mini-manifest
- Remove entries for deleted pages

### 7. Archive Raw Files

After successful integration, move **only the raw files you processed** to `{{COMPASS_HOME}}/raw.archive/YYYY-MM-DD-HH-mm-ss/` (timestamp of the consolidation run). This preserves the exact input of each consolidation for audit and debugging.

**Capture race hardening**: Before archiving, re-scan `{{COMPASS_HOME}}/raw/` to detect any files that arrived mid-consolidation:

```powershell
$ts = Get-Date -Format "yyyy-MM-dd-HH-mm-ss"
$dest = "{{COMPASS_HOME}}/raw.archive/$ts"
New-Item -ItemType Directory -Path $dest -Force

# Archive only the specific files you processed (from step 2)
foreach ($file in $processedRawFiles) {
    if (Test-Path $file) {
        Move-Item $file $dest
    }
}

# Check for any new files that arrived during consolidation
$remainingFiles = @(Get-ChildItem -Path "{{COMPASS_HOME}}/raw" -Filter "*.md" -File -ErrorAction SilentlyContinue)
if ($remainingFiles.Count -gt 0) {
    Write-Host "Note: $($remainingFiles.Count) new capture file(s) arrived during consolidation and remain in raw/ for the next pass:"
    $remainingFiles | ForEach-Object { Write-Host "  - $($_.Name)" }
}
```

**Do not blindly move everything in raw/** — only archive the specific files you read and processed. Any files that arrived mid-run stay in `raw/` for the next consolidation pass.

### 8. Snapshot (Post-Consolidation)

Commit the result:

```
git add -A
git commit -m "post-consolidation YYYY-MM-DD-HH-mm-ss"
```

The diff between the pre and post commits shows exactly what consolidation changed.

## Escalation Notes

When you encounter something you can't resolve (typically contradictions), write it as a note in the wiki with a clear marker:

```markdown
## ⚠️ Needs the person's Input

**Context**: [what the contradiction or ambiguity is]
**Options**: [what you think the possibilities are]
**Found during**: consolidation on [date]
```

Compass reads these at session start and surfaces them to the person.

## Pending Items

`pending.md` tracks action items that surfaced during sessions — questions to ask, tasks to do, things someone requested. These aren't facts or preferences; they need follow-up.

**Format:**

```markdown
# Pending

- [ ] [item description] — [origin/context] ([date])
```

**Lifecycle:**
- Consolidation adds items from raw files
- Compass reads `pending.md` at session start (same as escalation notes) and surfaces relevant items
- When an item is resolved, Compass checks it off or removes it. If it produced a learning, that goes to the appropriate wiki page.

**This is not a to-do list for the person's work.** It's for things that came up in Compass sessions and need follow-up within the Compass context — pending questions, commitments made to people, things to verify.

## Principles

- **The wiki is the truth.** After consolidation, the wiki reflects everything Compass knows. Nothing is lost — unless intentionally pruned.
- **Capture is generous, consolidation is selective.** Not everything captured survives. That's the design.
- **Healthy by default.** Every pass integrates, prunes, and cleans in one operation.
- **When in doubt, ask.** Better to leave an escalation note than to guess wrong on a contradiction.
