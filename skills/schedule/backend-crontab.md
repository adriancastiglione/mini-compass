# Backend: crontab

Linux native scheduler. Available on all Linux distributions.

## Creating a Job

```bash
# Edit crontab for current user
crontab -e

# Format: minute hour day month weekday command
# Example: daily at 6am
0 6 * * * /path/to/script.sh
```

## Common Schedules

| Schedule | Cron expression |
|---|---|
| Every hour | `0 * * * *` |
| Daily at 6am | `0 6 * * *` |
| Daily at 8pm | `0 20 * * *` |
| Every 30 minutes | `*/30 * * * *` |
| Weekdays at 9am | `0 9 * * 1-5` |
| Weekly (Sunday midnight) | `0 0 * * 0` |

## Managing Jobs

```bash
# List current user's jobs
crontab -l

# Remove all jobs (careful!)
crontab -r

# Edit
crontab -e
```

## Script Requirements

- Scripts must be executable (`chmod +x`)
- Use absolute paths — cron runs with minimal PATH
- Set environment at top of script if needed:
  ```bash
  #!/bin/bash
  export PATH="/usr/local/bin:/usr/bin:/bin"
  ```
- Redirect output to a log file for debugging:
  ```bash
  0 6 * * * /path/to/script.sh >> /path/to/.compass/tmp/job.log 2>&1
  ```

## Concurrency Prevention

crontab has no built-in concurrency control. Use `flock`:

```bash
0 6 * * * flock -n /tmp/compass-daily.lock /path/to/script.sh
```

`-n` = non-blocking (skip if already running).

## Timezone

cron uses the system timezone. To verify: `timedatectl` or `cat /etc/timezone`.

## Invoking Agents

```bash
#!/bin/bash
copilot --agent Compass --yolo --prompt "..."
```

Use `--yolo` for headless runs. Add `--mcp teams` when notifications are needed.

## Limitations

- No built-in execution history (use log files)
- No REST API (management via `crontab` command only)
- No job status/monitoring without custom tooling
- Consider systemd timers as alternative if monitoring is needed

## Alternative: systemd Timers

For more control (logging, dependencies, status), use systemd timers:

```ini
# ~/.config/systemd/user/compass-daily.timer
[Unit]
Description=Compass daily pass

[Timer]
OnCalendar=*-*-* 06:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

```ini
# ~/.config/systemd/user/compass-daily.service
[Unit]
Description=Compass daily pass

[Service]
ExecStart=/path/to/script.sh
```

```bash
systemctl --user enable compass-daily.timer
systemctl --user start compass-daily.timer
systemctl --user list-timers  # verify
journalctl --user -u compass-daily.service  # logs
```
