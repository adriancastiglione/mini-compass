# Backend: launchd

macOS native scheduler. Replaces cron (which exists but is deprecated on macOS).

## Creating a Job

Jobs are defined as plist XML files in `~/Library/LaunchAgents/` (user-level).

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.compass.daily</string>
    <key>ProgramArguments</key>
    <array>
        <string>/path/to/script.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>6</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/path/to/.compass/tmp/daily.log</string>
    <key>StandardErrorPath</key>
    <string>/path/to/.compass/tmp/daily.err</string>
</dict>
</plist>
```

## Common Schedules

| Schedule | StartCalendarInterval |
|---|---|
| Daily at 6am | `<key>Hour</key><integer>6</integer><key>Minute</key><integer>0</integer>` |
| Every hour | `<key>Minute</key><integer>0</integer>` |
| Weekdays at 9am | Add `<key>Weekday</key><integer>1-5</integer>` (1=Mon) |

For intervals (e.g., every 30 min), use `StartInterval` instead:
```xml
<key>StartInterval</key>
<integer>1800</integer>
```

## Managing Jobs

```bash
# Load (register) a job
launchctl load ~/Library/LaunchAgents/com.compass.daily.plist

# Unload (deregister)
launchctl unload ~/Library/LaunchAgents/com.compass.daily.plist

# List loaded jobs
launchctl list | grep compass

# Start immediately (for testing)
launchctl start com.compass.daily

# Check status
launchctl list com.compass.daily
```

## Script Requirements

- Scripts must be executable (`chmod +x`)
- Use absolute paths — launchd runs with minimal environment
- Set environment via `EnvironmentVariables` key in the plist if needed

## Concurrency Prevention

Add to the plist:
```xml
<key>AbandonProcessGroup</key>
<false/>
```

launchd won't start a new instance if the previous one is still running (default behavior for `StartCalendarInterval`).

## Timezone

launchd uses the system timezone. To verify: `systemsetup -gettimezone` or check System Settings.

## Invoking Agents

```bash
#!/bin/bash
copilot --agent Compass --yolo --prompt "..."
```

## Limitations

- XML plist format is verbose
- No built-in REST API
- Logs via `StandardOutPath`/`StandardErrorPath` or Console.app
- Changes require unload + load cycle
