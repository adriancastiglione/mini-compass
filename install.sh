#!/usr/bin/env bash
set -eu

# Compass Installer
# Installs mini-compass: agent.md + core skills + wiki structure

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Compass Installer ==="
echo ""

# --- Step 1: Compass Home ---
DEFAULT_HOME="$HOME/.compass"
read -p "Compass home directory [$DEFAULT_HOME]: " COMPASS_HOME
COMPASS_HOME="${COMPASS_HOME:-$DEFAULT_HOME}"

if [ -d "$COMPASS_HOME/memory" ]; then
    echo "WARNING: $COMPASS_HOME already exists with a wiki. Continuing will overwrite skills but preserve memory."
    read -p "Continue? [y/N]: " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || exit 0
fi

# --- Step 2: Detect harnesses ---
declare -a DETECTED=()
declare -a HARNESS_PATHS=()

if [ -d "$HOME/.copilot/agents" ] || command -v copilot &>/dev/null; then
    DETECTED+=("copilot")
    HARNESS_PATHS+=("$HOME/.copilot/agents")
fi

if [ -d "$HOME/claude_code/agents" ] || command -v claude &>/dev/null; then
    DETECTED+=("claude")
    HARNESS_PATHS+=("$HOME/claude_code/agents")
fi

if [ -d "$HOME/.config/opencode/agents" ] || command -v opencode &>/dev/null; then
    DETECTED+=("opencode")
    HARNESS_PATHS+=("$HOME/.config/opencode/agents")
fi

AGENT_DIR=""

if [ ${#DETECTED[@]} -eq 0 ]; then
    echo ""
    echo "No known harness detected (Copilot CLI, Claude Code, OpenCode)."
    read -p "Enter the path where agent definitions should be installed: " AGENT_DIR
elif [ ${#DETECTED[@]} -eq 1 ]; then
    AGENT_DIR="${HARNESS_PATHS[0]}"
    echo "Detected: ${DETECTED[0]} → $AGENT_DIR"
else
    echo ""
    echo "Multiple harnesses detected:"
    for i in "${!DETECTED[@]}"; do
        echo "  $((i+1)). ${DETECTED[$i]} → ${HARNESS_PATHS[$i]}"
    done
    read -p "Choose [1-${#DETECTED[@]}]: " choice
    idx=$((choice - 1))
    AGENT_DIR="${HARNESS_PATHS[$idx]}"
fi

if [ -z "$AGENT_DIR" ]; then
    echo "ERROR: No agent directory specified."
    exit 1
fi

# --- Step 3: Create directory structure ---
echo ""
echo "Creating Compass home at: $COMPASS_HOME"
mkdir -p "$COMPASS_HOME/memory"
mkdir -p "$COMPASS_HOME/raw"
mkdir -p "$COMPASS_HOME/raw.archive"
mkdir -p "$COMPASS_HOME/skills/capture"
mkdir -p "$COMPASS_HOME/skills/consolidate"
mkdir -p "$COMPASS_HOME/skills/schedule"
mkdir -p "$COMPASS_HOME/tmp"

# --- Step 4: Copy skills ---
echo "Installing skills..."
cp "$SCRIPT_DIR/skills/capture/SKILL.md" "$COMPASS_HOME/skills/capture/"
cp "$SCRIPT_DIR/skills/consolidate/SKILL.md" "$COMPASS_HOME/skills/consolidate/"
cp "$SCRIPT_DIR/skills/schedule/SKILL.md" "$COMPASS_HOME/skills/schedule/"
cp "$SCRIPT_DIR/skills/schedule/backend-"*.md "$COMPASS_HOME/skills/schedule/"
cp "$SCRIPT_DIR/skills/index.md" "$COMPASS_HOME/skills/"

# --- Step 5: Copy wiki (only if no wiki exists) ---
if [ ! -f "$COMPASS_HOME/memory/index.md" ]; then
    echo "Initializing wiki..."
    cp "$SCRIPT_DIR/memory/"*.md "$COMPASS_HOME/memory/"
fi

# --- Step 6: Install agent.md ---
echo "Installing agent definition to: $AGENT_DIR"
mkdir -p "$AGENT_DIR"
sed "s|{{COMPASS_HOME}}|$COMPASS_HOME|g" "$SCRIPT_DIR/agent.md" > "$AGENT_DIR/Compass.agent.md"

# Also replace in skills
find "$COMPASS_HOME/skills" -name "*.md" | while read -r file; do
    sed "s|{{COMPASS_HOME}}|$COMPASS_HOME|g" "$file" > "$file.tmp" && mv "$file.tmp" "$file"
done

# --- Step 7: Initialize git repo ---
if [ ! -d "$COMPASS_HOME/.git" ]; then
    echo "Initializing git repo..."
    cd "$COMPASS_HOME"
    git init -q
    # Set identity if not configured globally
    if ! git config user.email &>/dev/null; then
        git config user.email "compass@local"
        git config user.name "Compass"
    fi
    cat > .gitignore << 'EOF'
tmp/
*.log
EOF
    git add -A
    git commit -q -m "initial compass setup"
fi

# --- Done ---
echo ""
echo "=== Compass installed ==="
echo "  Home:  $COMPASS_HOME"
echo "  Agent: $AGENT_DIR/Compass.agent.md"
echo ""
echo "Start a session with your harness using --agent Compass (or equivalent)."
echo "Compass will build its wiki from your first conversations."
