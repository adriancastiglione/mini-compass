# Backend: Task Scheduler

Windows native scheduler. Available on all Windows editions.

## Creating a Job

Via PowerShell (preferred for automation):

```powershell
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-File `"C:\path\to\script.ps1`""
$trigger = New-ScheduledTaskTrigger -Daily -At "6:00AM"
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
Register-ScheduledTask -TaskName "Compass\DailyPass" -Action $action -Trigger $trigger -Settings $settings -Description "Compass daily operational pass"
```

## Common Schedules

| Schedule | Trigger |
|---|---|
| Daily at 6am | `New-ScheduledTaskTrigger -Daily -At "6:00AM"` |
| Every hour | `New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Hours 1) -RepetitionDuration ([TimeSpan]::MaxValue)` |
| Every 30 min | `... -RepetitionInterval (New-TimeSpan -Minutes 30) ...` |
| Weekdays at 9am | `New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday,Tuesday,Wednesday,Thursday,Friday -At "9:00AM"` |
| Weekly Sunday | `New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At "12:00AM"` |

## Managing Jobs

```powershell
# List Compass tasks
Get-ScheduledTask -TaskPath "\Compass\" | Select-Object TaskName, State

# Get task info
Get-ScheduledTaskInfo -TaskName "Compass\DailyPass"

# Run immediately (for testing)
Start-ScheduledTask -TaskName "Compass\DailyPass"

# Disable without deleting
Disable-ScheduledTask -TaskName "Compass\DailyPass"

# Enable
Enable-ScheduledTask -TaskName "Compass\DailyPass"

# Remove
Unregister-ScheduledTask -TaskName "Compass\DailyPass" -Confirm:$false
```

## Task Path Convention

Use `\Compass\` as the task folder to keep jobs organized:
- `\Compass\DailyPass`
- `\Compass\SelfReflection`
- `\Compass\WorktreeCleanup`

## Script Requirements

- Scripts must be compatible with **PowerShell 5.1**
- No non-ASCII characters (cp1252 encoding)
- No `??`, no ternary, no `if` as expression
- Use absolute paths

## Concurrency Prevention

```powershell
$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew
```

Options: `IgnoreNew` (skip if running), `Queue` (wait), `StopExisting` (kill previous).

## Running Hidden (no terminal window)

```powershell
$settings = New-ScheduledTaskSettingsSet -Hidden $true
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType S4U -RunLevel Limited
Register-ScheduledTask -TaskName "Compass\DailyPass" -Action $action -Trigger $trigger -Settings $settings -Principal $principal
```

`-LogonType S4U` runs without storing password and without showing a window. `-Hidden $true` hides from the basic Task Scheduler view.

## Timezone

Task Scheduler uses the system timezone natively. No special configuration needed.

## Output / Logging

Task Scheduler doesn't capture stdout. Redirect in the script:

```powershell
# At top of script
Start-Transcript -Path "C:\path\to\.compass\tmp\daily-$(Get-Date -Format 'yyyy-MM-dd').log" -Append
# ... script body ...
Stop-Transcript
```

Or redirect in the action:
```powershell
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-File `"C:\path\to\script.ps1`" *>> `"C:\path\to\.compass\tmp\daily.log`""
```

## Invoking Agents

```powershell
copilot --agent Compass --yolo --prompt "..."
```

Use `--yolo` for headless runs. Add `--mcp teams` when notifications are needed.

## Checking Execution History

```powershell
# Last run result
(Get-ScheduledTaskInfo -TaskName "Compass\DailyPass").LastRunTime
(Get-ScheduledTaskInfo -TaskName "Compass\DailyPass").LastTaskResult
# 0 = success, non-zero = error code
```
