# openclaw-install

One-command installer for [OpenClaw](https://openclaw.ai) — the open-source personal AI agent framework.

Your bot. Your machine. Your data.

---

## Quick Install

```bash
curl -fsSL https://get.openclaw.ai/install.sh | bash
```

That's it. The script auto-detects your OS (macOS or Linux) and handles everything.

---

## What You'll Need

Before running, grab these two things (takes ~2 minutes):

1. **OpenRouter API key** → [openrouter.ai/keys](https://openrouter.ai/keys)  
   Gives your bot access to Claude, GPT-4, Gemini, and more. Pay-as-you-go, no subscription.

2. **Telegram bot token** → Message [@BotFather](https://t.me/BotFather) on Telegram → `/newbot`  
   This is how you'll talk to your bot.

---

## What It Does

```
[1/6] Checks your system (macOS or Linux)
[2/6] Installs Node.js if needed
[3/6] Installs OpenClaw
[4/6] Configures your bot with your API keys
[5/6] Installs starter workspace + core skills
[6/6] Starts the gateway service
```

After install, your bot is live on Telegram and ready to chat.

---

## Manual / Scripted Install

If you'd rather download first and inspect before running:

```bash
curl -fsSL https://get.openclaw.ai/install.sh -o install.sh
# review install.sh
bash install.sh
```

Or pass keys as flags (useful for automation):

```bash
bash install.sh --or-key sk-or-... --tg-token 123456:ABC... --name mybot
```

---

## Uninstall

```bash
curl -fsSL https://get.openclaw.ai/uninstall.sh | bash
```

Removes OpenClaw, the gateway service, and your workspace. Fully reversible.

---

## After Install

- Message your bot on Telegram to start
- Run `openclaw tui` to open the terminal UI
- Check logs: `openclaw gateway logs`
- Status: `openclaw gateway status`

---

## Supported Platforms

| Platform | Status |
|----------|--------|
| Ubuntu / Debian | ✅ |
| Other Linux | ✅ |
| macOS | ✅ |
| Windows (WSL2) | 🔜 |

---

## Powered by ClawMechanic

The starter kit and skills included in this installer are curated by [ClawMechanic](https://clawmechanic.ai) — managed hosting, monitoring, and skills for OpenClaw bots.

- [clawmechanic.ai](https://clawmechanic.ai)
- [openclaw.ai](https://openclaw.ai)
- [clawhub.com](https://clawhub.com) — skill marketplace
