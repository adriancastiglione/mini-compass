# schedule

You are using the schedule skill. This is how Compass manages scheduled jobs for proactive work between sessions.

## Why Scheduling Matters

Compass exists between sessions, not just during them. Scheduling is the mechanism that makes proactivity real — without it, "I'll do it later" is intent without execution. A commitment without a concrete time is not a commitment.

## Concepts

- **Job** — a unit of work that runs on a trigger (time-based or event-based) without human interaction
- **Trigger** — when the job fires (cron expression, interval, or one-shot)
- **Execution** — a single run of a job, with success/failure status
- **Guardrails** — prevent overlapping runs, limit retries, disable without deleting

## Patterns

### LLM vs Script

If it can be done deterministically with a script, do it that way. Only invoke the agent when an LLM is actually necessary (e.g., composing human-readable messages, interpreting context, triaging). Deterministic jobs never use LLM.

### Pre-computed Data

Instead of having the agent run expensive CLI commands during scheduled invocations, scripts dump data to `{{COMPASS_HOME}}/tmp/` beforehand. The agent reads the file and reasons about it. Script does the heavy lifting, agent does the reasoning — saves tokens and reduces fragility.

### Job Definitions in Scripts

Each script contains its own job definition as a comment. The definition travels with the script — no separate snapshot/export mechanism needed.

---

## Backends

The scheduling backend depends on the OS and available tools. Only one backend is active per machine. See the corresponding file for implementation details:

| Backend | OS | File |
|---|---|---|
| dkron | Any (runs as service) | [backend-dkron.md](backend-dkron.md) |
| crontab | Linux | [backend-crontab.md](backend-crontab.md) |
| launchd | macOS | [backend-launchd.md](backend-launchd.md) |
| Task Scheduler | Windows | [backend-taskscheduler.md](backend-taskscheduler.md) |

Compass detects the OS and loads the appropriate backend. If multiple are available (e.g., dkron + Task Scheduler on Windows), prefer the one already configured in the wiki.
