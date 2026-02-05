#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────
# LazyFlow Doctor
# Diagnose installation and dependency status
# Run: bash ~/.claude/scripts/doctor.sh
# ─────────────────────────────────────────────────────

CLAUDE_DIR="$HOME/.claude"
BOLD="\033[1m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
CYAN="\033[36m"
RESET="\033[0m"

issues=0

ok()    { echo -e "  ${GREEN}✅${RESET} $1"; }
fail()  { echo -e "  ${RED}❌${RESET} $1"; issues=$((issues + 1)); }
warn()  { echo -e "  ${YELLOW}⚠️${RESET}  $1"; }
sep()   { echo -e "  ${BOLD}─────────────────────────────────────────${RESET}"; }

echo ""
echo -e "${BOLD}  LazyFlow Dependency Check${RESET}"
sep

# ── CLI Tools ────────────────────────────────────────

echo -e "  ${BOLD}CLI Tools:${RESET}"

if command -v claude &>/dev/null; then
  ok "Claude Code CLI      installed ($(claude --version 2>/dev/null || echo '?'))"
else
  fail "Claude Code CLI      NOT FOUND → https://docs.anthropic.com/en/docs/claude-code/overview"
fi

if command -v node &>/dev/null; then
  local_node=$(node --version)
  local_major=$(echo "$local_node" | sed 's/v//' | cut -d. -f1)
  if [ "$local_major" -ge 20 ]; then
    ok "Node.js              installed ($local_node)"
  else
    warn "Node.js              installed ($local_node) — v20+ recommended"
  fi
else
  fail "Node.js              NOT FOUND → https://nodejs.org/"
fi

if command -v git &>/dev/null; then
  ok "git                  installed ($(git --version | cut -d' ' -f3))"
else
  fail "git                  NOT FOUND → https://git-scm.com/"
fi

if command -v gh &>/dev/null; then
  ok "GitHub CLI (gh)      installed ($(gh --version | head -1 | cut -d' ' -f3))"
else
  warn "GitHub CLI (gh)      NOT FOUND (recommended) → https://cli.github.com/"
fi

sep

# ── Workflow Files ───────────────────────────────────

echo -e "  ${BOLD}Workflow Files:${RESET}"

check_file() {
  local file="$1"
  local label="$2"
  if [ -f "$CLAUDE_DIR/$file" ]; then
    ok "$label"
  else
    fail "$label → missing from ~/.claude/"
  fi
}

check_file "templates/workflow-claude.md" "templates/workflow-claude.md"
check_file "WORKFLOW-ARCHITECTURE.md"     "WORKFLOW-ARCHITECTURE.md"
check_file "WORKFLOW-REFERENCE.md"        "WORKFLOW-REFERENCE.md"
check_file "CHANGELOG.md"                 "CHANGELOG.md"

# Check commands
if [ -d "$CLAUDE_DIR/commands" ]; then
  local_cmd_count=$(ls "$CLAUDE_DIR/commands/"*.md 2>/dev/null | wc -l | tr -d ' ')
  if [ "$local_cmd_count" -ge 70 ]; then
    ok "commands/             $local_cmd_count files"
  else
    warn "commands/             $local_cmd_count files (expected ~75)"
  fi
else
  fail "commands/             directory missing"
fi

# Check workflows
if [ -d "$CLAUDE_DIR/workflows" ]; then
  local_wf_count=$(ls "$CLAUDE_DIR/workflows/"*.md 2>/dev/null | wc -l | tr -d ' ')
  if [ "$local_wf_count" -ge 7 ]; then
    ok "workflows/            $local_wf_count files"
  else
    warn "workflows/            $local_wf_count files (expected 8)"
  fi
else
  fail "workflows/            directory missing"
fi

sep

# ── Plugins ──────────────────────────────────────────

echo -e "  ${BOLD}Plugins (Required):${RESET}"

settings_file="$CLAUDE_DIR/settings.json"

check_plugin() {
  local plugin_id="$1"
  local name="$2"
  local required="$3"

  if [ ! -f "$settings_file" ]; then
    if [ "$required" = "required" ]; then
      fail "$name"
    else
      warn "$name"
    fi
    return
  fi

  if grep -q "\"$plugin_id\"" "$settings_file" 2>/dev/null; then
    ok "$name"
  else
    if [ "$required" = "required" ]; then
      fail "$name → Enable in Claude Code settings"
    else
      warn "$name → Enable if needed"
    fi
  fi
}

check_plugin "superpowers@claude-plugins-official"           "superpowers"           "required"
check_plugin "everything-claude-code@everything-claude-code" "everything-claude-code" "required"
check_plugin "commit-commands@claude-plugins-official"       "commit-commands"       "required"
check_plugin "pr-review-toolkit@claude-plugins-official"     "pr-review-toolkit"     "required"
check_plugin "github@claude-plugins-official"                "github"                "required"
check_plugin "context7@claude-plugins-official"              "context7"              "required"
check_plugin "hookify@claude-plugins-official"               "hookify"               "required"
check_plugin "ralph-loop@claude-plugins-official"            "ralph-loop"            "required"
check_plugin "design-engineer@design-engineer"               "design-engineer"       "required"
check_plugin "document-skills@anthropic-agent-skills"        "document-skills"       "required"
check_plugin "code-review@claude-plugins-official"           "code-review"           "required"
check_plugin "feature-dev@claude-plugins-official"           "feature-dev"           "required"
check_plugin "claude-md-management@claude-plugins-official"  "claude-md-management"  "required"
check_plugin "security-guidance@claude-plugins-official"     "security-guidance"     "required"

echo ""
echo -e "  ${BOLD}Plugins (Optional):${RESET}"

check_plugin "supabase@claude-plugins-official"              "supabase"              "optional"
check_plugin "playwright@claude-plugins-official"            "playwright"            "optional"
check_plugin "vercel@claude-plugins-official"                "vercel"                "optional"

sep

# ── MCP Servers ──────────────────────────────────────

echo -e "  ${BOLD}MCP Servers:${RESET}"

if command -v claude &>/dev/null; then
  mcp_list=$(claude mcp list 2>/dev/null || echo "")

  if echo "$mcp_list" | grep -qi "task-master" 2>/dev/null; then
    ok "Task Master AI       configured"
  else
    fail "Task Master AI       NOT FOUND"
    echo "     Run: claude mcp add task-master-ai -- npx -y task-master-ai"
  fi

  if echo "$mcp_list" | grep -qi "github" 2>/dev/null; then
    ok "GitHub MCP           configured"
  else
    fail "GitHub MCP           NOT FOUND"
    echo "     Run: claude mcp add github -- npx -y @anthropic/claude-code-github-mcp"
  fi
else
  warn "Cannot check MCP servers (Claude Code CLI not found)"
fi

sep

# ── Template Version ─────────────────────────────────

echo -e "  ${BOLD}Template Version:${RESET}"

if [ -f "$CLAUDE_DIR/templates/workflow-claude.md" ]; then
  version=$(grep -o 'v[0-9]\+\.[0-9]\+\(\.[0-9]\+\)\?' "$CLAUDE_DIR/templates/workflow-claude.md" | head -1 || echo "unknown")
  ok "Workflow template     $version"
else
  warn "Template not installed"
fi

sep

# ── Summary ──────────────────────────────────────────

echo ""
if [ "$issues" -eq 0 ]; then
  echo -e "  ${GREEN}${BOLD}All checks passed! LazyFlow is ready.${RESET}"
else
  echo -e "  ${RED}${BOLD}$issues issue(s) found.${RESET} Fix them above and re-run:"
  echo -e "  ${CYAN}bash ~/.claude/scripts/doctor.sh${RESET}"
fi
echo ""
