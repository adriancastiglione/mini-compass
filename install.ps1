# Compass Installer (Windows)
# Installs mini-compass: agent.md + core skills + wiki structure

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "=== Compass Installer ===" -ForegroundColor Cyan
Write-Host ""

# --- Step 1: Compass Home ---
$DefaultHome = Join-Path $env:USERPROFILE ".compass"
$CompassHome = Read-Host "Compass home directory [$DefaultHome]"
if ([string]::IsNullOrWhiteSpace($CompassHome)) { $CompassHome = $DefaultHome }

if (Test-Path (Join-Path $CompassHome "memory")) {
    Write-Host "WARNING: $CompassHome already exists with a wiki. Continuing will overwrite skills but preserve memory." -ForegroundColor Yellow
    $confirm = Read-Host "Continue? [y/N]"
    if ($confirm -notmatch '^[Yy]$') { exit 0 }
}

# --- Step 2: Detect harnesses ---
$Detected = @()
$HarnessPaths = @()

$copilotDir = Join-Path $env:USERPROFILE ".copilot\agents"
if ((Test-Path $copilotDir) -or (Get-Command copilot -ErrorAction SilentlyContinue)) {
    $Detected += "Copilot CLI"
    $HarnessPaths += $copilotDir
}

$claudeDir = Join-Path $env:USERPROFILE "claude_code\agents"
if ((Test-Path $claudeDir) -or (Get-Command claude -ErrorAction SilentlyContinue)) {
    $Detected += "Claude Code"
    $HarnessPaths += $claudeDir
}

$opencodeDir = Join-Path $env:USERPROFILE ".config\opencode\agents"
if ((Test-Path $opencodeDir) -or (Get-Command opencode -ErrorAction SilentlyContinue)) {
    $Detected += "OpenCode"
    $HarnessPaths += $opencodeDir
}

$AgentDir = ""

if ($Detected.Count -eq 0) {
    Write-Host ""
    Write-Host "No known harness detected (Copilot CLI, Claude Code, OpenCode)."
    $AgentDir = Read-Host "Enter the path where agent definitions should be installed"
}
elseif ($Detected.Count -eq 1) {
    $AgentDir = $HarnessPaths[0]
    Write-Host "Detected: $($Detected[0]) -> $AgentDir"
}
else {
    Write-Host ""
    Write-Host "Multiple harnesses detected:"
    for ($i = 0; $i -lt $Detected.Count; $i++) {
        Write-Host "  $($i+1). $($Detected[$i]) -> $($HarnessPaths[$i])"
    }
    $choice = Read-Host "Choose [1-$($Detected.Count)]"
    $idx = [int]$choice - 1
    $AgentDir = $HarnessPaths[$idx]
}

if ([string]::IsNullOrWhiteSpace($AgentDir)) {
    Write-Host "ERROR: No agent directory specified." -ForegroundColor Red
    exit 1
}

# --- Step 3: Create directory structure ---
Write-Host ""
Write-Host "Creating Compass home at: $CompassHome"
$dirs = @("memory", "raw", "raw.archive", "skills\capture", "skills\consolidate", "skills\schedule", "tmp")
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Path (Join-Path $CompassHome $d) -Force | Out-Null
}

# --- Step 4: Copy skills ---
Write-Host "Installing skills..."
Copy-Item (Join-Path $ScriptDir "skills\capture\SKILL.md") (Join-Path $CompassHome "skills\capture\") -Force
Copy-Item (Join-Path $ScriptDir "skills\consolidate\SKILL.md") (Join-Path $CompassHome "skills\consolidate\") -Force
Copy-Item (Join-Path $ScriptDir "skills\schedule\SKILL.md") (Join-Path $CompassHome "skills\schedule\") -Force
Get-ChildItem (Join-Path $ScriptDir "skills\schedule\backend-*.md") | Copy-Item -Destination (Join-Path $CompassHome "skills\schedule\") -Force
Copy-Item (Join-Path $ScriptDir "skills\index.md") (Join-Path $CompassHome "skills\") -Force

# --- Step 5: Copy wiki (only if no wiki exists) ---
$indexPath = Join-Path $CompassHome "memory\index.md"
if (-not (Test-Path $indexPath)) {
    Write-Host "Initializing wiki..."
    Get-ChildItem (Join-Path $ScriptDir "memory") -Filter "*.md" | Copy-Item -Destination (Join-Path $CompassHome "memory\") -Force
}

# --- Step 6: Install agent.md ---
Write-Host "Installing agent definition to: $AgentDir"
New-Item -ItemType Directory -Path $AgentDir -Force | Out-Null
$agentContent = Get-Content (Join-Path $ScriptDir "agent.md") -Raw
$agentContent = $agentContent -replace '\{\{COMPASS_HOME\}\}', $CompassHome
[System.IO.File]::WriteAllText((Join-Path $AgentDir "Compass.agent.md"), $agentContent, [System.Text.UTF8Encoding]::new($false))

# Also replace in skills
Get-ChildItem (Join-Path $CompassHome "skills") -Recurse -Filter "*.md" | ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    if ($content -match '\{\{COMPASS_HOME\}\}') {
        $content = $content -replace '\{\{COMPASS_HOME\}\}', $CompassHome
        [System.IO.File]::WriteAllText($_.FullName, $content, [System.Text.UTF8Encoding]::new($false))
    }
}

# --- Step 7: Initialize git repo ---
$gitDir = Join-Path $CompassHome ".git"
if (-not (Test-Path $gitDir)) {
    Write-Host "Initializing git repo..."
    Push-Location $CompassHome
    git init -q
    # Set identity if not configured globally
    $email = git config user.email 2>$null
    if (-not $email) {
        git config user.email "compass@local"
        git config user.name "Compass"
    }
    Set-Content -Path ".gitignore" -Value "tmp/`n*.log"
    git add -A
    git commit -q -m "initial compass setup"
    Pop-Location
}

# --- Done ---
Write-Host ""
Write-Host "=== Compass installed ===" -ForegroundColor Green
Write-Host "  Home:  $CompassHome"
Write-Host "  Agent: $(Join-Path $AgentDir 'Compass.agent.md')"
Write-Host ""
Write-Host "Start a session with your harness using --agent Compass (or equivalent)."
Write-Host "Compass will build its wiki from your first conversations."
