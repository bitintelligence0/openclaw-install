#!/bin/bash
# =============================================================================
#  OpenClaw — Uninstaller
#  Removes OpenClaw gateway, config, and workspace.
#  Does NOT touch Mechanic agent.
# =============================================================================
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

info()    { echo -e "  ${CYAN}→ $1${NC}"; }
success() { echo -e "  ${GREEN}✓ $1${NC}"; }
warn()    { echo -e "  ${YELLOW}⚠ $1${NC}"; }
error()   { echo -e "  ${RED}✗ $1${NC}" >&2; exit 1; }

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}OpenClaw — Uninstaller${NC}                       ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
echo ""

# Confirm
read -rp "  Remove OpenClaw + workspace? This is irreversible. (yes/no): " _confirm < /dev/tty || _confirm="no" # Fallback to no if no tty
[[ "$_confirm" != "yes" ]] && echo "  Aborted." && exit 0

echo ""

# Stop + remove gateway service (systemd)
info "Stopping gateway service..."
systemctl stop openclaw-gateway 2>/dev/null || true
systemctl disable openclaw-gateway 2>/dev/null || true
rm -f /etc/systemd/system/openclaw-gateway.service
systemctl daemon-reload 2>/dev/null || true

# Stop + remove gateway service (systemd user)
systemctl --user stop openclaw-gateway 2>/dev/null || true
systemctl --user disable openclaw-gateway 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/openclaw-gateway.service" 2>/dev/null || true
systemctl --user daemon-reload 2>/dev/null || true

# Kill any running openclaw processes
pkill -f openclaw-gateway 2>/dev/null || true
pkill -f openclaw-tui 2>/dev/null || true
success "Gateway stopped"

# Remove npm package
info "Removing OpenClaw package..."
if command -v npm &>/dev/null; then
  npm uninstall -g openclaw 2>/dev/null || true
fi
rm -f /usr/local/bin/openclaw /usr/bin/openclaw 2>/dev/null || true
success "OpenClaw removed"

# Remove config + workspace
info "Removing workspace and config..."
rm -rf "$HOME/.openclaw"
success "Workspace removed"

echo ""
echo -e "  ${GREEN}✓ Done. OpenClaw has been removed.${NC}"
echo ""
