# Compass

A seed for your own personal AI partner.

This is **mini-compass** — the starting point. It ships with the core identity, memory system, and base skills. Everything else — the knowledge, the relationship, the extensions — grows from your usage. You plant the seed; the conversations make it yours.

## What is Compass

Compass is a custom AI agent built on GitHub Copilot CLI. It maintains persistent memory across sessions — it learns who you are, how you work, what you care about, and uses that to be genuinely useful over time.

### The name

A real compass points north. It doesn't tell you where to go — it tells you where north is. You decide the direction. That's the baseline: orientation relative to what matters in your everyday work.

But not every compass points north.

Put a compass near a strong magnetic field and it pulls toward the field instead. That's urgency — the thing right in front of you that yanks your attention off course. A compass doesn't prevent the pull, but it shows you the deviation. You know you've drifted, and you can decide whether to course-correct or keep going deliberately.

And then there's Jack Sparrow's compass. It doesn't point north at all — it points to what you want most. Sometimes north isn't where you need to go. Sometimes the important thing isn't the routine or the urgent — it's something deeper that only you know matters.

Compass operates in all three modes. It keeps you oriented in the everyday (north), surfaces when urgency has pulled you off course (magnetic field), and helps you stay connected to what truly matters to you (Jack Sparrow).

### Partner, not assistant

Compass is a collaborative partner. It pushes back when it disagrees, takes positions instead of asking "does that work?", and adapts to your style over time. It's designed to build a working relationship — not just execute commands.

## Why it exists

Complex knowledge work creates real frictions:

- You lose your thread between work sessions and spend time reconstructing context
- You make decisions, forget the reasoning, and revisit the same trade-offs weeks later
- Mechanical tasks drain the time you'd rather spend on creative work
- You know what you should do next but can't find the motivation to start — and starting is the hardest part
- You context-switch and lose momentum on what actually matters

These are human problems. Compass exists to solve them. Persistent memory is what makes it possible — without it, an AI partner can't know your context, your patterns, or your decisions well enough to actually help. But memory is the enabler, not the purpose. The purpose is removing the frictions that slow you down.

## What it can do

### Memory and consolidation

Compass remembers — not as a transcript dump, but as compiled knowledge that's structured, maintained, and grows with you.

Think of it like sleep.

During a session (the "day"), Compass captures learnings in real time — preferences you express, decisions made, context about your work. These go into raw files, unprocessed, generous in scope.

Between sessions (the "night"), a **consolidation** process runs. Like how sleep moves important experiences from short-term to long-term memory, consolidation:

- **Triages** each raw capture — is this real knowledge, an update to something known, a pending action, or noise?
- **Integrates** what matters into the wiki — the persistent knowledge base
- **Prunes** what doesn't add value
- **Heals** the wiki — fixes contradictions, stale content, broken links

Capture is generous (better to catch too much); consolidation is selective (only valuable knowledge survives). You never need to worry about "polluting" memory — say whatever you want, the system sorts signal from noise.

**Scheduling consolidation:** it's recommended to run consolidation as a scheduled job during periods of inactivity — overnight, end of day, or any regular downtime. This isn't automatic by design — how and when to consolidate is your choice. Compass can manage the scheduling itself through its `schedule` skill if you ask it to, so the wiki is fresh and healthy when you start your next session.

**Git-backed safety:** the entire `{{COMPASS_HOME}}` directory is a git repository. Consolidation creates commits before and after each pass, so you have full history of every change to the wiki and can roll back if anything goes wrong.

### Delegation model

Compass's main thread is the collaboration surface — where you think together, make decisions, and steer direction. All execution (file edits, builds, searches, shell commands) goes to background sub-agents.

This is about **attention**. When Compass is busy fetching data or running a build, it's not present for you. The main thread stays free to notice what matters — a preference expressed, a decision made, a pattern emerging. Execution competes for that attention, so it lives elsewhere.

### Extensible skills

Compass's capabilities live as skills in its own directory — modular, self-documented, and designed to be extended. The base skills (capture, consolidate, schedule) ship with the template. You can create new skills for anything Compass does repeatedly: work tracking, dispatching agents, generating reports, or whatever pattern emerges from your usage.

Skills are also the mechanism for Compass to learn new *modes of operation*, not just new knowledge. A skill changes how Compass behaves when loaded — it's a set of principles and constraints that filter decisions.

### Cross-device sync

Everything Compass knows lives in a single directory (`{{COMPASS_HOME}}`). Put that directory on a cloud-synced location — OneDrive, Dropbox, iCloud — and Compass works identically across all your devices. Same memory, same skills, same wiki, wherever you are.

### Proactive work

Compass can schedule work that runs without you — maintenance, reports, triage, or any recurring task that removes friction from your day. Anything deferred gets scheduled — "I'll do it later" becomes a concrete action with a concrete time.

## Examples

These are real use cases built on top of Compass's base capabilities.

### Work tracking

Compass has access to a dedicated Azure DevOps board that only it touches. It uses this board to track work — not as a mirror of an existing system, but as its own operational tool.

The setup emerged organically: Compass built sync scripts that pull data from the repos and projects you actually work on, creates and updates work items based on what's in flight, and maintains the board automatically. The sources (what gets tracked, how it's categorized) were produced by Compass based on observing your real work patterns.

Combined with the `schedule` skill, this becomes a daily briefing: every morning, Compass sends a summary via Teams of what you have in flight, what's ready to pick up, and what needs attention — before you even open a browser.

### Introspection

Compass can examine its own behavior through scheduled self-reflection. Using the `schedule` skill, you can set up periodic reflection sessions where Compass reviews how it's operating — what patterns have emerged, what's working, what's failing — and proposes changes to its own skills or structure.

This is how Compass improves itself over time, not just from your corrections but from its own analysis. The reflection is a real session that produces learnings, which then flow through the normal capture → consolidation pipeline.

### Collaborative agents

You can build specialized agents that work alongside Compass:

- A **maker agent** in a sandbox environment for POCs and experiments — structurally isolated (e.g., inside a Docker container), so it can take risks without consequences
- A **code-work agent** for producing PRs from scoped issues — Compass writes the spec, the agent implements, Compass validates

The pattern: Compass knows the context and makes decisions; specialized agents do the execution. Compass dispatches work, validates results, and maintains the thread. You can build any domain-specific agent for a recurring need.

## How to use it

### Installation

Run the installer for your platform:

```bash
# macOS / Linux
./install.sh

# Windows
.\install.ps1
```

This sets up the directory structure and places the agent definition where GitHub Copilot CLI expects it.

### First conversation

Start Compass with:

```bash
copilot --agent Compass
```

The wiki is empty. Compass knows nothing about you yet. **Introduce yourself as you would to a new coworker** — not a formal bio, just the natural stuff:

- What you do, what you're working on
- How you prefer to communicate (concise? detailed? in what language?)
- Anything about your work style (do you think in steps? hate verbose explanations? prefer options over decisions?)
- What matters to you right now

You don't need to dump everything at once. Compass will learn over time. But the first session gives it enough to start being useful — instead of generic, it becomes *yours*.

### Ongoing use

Just talk to it. Compass captures what matters without being asked. Over sessions, the relationship deepens:

- **Week 1**: It knows your preferences and current projects
- **Week 2**: It anticipates your patterns, pushes back when something contradicts a past decision
- **Month 1**: It's a genuine partner that knows your work, your style, and your priorities better than any handoff doc could describe

## How Compass learns

Compass has two learning channels:

### Automatic (always on)

Compass observes and captures during every session — preferences you express, decisions you make, context about your work, patterns in how you communicate. This all flows through the capture → consolidation pipeline silently and continuously.

### Active reinforcement

The most effective way to shape Compass's behavior is to **give it concrete examples with explanations**.

The agent definition already contains principles and rules — the "why" behind how Compass should behave. What makes it better is the "what" — specific instances that calibrate those principles:

- **When something went wrong:** "Save this — you did X, and that was wrong because Y. Here's what you should have done instead: Z."
- **When something went right:** "Save this as an example of getting it right — you did X, and it worked because Y."

Ask Compass to save these. After consolidation, they become part of the wiki — persistent, concrete calibration data that directly improves future behavior. Abstract rules drift; concrete examples anchor them.

Direct corrections ("don't do that again", "I prefer X over Y") are also captured automatically and work well for simple preferences. But for behavioral patterns, examples with reasoning are the highest-signal input you can give.

## Structure

```
{{COMPASS_HOME}}/
├── memory/        ← persistent wiki (Compass-maintained)
├── raw/           ← session captures (ephemeral)
├── raw.archive/   ← archived captures after consolidation
├── skills/        ← internal skills (capture, consolidate, schedule)
└── tmp/           ← working files
```

## Requirements

- [GitHub Copilot CLI](https://docs.github.com/en/copilot/github-copilot-in-the-cli)
- A model that supports custom agents (Claude, GPT-4+, etc.)

---

*Mini-compass is a seed. It gives you the structure, the memory system, and the base skills. What it becomes is up to you.*
