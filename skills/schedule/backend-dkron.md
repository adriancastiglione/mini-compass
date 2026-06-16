# Backend: dkron

dkron is a distributed job scheduler that runs locally and exposes a REST API. Cross-platform.

## Discovery

Compass does not assume where dkron is running. On first use:

1. Ask the user for the dkron base URL (e.g., `http://localhost:8080`)
2. Save it to the wiki so future sessions don't need to ask again

dkron may not be running on every machine or at all times. If dkron is unreachable, say so and move on — it's not an error, it's expected.

## API Reference

Base: `{dkron_url}/v1`

### Jobs

| Operation | Method | Endpoint |
|-----------|--------|----------|
| List all jobs | GET | `/jobs` |
| Create or update job | POST | `/jobs` |
| Show job by name | GET | `/jobs/{name}` |
| Run job immediately | POST | `/jobs/{name}` |
| Delete job | DELETE | `/jobs/{name}` |
| Toggle job (enable/disable) | POST | `/jobs/{name}/toggle` |

### Job Structure

```json
{
  "name": "job-name",
  "displayname": "Human-readable name",
  "schedule": "@daily",
  "timezone": "America/Los_Angeles",
  "executor": "shell",
  "executor_config": {
    "command": "cmd /C powershell -File \"C:\\path\\to\\script.ps1\""
  },
  "disabled": false,
  "retries": 0,
  "metadata": {},
  "concurrency": "forbid"
}
```

### Path Escaping (Windows)

**Critical:** When creating jobs via PowerShell's `ConvertTo-Json`, backslashes in paths must be double-escaped. PowerShell strings use `\` literally, but JSON serialization requires `\\` to represent a single `\`.

**Rule:** Always write paths in the hashtable with `\\`:

```powershell
# Correct — double backslashes survive JSON serialization
$job = @{
    executor_config = @{
        command = "cmd /C powershell -File ""C:\\MyFolder\\scripts\\my-job.ps1"""
    }
}
$job | ConvertTo-Json -Depth 5

# Wrong — single backslashes get swallowed
$job = @{
    executor_config = @{
        command = 'cmd /C powershell -File "C:\MyFolder\scripts\my-job.ps1"'
    }
}
# dkron receives: cmd /C powershell -File "C:MyFolderscriptsmy-job.ps1"
```

### Script Compatibility (Windows)

Scripts must be compatible with **PowerShell 5.1**:

- No non-ASCII characters (PS 5.1 reads as cp1252)
- No `??`, no ternary `?:`, no `if` as expression
- Use `-join`, `-split`, `if/else` blocks instead of PS 7+ syntax

### Cron Syntax

- `@daily` — once a day at midnight
- `@every 1h` — every hour
- `0 30 17 * * *` — daily at 5:30 PM
- `@weekly` — once a week

### Timezone on Windows

On Windows, IANA timezone names don't work (Go tzdata not bundled). Use `"Local"` as timezone.

### Executions

| Operation | Method | Endpoint |
|-----------|--------|----------|
| List executions for job | GET | `/jobs/{name}/executions` |
| Show execution by ID | GET | `/jobs/{name}/executions/{id}` |
| Delete all executions | DELETE | `/jobs/{name}/executions` |

### System

| Operation | Method | Endpoint |
|-----------|--------|----------|
| Status | GET | `/` |
| List members | GET | `/members` |
| Running executions | GET | `/busy` |

## Guidelines

- Use `concurrency: "forbid"` to prevent overlapping runs of the same job
- Check if a job already exists before creating (GET first)
- Always verify job creation by reading it back
- When scheduling consolidation, coordinate with the consolidate skill

## Invoking Copilot CLI Agents

dkron can trigger any Copilot CLI agent via shell executor:

```powershell
copilot --agent {agent-name} --yolo --prompt "..."
```

The prompt should leverage the context the agent already has — not too terse, not self-contained. Use `--yolo` for headless runs. Add `--mcp teams` when the agent needs to send notifications.
