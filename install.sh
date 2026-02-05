#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────
# LazyFlow Installer
# One-command setup for the Three-Tool Workflow system
# ─────────────────────────────────────────────────────

REPO_URL="https://github.com/kn8xnv6f9b-cmd/LazyFlow.git"
CLAUDE_DIR="$HOME/.claude"
BOLD="\033[1m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
CYAN="\033[36m"
RESET="\033[0m"

info()  { echo -e "${CYAN}ℹ${RESET}  $1"; }
ok()    { echo -e "${GREEN}✅${RESET} $1"; }
warn()  { echo -e "${YELLOW}⚠️${RESET}  $1"; }
fail()  { echo -e "${RED}❌${RESET} $1"; }

header() {
  echo ""
  echo -e "${BOLD}┌──────────────────────────────────────────────┐${RESET}"
  echo -e "${BOLD}│          LazyFlow Installer                  │${RESET}"
  echo -e "${BOLD}│  Three-Tool Workflow for Claude Code         │${RESET}"
  echo -e "${BOLD}└──────────────────────────────────────────────┘${RESET}"
  echo ""
}

# ── Step 1: Check prerequisites ──────────────────────

check_prerequisites() {
  local missing=0

  info "Checking prerequisites..."
  echo ""

  # Claude Code CLI
  if command -v claude &>/dev/null; then
    ok "Claude Code CLI      installed ($(claude --version 2>/dev/null || echo 'unknown version'))"
  else
    fail "Claude Code CLI      NOT FOUND"
    echo "   Install: https://docs.anthropic.com/en/docs/claude-code/overview"
    missing=1
  fi

  # Git
  if command -v git &>/dev/null; then
    ok "git                  installed ($(git --version | cut -d' ' -f3))"
  else
    fail "git                  NOT FOUND"
    echo "   Install: https://git-scm.com/downloads"
    missing=1
  fi

  # Node.js
  if command -v node &>/dev/null; then
    local node_version
    node_version=$(node --version)
    local major
    major=$(echo "$node_version" | sed 's/v//' | cut -d. -f1)
    if [ "$major" -ge 20 ]; then
      ok "Node.js              installed ($node_version)"
    else
      warn "Node.js              installed ($node_version) — v20+ recommended"
    fi
  else
    warn "Node.js              NOT FOUND (needed for some MCP servers)"
    echo "   Install: https://nodejs.org/"
  fi

  # gh CLI (optional but recommended)
  if command -v gh &>/dev/null; then
    ok "GitHub CLI (gh)      installed ($(gh --version | head -1 | cut -d' ' -f3))"
  else
    warn "GitHub CLI (gh)      NOT FOUND (recommended for PR workflows)"
    echo "   Install: https://cli.github.com/"
  fi

  if [ "$missing" -eq 1 ]; then
    echo ""
    fail "Required prerequisites missing. Please install them and re-run."
    exit 1
  fi

  echo ""
}

# ── Step 2: Determine source directory ───────────────

setup_source() {
  # If we're already inside the cloned repo, use current directory
  if [ -f "./templates/workflow-claude.md" ] && [ -f "./commands/new-project.md" ]; then
    SOURCE_DIR="$(pwd)"
    CLEANUP_TEMP=false
    info "Using local repository: $SOURCE_DIR"
  else
    # Download via git clone to temp directory
    TEMP_DIR=$(mktemp -d)
    SOURCE_DIR="$TEMP_DIR/LazyFlow"
    CLEANUP_TEMP=true
    info "Downloading LazyFlow..."
    git clone --depth 1 "$REPO_URL" "$SOURCE_DIR" 2>/dev/null
    ok "Downloaded successfully"
  fi
  echo ""
}

# ── Step 3: Backup existing files ────────────────────

backup_existing() {
  local needs_backup=false
  local files_to_check=(
    "templates/workflow-claude.md"
    "WORKFLOW-ARCHITECTURE.md"
    "WORKFLOW-REFERENCE.md"
    "CHANGELOG.md"
  )

  for f in "${files_to_check[@]}"; do
    if [ -f "$CLAUDE_DIR/$f" ]; then
      needs_backup=true
      break
    fi
  done

  # Check commands directory
  if [ -d "$CLAUDE_DIR/commands" ] && ls "$CLAUDE_DIR/commands/"*.md &>/dev/null 2>&1; then
    needs_backup=true
  fi

  if [ "$needs_backup" = true ]; then
    local backup_dir="$CLAUDE_DIR/backup-$(date +%Y%m%d-%H%M%S)"
    info "Backing up existing workflow files to $backup_dir/"

    mkdir -p "$backup_dir"

    for f in "${files_to_check[@]}"; do
      if [ -f "$CLAUDE_DIR/$f" ]; then
        local dir
        dir=$(dirname "$backup_dir/$f")
        mkdir -p "$dir"
        cp "$CLAUDE_DIR/$f" "$backup_dir/$f"
      fi
    done

    # Backup commands
    if [ -d "$CLAUDE_DIR/commands" ]; then
      mkdir -p "$backup_dir/commands"
      cp "$CLAUDE_DIR/commands/"*.md "$backup_dir/commands/" 2>/dev/null || true
    fi

    # Backup workflows
    if [ -d "$CLAUDE_DIR/workflows" ]; then
      mkdir -p "$backup_dir/workflows"
      cp "$CLAUDE_DIR/workflows/"*.md "$backup_dir/workflows/" 2>/dev/null || true
    fi

    # Backup scripts
    if [ -d "$CLAUDE_DIR/scripts" ]; then
      mkdir -p "$backup_dir/scripts"
      cp "$CLAUDE_DIR/scripts/"* "$backup_dir/scripts/" 2>/dev/null || true
    fi

    ok "Backup created at: $backup_dir/"
    echo ""
  fi
}

# ── Step 4: Copy workflow files ──────────────────────

install_files() {
  info "Installing LazyFlow workflow files..."
  echo ""

  # Create directories
  mkdir -p "$CLAUDE_DIR/templates"
  mkdir -p "$CLAUDE_DIR/commands"
  mkdir -p "$CLAUDE_DIR/workflows"
  mkdir -p "$CLAUDE_DIR/scripts"

  # Templates
  cp "$SOURCE_DIR/templates/workflow-claude.md" "$CLAUDE_DIR/templates/"
  ok "templates/workflow-claude.md"

  # Commands
  local cmd_count=0
  for f in "$SOURCE_DIR/commands/"*.md; do
    cp "$f" "$CLAUDE_DIR/commands/"
    cmd_count=$((cmd_count + 1))
  done
  ok "commands/ ($cmd_count files)"

  # Workflows
  local wf_count=0
  for f in "$SOURCE_DIR/workflows/"*.md; do
    cp "$f" "$CLAUDE_DIR/workflows/"
    wf_count=$((wf_count + 1))
  done
  ok "workflows/ ($wf_count files)"

  # Scripts
  cp "$SOURCE_DIR/scripts/statusline.sh" "$CLAUDE_DIR/scripts/"
  chmod +x "$CLAUDE_DIR/scripts/statusline.sh"
  if [ -f "$SOURCE_DIR/scripts/doctor.sh" ]; then
    cp "$SOURCE_DIR/scripts/doctor.sh" "$CLAUDE_DIR/scripts/"
    chmod +x "$CLAUDE_DIR/scripts/doctor.sh"
  fi
  ok "scripts/"

  # Reference documents
  cp "$SOURCE_DIR/WORKFLOW-ARCHITECTURE.md" "$CLAUDE_DIR/"
  ok "WORKFLOW-ARCHITECTURE.md"
  cp "$SOURCE_DIR/WORKFLOW-REFERENCE.md" "$CLAUDE_DIR/"
  ok "WORKFLOW-REFERENCE.md"
  cp "$SOURCE_DIR/CHANGELOG.md" "$CLAUDE_DIR/"
  ok "CHANGELOG.md"

  echo ""
}

# ── Step 5: Cleanup ──────────────────────────────────

cleanup() {
  if [ "${CLEANUP_TEMP:-false}" = true ] && [ -n "${TEMP_DIR:-}" ]; then
    rm -rf "$TEMP_DIR"
  fi
}

# ── Step 6: Check current plugin status ──────────────

check_plugins() {
  local settings_file="$CLAUDE_DIR/settings.json"

  echo -e "${BOLD}Plugin Status:${RESET}"
  echo ""

  local required_plugins=(
    "superpowers@claude-plugins-official"
    "everything-claude-code@everything-claude-code"
    "commit-commands@claude-plugins-official"
    "pr-review-toolkit@claude-plugins-official"
    "github@claude-plugins-official"
    "context7@claude-plugins-official"
    "hookify@claude-plugins-official"
    "ralph-loop@claude-plugins-official"
    "design-engineer@design-engineer"
    "document-skills@anthropic-agent-skills"
    "code-review@claude-plugins-official"
    "feature-dev@claude-plugins-official"
    "claude-md-management@claude-plugins-official"
    "claude-code-setup@claude-plugins-official"
    "security-guidance@claude-plugins-official"
  )

  local optional_plugins=(
    "supabase@claude-plugins-official"
    "playwright@claude-plugins-official"
    "vercel@claude-plugins-official"
  )

  local missing_required=()
  local missing_optional=()

  if [ -f "$settings_file" ]; then
    for plugin in "${required_plugins[@]}"; do
      local name="${plugin%%@*}"
      if grep -q "\"$plugin\"" "$settings_file" 2>/dev/null; then
        ok "$name"
      else
        fail "$name  → Enable in Claude Code settings"
        missing_required+=("$plugin")
      fi
    done

    echo ""
    echo "  Optional (enable if you use them):"
    for plugin in "${optional_plugins[@]}"; do
      local name="${plugin%%@*}"
      if grep -q "\"$plugin\"" "$settings_file" 2>/dev/null; then
        ok "$name"
      else
        warn "$name  → Enable if needed"
        missing_optional+=("$plugin")
      fi
    done
  else
    warn "No settings.json found — plugins not yet configured"
    echo "   See settings.json.example in the LazyFlow repo for the full list"
    missing_required=("${required_plugins[@]}")
  fi

  echo ""

  # MCP Servers
  echo -e "${BOLD}MCP Servers:${RESET}"
  echo ""

  if command -v claude &>/dev/null; then
    # Check for Task Master AI MCP
    if claude mcp list 2>/dev/null | grep -qi "task-master" 2>/dev/null; then
      ok "Task Master AI       configured"
    else
      fail "Task Master AI       NOT FOUND"
      echo "   Run: claude mcp add task-master-ai -- npx -y task-master-ai"
    fi

    # Check for GitHub MCP
    if claude mcp list 2>/dev/null | grep -qi "github" 2>/dev/null; then
      ok "GitHub MCP           configured"
    else
      fail "GitHub MCP           NOT FOUND"
      echo "   Run: claude mcp add github -- npx -y @anthropic/claude-code-github-mcp"
    fi
  else
    warn "Cannot check MCP servers (Claude Code CLI not found)"
  fi

  echo ""
}

# ── Step 7: Post-install summary ─────────────────────

show_summary() {
  echo -e "${BOLD}┌──────────────────────────────────────────────┐${RESET}"
  echo -e "${BOLD}│  ${GREEN}✅ LazyFlow installed successfully!${RESET}${BOLD}          │${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  Next steps:                                 │${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  1. Enable required plugins in Claude Code   │${RESET}"
  echo -e "${BOLD}│     (see settings.json.example for full list)│${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  2. Configure MCP servers:                   │${RESET}"
  echo -e "${BOLD}│     - Task Master AI (required)              │${RESET}"
  echo -e "${BOLD}│     - GitHub MCP (required)                  │${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  3. Set up your ~/.claude/CLAUDE.md:         │${RESET}"
  echo -e "${BOLD}│     See CLAUDE.md.example for a template     │${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  4. Start your first project:                │${RESET}"
  echo -e "${BOLD}│     Run: /new-project in Claude Code         │${RESET}"
  echo -e "${BOLD}│                                              │${RESET}"
  echo -e "${BOLD}│  5. Run diagnostics anytime:                 │${RESET}"
  echo -e "${BOLD}│     bash ~/.claude/scripts/doctor.sh         │${RESET}"
  echo -e "${BOLD}└──────────────────────────────────────────────┘${RESET}"
  echo ""
}

# ── Main ─────────────────────────────────────────────

main() {
  header
  check_prerequisites
  setup_source
  backup_existing
  install_files
  cleanup
  check_plugins
  show_summary
}

trap cleanup EXIT
main "$@"
