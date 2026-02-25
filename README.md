# NanoBot Termux Installer

Interactive installer for [nanobot](https://github.com/HKUDS/nanobot) on Android via Termux.

**nanobot**: Ultra-lightweight AI assistant (~4,000 lines, Python-based)

## Features

- ✅ Interactive menu-driven installation
- ✅ Auto-detects and installs Python if needed
- ✅ Configures popular LLM providers (OpenRouter, Moonshot, DeepSeek, Qwen, Groq)
- ✅ Tested on Termux (no root required)

## Quick Install

```bash
pkg install -y wget
wget https://raw.githubusercontent.com/mansanitizer/NanoBot_Termux/main/install_nanobot_termux.sh
chmod +x install_nanobot_termux.sh
./install_nanobot_termux.sh
```

## Interactive Menu

```bash
./install_nanobot_termux.sh --menu
```

Options:
1. Full install (Python + nanobot + config)
2. Configure API key only
3. Test nanobot
4. Remove nanobot
5. Exit

## Manual Usage

```bash
# Remove nanobot
./install_nanobot_termux.sh --remove

# Show version
./install_nanobot_termux.sh --version

# Show help
./install_nanobot_termux.sh --help
```

## After Installation

```bash
# Chat with nanobot
nanobot agent -m "Hello!"

# Interactive mode
nanobot agent

# Start gateway (for Telegram/Discord channels)
nanobot gateway

# Check status
nanobot status
```

## Supported Providers

| Provider | Model | Get API Key |
|----------|-------|-------------|
| OpenRouter | Auto | [openrouter.ai/keys](https://openrouter.ai/keys) |
| Moonshot/Kimi | moonshot-v1-8k | [platform.moonshot.cn](https://platform.moonshot.cn) |
| DeepSeek | deepseek-chat | [platform.deepseek.com](https://platform.deepseek.com) |
| Qwen | qwen-plus | [dashscope.console.aliyun.com](https://dashscope.console.aliyun.com) |
| Groq | llama-3.3-70b | [console.groq.com](https://console.groq.com) |

## Credits

- [nanobot](https://github.com/HKUDS/nanobot) by HKUDS
- Inspired by [androidmalware/OpenClaw_Termux](https://github.com/androidmalware/OpenClaw_Termux)
