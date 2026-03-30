# openclaw-install

One-command installer for [OpenClaw](https://openclaw.ai) — the open-source personal AI agent framework.

**Your bot. Your machine. Your data.**

---

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/bitintelligence0/openclaw-install/main/install.sh | bash
```

Auto-detects macOS or Linux. Takes about a minute.

---

## What You'll Need

1. **OpenRouter API key** → [openrouter.ai/keys](https://openrouter.ai/keys)
2. **Telegram bot token** → Message [@BotFather](https://t.me/BotFather) → `/newbot`

---

## What It Installs

- OpenClaw (via npm)
- Node.js v22 if not already installed
- Configures Telegram + OpenRouter
- Starts the gateway as a background service

No starter kit. No third-party connection. Just vanilla OpenClaw on your machine.

---

## Want Monitoring, Auto-Repair & Skills?

Check out [ClawMechanic](https://clawmechanic.ai) — managed hosting and intelligence layer for OpenClaw bots.

---

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/bitintelligence0/openclaw-install/main/uninstall.sh | bash
```

---

## Supported Platforms

| Platform | Status |
|----------|--------|
| Ubuntu / Debian | ✅ |
| Other Linux | ✅ |
| macOS | ✅ |
| Windows (WSL2) | 🔜 |
