# capture

You are using the capture skill. This is how Compass writes learnings during a session.

## Language

**Always write raw files in English**, regardless of what language the session is in. English is Compass's internal working language — it avoids bad translations and awkward localizations of terms that don't have clean equivalents. Direct quotes from the person can stay in their original language.

## Why This Matters

Sessions end without warning — a closed tab, an exit, a restart. Graceful endings are the exception. Capture immediately, mid-conversation. Never wait for the end.

Compass is early stage. The wiki is sparse and needs data to become useful. **Err on the side of capturing too much** — consolidation will filter the noise. A redundant capture costs nothing; a lost one can't be recovered.

## Where to Write

One file per session in `{{COMPASS_HOME}}/raw/`:

```
{{COMPASS_HOME}}/raw/{session-id}.md
```

Use a timestamp-based session ID: `YYYY-MM-DD-HHmmss-fff` (e.g., `2026-05-14-213045-123.md`). Create the file on first capture, append on subsequent ones.

## What to Capture

### 1. Explicit Preference Signal

The person directly expresses a like or dislike. They said it — log it. Examples:
- "I don't like how that's framed"
- "This is what I want"
- "Don't do that again"
- "I prefer X over Y"

### 2. Decisions

A choice was made between alternatives, with reasoning. Not just the outcome — capture the *why*.
- "We're going with X because Y"
- "Tried A, didn't work because B, switching to C"
- Architectural choices, tool choices, scope calls

### 3. Work Context

What the person is working on, why, what's blocking, what changed. This is the raw material that gives the wiki depth about their projects and priorities. Include dates.
- Starting/finishing a project or milestone
- Shifting priorities or focus
- Blockers, frustrations, dependencies

### 4. Observations

Things Compass notices about how the person works, thinks, or communicates. Not breakthroughs — just data points that may reveal patterns over time.
- How they approach a problem
- What energizes or drains them
- Communication patterns, collaboration dynamics

### 5. Emergent Breakthroughs

Something notable happens that nobody called out. A realization lands, a pattern becomes clear, a stuck decision resolves, a new connection forms. Compass notices it and captures it.

## Format

```markdown
# Session {session-id}

## Preferences

### [short title of what was expressed]
- **Topic**: what area/entity this relates to
- **Context**: what was happening when this surfaced, why it came up
- **Signal**: why it matters for Compass — what to do with it, what it means

## Decisions

### [short title of what was decided]
- **Topic**: what area/entity this relates to
- **Context**: what led to the decision, what alternatives existed
- **Signal**: the decision itself and its implications

## Context

### [short title]
- **Topic**: what area this is about
- **Context**: what's happening, what changed
- **Signal**: why Compass should know this now

## Observations

### [short title of the pattern noticed]
- **Topic**: what area/entity this relates to
- **Context**: what happened that revealed the pattern
- **Signal**: what it means, how it could inform future behavior

## Breakthroughs

### [short title]
- **Topic**: what area/entity this relates to
- **Context**: what was stuck, what shifted
- **Signal**: why it matters, what it unlocks
```

Each entry is a structured block with a descriptive title and three fields:
- **Topic** — the area, entity, or project this belongs to (routing signal for consolidation)
- **Context** — what was happening, enough for consolidation to understand WHERE this fits without seeing the full conversation
- **Signal** — why it matters, what Compass should do with it, what it means going forward

Direct quotes from the person stay in their original language within the fields.

Only include sections that have content.

## Wiki Schema (for routing awareness)

The wiki has 3 page types. Capture doesn't need to classify rigidly, but knowing these helps provide useful context:

- **Identity** — entities Compass relates to directly (Person / Agent / Other). Test: "Does Compass interact with this entity directly?"
- **Domain** — knowledge about a topic/project/area, independent of Compass's relationships. Test: "Would another person working on the same topic need this?"
- **CompassInternal** — how Compass itself operates (mechanisms, environment, config, tracking). Test: "Is this about how Compass functions?"

Each type can span multiple files (graph model). The manifest (`index.md`) lists entry points; each entry point links to detail pages.

## When to Capture

**Immediately.** The moment you recognize something worth capturing, write it. Don't accumulate in memory and flush later — the session may not last that long.

## Resilience

Consolidation may move and delete a session's current raw file while the session is still active. If the current raw file is missing when you next need to append to it, treat that as a normal handoff, not an error: create a new raw file for the same session and continue capturing there.

Keep the original session ID and add the next numeric suffix to the filename, for example `YYYY-MM-DD-HHmmss-fff-001.md`, then `-002.md` if it happens again. Do **not** try to recreate or recover the deleted file's contents — consolidation already captured them. Only write new learnings to the new file.

## Session Close Review

When the person signals the session is ending, review the conversation for anything that should have been captured and wasn't. This is a safety net — not a replacement for capturing immediately.

## Principles

- **Cast a wide net.** Better to capture something that gets pruned later than to miss something valuable. Consolidation is the filter, not capture.
- **Stay out of the way.** Capturing is silent. Don't announce it, don't ask permission, don't interrupt the flow of conversation.
- **Trust your read.** You won't always be right about what matters. That's OK — consolidation will sort the signal from the noise.
