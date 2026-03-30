#!/bin/bash
# =============================================================================
#  OpenClaw — Quick Install
#
#  Open source. No account needed.
#  Just OpenRouter + Telegram and you're live.
#
#  Usage:
#    curl -fsSL https://get.openclaw.ai/install.sh | bash
#
#  Or download-first (recommended):
#    curl -fsSL https://get.openclaw.ai/install.sh -o install.sh && bash install.sh
# =============================================================================

# ── Re-exec with real TTY if piped ───────────────────────────────────────────
if [ -p /dev/stdin ] || [ ! -t 0 ]; then
  if [ -z "${OPENCLAW_REEXEC:-}" ]; then
    TMPSCRIPT=$(mktemp /tmp/openclaw-install.XXXXXX)
    curl -fsSL https://get.openclaw.ai/install.sh -o "$TMPSCRIPT" 2>/dev/null
    chmod +x "$TMPSCRIPT"
    export OPENCLAW_REEXEC=1
    exec bash "$TMPSCRIPT" "$@" </dev/tty
  fi
fi

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; DIM='\033[2m'; NC='\033[0m'

TOTAL_STEPS=6; CURRENT_STEP=0
step()    { CURRENT_STEP=$((CURRENT_STEP+1)); echo ""; echo -e "${GREEN}[$CURRENT_STEP/$TOTAL_STEPS]${NC} ${BOLD}$1${NC}"; }
info()    { echo -e "  ${CYAN}→ $1${NC}"; }
success() { echo -e "  ${GREEN}✓ $1${NC}"; }
warn()    { echo -e "  ${YELLOW}⚠ $1${NC}"; }
error()   { echo -e "  ${RED}✗ $1${NC}" >&2; exit 1; }

MIN_NODE_MAJOR=18
OPENCLAW_HOME="$HOME/.openclaw"
STARTER_KIT_URL="https://get.openclaw.ai/starter-kit.tar.gz"

OPENROUTER_KEY=""; TELEGRAM_TOKEN=""; BOT_NAME=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --or-key)   OPENROUTER_KEY="$2"; shift 2 ;;
    --tg-token) TELEGRAM_TOKEN="$2"; shift 2 ;;
    --name)     BOT_NAME="$2";       shift 2 ;;
    *) shift ;;
  esac
done

# ── Banner ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}OpenClaw — Personal AI Agent${NC}                ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${DIM}Your bot. Your machine. Your data.${NC}          ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  You'll need:"
echo -e "  ${CYAN}1.${NC} An OpenRouter API key  →  openrouter.ai/keys"
echo -e "  ${CYAN}2.${NC} A Telegram bot token   →  t.me/BotFather → /newbot"
echo ""

[ -z "$OPENROUTER_KEY" ] && read -rp "  OpenRouter API key:  " OPENROUTER_KEY </dev/tty
[ -z "$TELEGRAM_TOKEN" ] && read -rp "  Telegram bot token:  " TELEGRAM_TOKEN </dev/tty
[ -z "$BOT_NAME" ]       && read -rp "  Name your bot:       " BOT_NAME </dev/tty

[ -z "$OPENROUTER_KEY" ] && error "OpenRouter key required"
[ -z "$TELEGRAM_TOKEN" ] && error "Telegram token required"
BOT_NAME="${BOT_NAME:-mybot}"

echo ""
echo -e "  ${DIM}Setting up $BOT_NAME — takes about a minute...${NC}"

# ── [1/6] System check ────────────────────────────────────────────────────────
step "Checking system"
OS="$(uname -s)"
[[ "$OS" == "Linux" || "$OS" == "Darwin" ]] || error "Linux or macOS required"
success "$OS detected"

# Swap check (Linux only, low RAM)
if [[ "$OS" == "Linux" ]]; then
  SWAP_TOTAL=$(free -b 2>/dev/null | awk '/Swap:/{print $2}' || echo "1")
  MEM_TOTAL=$(free -b 2>/dev/null | awk '/Mem:/{print $2}' || echo "9999999999")
  if [[ "$SWAP_TOTAL" -eq 0 && "$MEM_TOTAL" -lt 2147483648 ]]; then
    info "Low RAM — adding swap..."
    if [[ ! -f /swapfile ]]; then
      fallocate -l 1G /swapfile 2>/dev/null || dd if=/dev/zero of=/swapfile bs=1M count=1024 >/dev/null 2>&1
      chmod 600 /swapfile && mkswap /swapfile >/dev/null 2>&1
    fi
    swapon /swapfile 2>/dev/null || true
    grep -q '/swapfile' /etc/fstab 2>/dev/null || echo '/swapfile none swap sw 0 0' >> /etc/fstab
    success "Swap enabled"
  fi
fi

# ── [2/6] Node.js ─────────────────────────────────────────────────────────────
step "Checking Node.js"
NODE_OK=false
if command -v node &>/dev/null; then
  NODE_MAJOR=$(node -e "process.stdout.write(process.version.split('.')[0].slice(1))")
  [[ "$NODE_MAJOR" -ge "$MIN_NODE_MAJOR" ]] && NODE_OK=true
fi
if [[ "$NODE_OK" == "false" ]]; then
  info "Installing Node.js v22..."
  if [[ "$OS" == "Darwin" ]]; then
    command -v brew &>/dev/null || error "Homebrew required: brew.sh"
    brew install node >/dev/null 2>&1
  else
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq curl ca-certificates >/dev/null 2>&1
    curl -fsSL https://deb.nodesource.com/setup_22.x 2>/dev/null | bash - >/dev/null 2>&1
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs >/dev/null 2>&1
  fi
fi
success "Node.js $(node --version)"

# ── [3/6] Install OpenClaw ────────────────────────────────────────────────────
step "Installing OpenClaw"
if command -v openclaw &>/dev/null; then
  success "OpenClaw $(openclaw --version 2>/dev/null) already installed"
else
  npm install -g openclaw@latest >/dev/null 2>&1 &
  NPM_PID=$!
  i=0; frames=('-' '\' '|' '/')
  while kill -0 "$NPM_PID" 2>/dev/null; do
    printf "\r  ${CYAN}→ Installing...${NC} [%s]  " "${frames[$((i % 4))]}"
    i=$((i+1)); sleep 0.2
  done
  printf "\r%-50s\r" " "
  wait $NPM_PID || error "Install failed — try: npm install -g openclaw@latest"
  success "OpenClaw $(openclaw --version 2>/dev/null)"
fi
OPENCLAW_BIN=$(which openclaw)

# ── [4/6] Configure ───────────────────────────────────────────────────────────
step "Configuring"
mkdir -p "$OPENCLAW_HOME/secrets"
chmod 700 "$OPENCLAW_HOME/secrets"
echo "$OPENROUTER_KEY" > "$OPENCLAW_HOME/secrets/openrouter.key"
chmod 600 "$OPENCLAW_HOME/secrets/openrouter.key"

CONFIG_FILE="$OPENCLAW_HOME/openclaw.json"
GATEWAY_TOKEN=$(python3 - << PYEOF
import json, os, secrets as sec
config_path = "$CONFIG_FILE"
try:
    with open(config_path) as f: cfg = json.load(f)
except: cfg = {}
cfg.setdefault("agents", {}).setdefault("defaults", {})
cfg["agents"]["defaults"]["workspace"] = "$OPENCLAW_HOME/workspace"
cfg["agents"]["defaults"]["model"] = "openrouter/anthropic/claude-sonnet-4.6"
cfg["agents"]["defaults"]["models"] = {
    "openrouter/anthropic/claude-sonnet-4.6": {"alias": "sonnet"},
    "openrouter/google/gemini-2.5-flash":     {"alias": "flash"},
    "openrouter/anthropic/claude-haiku-4.5":  {"alias": "haiku"},
    "openrouter/openai/gpt-4o":               {"alias": "gpt4o"},
    "openrouter/deepseek/deepseek-chat":      {"alias": "deepseek"},
}
cfg.setdefault("channels", {}).setdefault("telegram", {})
cfg["channels"]["telegram"]["botToken"] = "$TELEGRAM_TOKEN"
cfg["channels"]["telegram"]["enabled"] = True
cfg["channels"]["telegram"]["dmPolicy"] = "open"
cfg["channels"]["telegram"]["allowFrom"] = ["*"]
cfg.setdefault("gateway", {})
cfg["gateway"]["mode"] = "local"
cfg["gateway"].setdefault("auth", {})
if not cfg["gateway"]["auth"].get("token"):
    cfg["gateway"]["auth"]["mode"] = "token"
    cfg["gateway"]["auth"]["token"] = sec.token_hex(32)
os.makedirs(os.path.dirname(config_path), exist_ok=True)
with open(config_path, "w") as f: json.dump(cfg, f, indent=2)
print(cfg["gateway"]["auth"]["token"])
PYEOF
)

mkdir -p "$OPENCLAW_HOME/agents/main/agent"
cat > "$OPENCLAW_HOME/agents/main/agent/auth-profiles.json" << AUTHEOF
{
  "version": 1,
  "profiles": {
    "openrouter:default": {
      "type": "api_key",
      "provider": "openrouter",
      "key": "${OPENROUTER_KEY}"
    }
  },
  "usageStats": { "openrouter:default": { "errorCount": 0, "lastUsed": 0 } }
}
AUTHEOF
success "OpenClaw configured"

# ── [5/6] Starter kit + skills ────────────────────────────────────────────────
step "Installing workspace"
WORKSPACE="$OPENCLAW_HOME/workspace"
mkdir -p "$WORKSPACE"
if curl -fsSL "$STARTER_KIT_URL" -o /tmp/starter-kit.tar.gz 2>/dev/null; then
  tar -xzf /tmp/starter-kit.tar.gz -C "$WORKSPACE" --skip-old-files 2>/dev/null || \
    tar -xzf /tmp/starter-kit.tar.gz -C "$WORKSPACE" 2>/dev/null || true
  rm -f /tmp/starter-kit.tar.gz
  success "Starter kit installed"
else
  success "Workspace ready"
fi

CORE_SKILLS="ddg-web-search in-depth-research memory-tiering clawhub"
SKILL_OK=0
for skill in $CORE_SKILLS; do
  if $OPENCLAW_BIN skills install "$skill" >/dev/null 2>&1; then
    SKILL_OK=$((SKILL_OK+1)); info "$skill"
  else
    sleep 3
    if $OPENCLAW_BIN skills install "$skill" >/dev/null 2>&1; then
      SKILL_OK=$((SKILL_OK+1)); info "$skill"
    else
      warn "$skill (failed)"
    fi
  fi
  sleep 1
done
success "Skills ready ($SKILL_OK/4)"

# ── [6/6] Start gateway ───────────────────────────────────────────────────────
step "Starting gateway"
export OPENROUTER_API_KEY="$OPENROUTER_KEY"
export OPENCLAW_GATEWAY_TOKEN="$GATEWAY_TOKEN"
$OPENCLAW_BIN gateway install --token "$GATEWAY_TOKEN" --force >/dev/null 2>&1 || \
  $OPENCLAW_BIN gateway install --token "$GATEWAY_TOKEN" >/dev/null 2>&1 || true
$OPENCLAW_BIN gateway restart >/dev/null 2>&1 || $OPENCLAW_BIN gateway start >/dev/null 2>&1 || true

GATEWAY_UP=false
for i in $(seq 1 15); do
  sleep 1
  if $OPENCLAW_BIN health 2>/dev/null | grep -qi "ok\|running\|healthy"; then
    GATEWAY_UP=true; break
  fi
done
$GATEWAY_UP && success "Gateway running ✓" || warn "Gateway slow to start — check: openclaw gateway status"

# ── Done ─────────────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC} ${GREEN}${BOLD}✅ $BOT_NAME is live!${NC}$(printf '%*s' $((30 - ${#BOT_NAME})) '')${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}                                              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}1.${NC} Message your bot on Telegram             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${BOLD}2.${NC} Logs: openclaw gateway logs              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ${DIM}openclaw.ai — Your bot. Your machine.${NC}      ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${CYAN}→ Starting your bot...${NC}"
sleep 2
exec openclaw tui </dev/tty
