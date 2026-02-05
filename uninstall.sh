#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────
# LazyFlow Uninstaller
# Removes workflow files from ~/.claude/
# Does NOT touch: CLAUDE.md, settings.json, projects/
# ─────────────────────────────────────────────────────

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

echo ""
echo -e "${BOLD}LazyFlow Uninstaller${RESET}"
echo "This will remove LazyFlow workflow files from ~/.claude/"
echo ""
echo "Files that will be removed:"
echo "  - templates/workflow-claude.md"
echo "  - commands/*.md (all workflow commands)"
echo "  - workflows/*.md (all workflow docs)"
echo "  - scripts/statusline.sh, scripts/doctor.sh"
echo "  - WORKFLOW-ARCHITECTURE.md"
echo "  - WORKFLOW-REFERENCE.md"
echo "  - CHANGELOG.md"
echo ""
echo "Files that will NOT be touched:"
echo "  - CLAUDE.md (your personal preferences)"
echo "  - settings.json (your plugin config)"
echo "  - projects/ (your project data)"
echo "  - sessions/ (your session data)"
echo ""

read -p "Continue with uninstall? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "Uninstall cancelled."
  exit 0
fi

echo ""

# Check for backup to offer restore
latest_backup=""
if ls -d "$CLAUDE_DIR"/backup-* &>/dev/null 2>&1; then
  latest_backup=$(ls -dt "$CLAUDE_DIR"/backup-* 2>/dev/null | head -1)
fi

# Remove workflow files
info "Removing LazyFlow files..."

# Templates
rm -f "$CLAUDE_DIR/templates/workflow-claude.md"
ok "Removed templates/workflow-claude.md"

# Commands
if [ -d "$CLAUDE_DIR/commands" ]; then
  rm -f "$CLAUDE_DIR/commands/"*.md
  rmdir "$CLAUDE_DIR/commands" 2>/dev/null || true
  ok "Removed commands/"
fi

# Workflows
if [ -d "$CLAUDE_DIR/workflows" ]; then
  rm -f "$CLAUDE_DIR/workflows/"*.md
  rmdir "$CLAUDE_DIR/workflows" 2>/dev/null || true
  ok "Removed workflows/"
fi

# Scripts
rm -f "$CLAUDE_DIR/scripts/statusline.sh"
rm -f "$CLAUDE_DIR/scripts/doctor.sh"
rmdir "$CLAUDE_DIR/scripts" 2>/dev/null || true
ok "Removed scripts/"

# Reference docs
rm -f "$CLAUDE_DIR/WORKFLOW-ARCHITECTURE.md"
rm -f "$CLAUDE_DIR/WORKFLOW-REFERENCE.md"
rm -f "$CLAUDE_DIR/CHANGELOG.md"
ok "Removed reference documents"

echo ""
ok "LazyFlow uninstalled successfully."

# Offer restore from backup
if [ -n "$latest_backup" ]; then
  echo ""
  warn "A backup was found at: $latest_backup"
  read -p "Would you like to restore from this backup? (y/N) " -n 1 -r
  echo ""
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    info "Restoring from backup..."
    cp -r "$latest_backup"/* "$CLAUDE_DIR/" 2>/dev/null || true
    ok "Restored from $latest_backup"
  fi
fi

echo ""
