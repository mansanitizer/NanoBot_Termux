#!/data/data/com.termux/files/usr/bin/bash
# install_nanobot_termux.sh
# Interactive installer for nanobot on Android via Termux
# Version: 1.0

set -Eeuo pipefail

SCRIPT_VERSION="1.0"

# ---------- Colors ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ---------- Helpers ----------
section() { printf "\n${BLUE}==>${NC} %s\n" "$*"; }
success() { printf "${GREEN}[✓]${NC} %s\n" "$*"; }
error() { printf "${RED}[✗]${NC} %s\n" "$*" >&2; }
info() { printf "${YELLOW}[i]${NC} %s\n" "$*"; }
die() { error "$*"; exit 1; }

# ---------- Version ----------
show_version() {
    echo "install_nanobot_termux.sh version $SCRIPT_VERSION"
    exit 0
}

# ---------- Remove nanobot ----------
remove_nanobot() {
    section "Removing nanobot"
    
    if command -v nanobot &> /dev/null; then
        info "Uninstalling nanobot..."
        pip uninstall -y nanobot-ai 2>/dev/null || true
        success "nanobot uninstalled"
    else
        info "nanobot not found in PATH"
    fi
    
    if [ -d "$HOME/.nanobot" ]; then
        read -p "Remove nanobot config directory (~/.nanobot)? [y/N] " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf "$HOME/.nanobot"
            success "Removed config directory"
        fi
    fi
    
    success "nanobot removal complete"
    exit 0
}

# ---------- Check Python ----------
check_python() {
    section "Checking Python installation"
    
    if command -v python &> /dev/null; then
        PYTHON_VERSION=$(python --version 2>&1 | cut -d' ' -f2)
        success "Found Python $PYTHON_VERSION"
        return 0
    elif command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version 2>&1 | cut -d' ' -f2)
        success "Found Python3 $PYTHON_VERSION"
        return 0
    else
        error "Python not found"
        return 1
    fi
}

# ---------- Install Python ----------
install_python() {
    section "Installing Python"
    info "Updating packages..."
    pkg update -y || die "Failed to update packages"
    
    info "Installing Python..."
    pkg install -y python || die "Failed to install Python"
    
    success "Python installed"
}

# ---------- Install nanobot ----------
install_nanobot() {
    section "Installing nanobot"
    
    info "Installing nanobot-ai from PyPI..."
    pip install nanobot-ai || die "Failed to install nanobot"
    
    success "nanobot installed"
}

# ---------- Setup storage ----------
setup_storage() {
    section "Setting up storage"
    
    if [ ! -d "$HOME/storage" ]; then
        info "Requesting storage permission..."
        termux-setup-storage || true
    fi
    
    success "Storage setup complete"
}

# ---------- Configure nanobot ----------
configure_nanobot() {
    section "Configuring nanobot"
    
    info "Running nanobot onboard..."
    nanobot onboard || true
    
    echo
    info "Let's configure your API key"
    echo
    
    # Provider selection
    echo "Select your LLM provider:"
    echo "1) OpenRouter (recommended - free tier available)"
    echo "2) Moonshot/Kimi"
    echo "3) DeepSeek"
    echo "4) Qwen (DashScope)"
    echo "5) Groq"
    echo "6) I'll configure manually later"
    echo
    read -p "Enter choice [1-6]: " provider_choice
    
    case $provider_choice in
        1)
            provider="openrouter"
            api_base="https://openrouter.ai/api/v1"
            model="openrouter/auto"
            echo
            info "Get your free API key at: https://openrouter.ai/keys"
            ;;
        2)
            provider="moonshot"
            api_base="https://api.moonshot.cn/v1"
            model="moonshot/moonshot-v1-8k"
            echo
            info "Get your API key at: https://platform.moonshot.cn/console/api-keys"
            ;;
        3)
            provider="deepseek"
            api_base="https://api.deepseek.com/v1"
            model="deepseek/deepseek-chat"
            echo
            info "Get your API key at: https://platform.deepseek.com/"
            ;;
        4)
            provider="dashscope"
            api_base="https://dashscope.aliyuncs.com/compatible-mode/v1"
            model="dashscope/qwen-plus"
            echo
            info "Get your API key at: https://dashscope.console.aliyun.com/apiKey"
            ;;
        5)
            provider="groq"
            api_base="https://api.groq.com/openai/v1"
            model="groq/llama-3.3-70b-versatile"
            echo
            info "Get your free API key at: https://console.groq.com/keys"
            ;;
        6)
            info "Skipping API configuration. Edit ~/.nanobot/config.json manually."
            return
            ;;
        *)
            error "Invalid choice. Configure manually later in ~/.nanobot/config.json"
            return
            ;;
    esac
    
    echo
    read -p "Enter your API key: " api_key
    
    if [ -z "$api_key" ]; then
        error "No API key provided. Configure manually in ~/.nanobot/config.json"
        return
    fi
    
    # Create config
    mkdir -p "$HOME/.nanobot"
    cat > "$HOME/.nanobot/config.json" << EOF
{
  "providers": {
    "$provider": {
      "apiKey": "$api_key",
      "apiBase": "$api_base"
    }
  },
  "agents": {
    "defaults": {
      "model": "$model"
    }
  }
}
EOF
    
    success "Configuration saved to ~/.nanobot/config.json"
}

# ---------- Test nanobot ----------
test_nanobot() {
    section "Testing nanobot"
    
    info "Running test command..."
    if nanobot status 2>/dev/null; then
        success "nanobot is working!"
    else
        error "nanobot status check failed"
        info "You may need to configure your API key first"
    fi
}

# ---------- Main menu ----------
show_menu() {
    clear
    echo "========================================"
    echo "    nanobot Termux Installer v$SCRIPT_VERSION"
    echo "========================================"
    echo
    echo "1) Install nanobot (full setup)"
    echo "2) Configure API key only"
    echo "3) Test nanobot"
    echo "4) Remove nanobot"
    echo "5) Exit"
    echo
}

# ---------- Full install ----------
full_install() {
    setup_storage
    
    if ! check_python; then
        install_python
    fi
    
    install_nanobot
    configure_nanobot
    test_nanobot
    
    section "Installation Complete!"
    echo
    echo "Usage:"
    echo "  nanobot agent -m 'Hello'    # Single message"
    echo "  nanobot agent               # Interactive mode"
    echo "  nanobot gateway             # Start gateway (for channels)"
    echo "  nanobot status              # Check status"
    echo
    echo "Config file: ~/.nanobot/config.json"
    echo
}

# ---------- Parse Args ----------
if [ $# -gt 0 ]; then
    case "$1" in
        --remove|-r)
            remove_nanobot
            ;;
        --version|-v)
            show_version
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -r, --remove     Remove nanobot"
            echo "  -v, --version    Show version"
            echo "  -h, --help       Show help"
            echo "  --menu           Interactive menu"
            exit 0
            ;;
        --menu|-m)
            # Show interactive menu
            while true; do
                show_menu
                read -p "Select option [1-5]: " choice
                case $choice in
                    1) full_install; read -p "Press Enter to continue..."; ;;
                    2) configure_nanobot; read -p "Press Enter to continue..."; ;;
                    3) test_nanobot; read -p "Press Enter to continue..."; ;;
                    4) remove_nanobot; ;;
                    5) exit 0; ;;
                    *) error "Invalid option"; sleep 2; ;;
                esac
            done
            ;;
    esac
fi

# ---------- Default: Full Install ----------
full_install
