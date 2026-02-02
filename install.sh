#!/bin/bash
# =============================================================================
# 📦 install.sh - Git Account Manager Installation Script
# =============================================================================
#
# Description:
#   Installs Git Account Manager to your system.
#
# Installation Locations:
#   Local:  ~/bin/git-account
#           ~/.local/lib/git-account-manager/
#
#   Global: /usr/local/bin/git-account
#           /usr/local/lib/git-account-manager/
#
# Usage:
#   ./install.sh         - Install locally (~/bin)
#   ./install.sh --global - Install system-wide (/usr/local)
#
# =============================================================================

set -e

# =============================================================================
# CONFIGURATION
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_MODE="${1:-local}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

print_step() {
    echo -e "${CYAN}▶${NC} $1"
}

print_success() {
    echo -e "${GREEN}✅${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠️${NC} $1"
}

print_error() {
    echo -e "${RED}❌${NC} $1"
}

# =============================================================================
# INSTALLATION FUNCTIONS
# =============================================================================

install_local() {
    local BIN_DIR="$HOME/bin"
    local LIB_DIR="$HOME/.local/lib/git-account-manager"
    local ZSH_COMP_DIR="$HOME/.zsh/completions"
    local BASH_COMP_DIR="$HOME/.local/share/bash-completion/completions"
    
    echo ""
    echo -e "${CYAN}🏠 Installing locally to ~/bin${NC}"
    echo ""
    
    # Create directories
    print_step "Creating directories..."
    mkdir -p "$BIN_DIR"
    mkdir -p "$LIB_DIR"
    
    # Copy lib files
    print_step "Installing library modules..."
    cp -r "$SCRIPT_DIR/lib/"* "$LIB_DIR/"
    
    # Copy bin files
    print_step "Installing git-account command..."
    cp "$SCRIPT_DIR/bin/git-account" "$BIN_DIR/git-account"
    chmod +x "$BIN_DIR/git-account"
    
    # Install shell completions
    print_step "Installing shell completions..."
    
    # Zsh completions
    if [[ -n "${ZSH_VERSION:-}" ]] || command -v zsh &>/dev/null; then
        mkdir -p "$ZSH_COMP_DIR"
        cp "$SCRIPT_DIR/completions/_git-account" "$ZSH_COMP_DIR/"
        print_success "Zsh completion installed to $ZSH_COMP_DIR"
        
        # Also install to site-functions for auto-loading (if writable)
        local SITE_FUNC_DIR="/usr/local/share/zsh/site-functions"
        if [[ -w "$SITE_FUNC_DIR" ]] || [[ -w "/usr/local/share/zsh" ]]; then
            mkdir -p "$SITE_FUNC_DIR" 2>/dev/null
            cp "$SCRIPT_DIR/completions/_git-account" "$SITE_FUNC_DIR/" 2>/dev/null && \
                print_success "Zsh completion also installed to $SITE_FUNC_DIR (auto-loads)"
        fi
        
        # Check if fpath is configured
        if ! grep -q 'fpath=.*completions' ~/.zshrc 2>/dev/null; then
            echo "    Add to ~/.zshrc: fpath=(~/.zsh/completions \$fpath)"
        fi
        
        # Rebuild completion cache (always, not just when running in zsh)
        rm -f ~/.zcompdump* 2>/dev/null
        print_success "Completion cache cleared - completions will work in new terminals"
    fi
    
    # Bash completions
    if [[ -n "${BASH_VERSION:-}" ]] || command -v bash &>/dev/null; then
        mkdir -p "$BASH_COMP_DIR"
        cp "$SCRIPT_DIR/completions/git-account.bash" "$BASH_COMP_DIR/git-account"
        print_success "Bash completion installed to $BASH_COMP_DIR"
    fi
    
    # Fish completions
    local FISH_COMP_DIR="$HOME/.config/fish/completions"
    if command -v fish &>/dev/null; then
        mkdir -p "$FISH_COMP_DIR"
        cp "$SCRIPT_DIR/completions/git-account.fish" "$FISH_COMP_DIR/"
        print_success "Fish completion installed to $FISH_COMP_DIR"
    fi
    
    # Check PATH
    if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
        print_warning "~/bin is not in your PATH"
        echo ""
        echo "Add this to your ~/.bashrc or ~/.zshrc:"
        echo "  export PATH=\"\$HOME/bin:\$PATH\""
        echo ""
    fi
    
    print_success "Local installation complete!"
}

install_global() {
    local BIN_DIR="/usr/local/bin"
    local LIB_DIR="/usr/local/lib/git-account-manager"
    
    echo ""
    echo -e "${CYAN}🌍 Installing globally to /usr/local${NC}"
    echo ""
    
    # Check for sudo access
    if ! sudo -n true 2>/dev/null; then
        print_warning "Sudo access required"
    fi
    
    # Create lib directory
    print_step "Creating library directory..."
    sudo mkdir -p "$LIB_DIR"
    
    # Copy lib files
    print_step "Installing library modules..."
    sudo cp -r "$SCRIPT_DIR/lib/"* "$LIB_DIR/"
    
    # Copy bin files
    print_step "Installing git-account command..."
    sudo cp "$SCRIPT_DIR/bin/git-account" "$BIN_DIR/git-account"
    sudo chmod +x "$BIN_DIR/git-account"
    
    # Install shell completions
    print_step "Installing shell completions..."
    
    # Zsh completions
    local ZSH_COMP_DIR="/usr/local/share/zsh/site-functions"
    if [[ -d "/usr/local/share/zsh" ]] || command -v zsh &>/dev/null; then
        sudo mkdir -p "$ZSH_COMP_DIR"
        sudo cp "$SCRIPT_DIR/completions/_git-account" "$ZSH_COMP_DIR/"
        print_success "Zsh completion installed"
    fi
    
    # Bash completions
    local BASH_COMP_DIR="/etc/bash_completion.d"
    if [[ -d "$BASH_COMP_DIR" ]]; then
        sudo cp "$SCRIPT_DIR/completions/git-account.bash" "$BASH_COMP_DIR/git-account"
        print_success "Bash completion installed"
    fi
    
    print_success "Global installation complete!"
}

# =============================================================================
# DEPENDENCY CHECK
# =============================================================================

check_dependencies() {
    echo ""
    print_step "Checking dependencies..."
    
    local missing=()
    
    if ! command -v git &>/dev/null; then
        missing+=("git")
    else
        print_success "Git installed"
    fi
    
    if ! command -v ssh &>/dev/null; then
        missing+=("ssh")
    else
        print_success "SSH installed"
    fi
    
    if command -v gpg &>/dev/null; then
        print_success "GPG installed (optional)"
    else
        print_warning "GPG not installed (optional - for commit signing)"
    fi
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo ""
        print_error "Missing required dependencies: ${missing[*]}"
        exit 1
    fi
}

# =============================================================================
# MAIN
# =============================================================================

echo ""
echo -e "${CYAN}🚀 Git Account Manager Installer${NC}"
echo "=================================="

check_dependencies

case "$INSTALL_MODE" in
    --global|-g)
        install_global
        ;;
    --local|-l|local)
        install_local
        ;;
    --help|-h)
        echo ""
        echo "Usage: $0 [--local | --global]"
        echo ""
        echo "Options:"
        echo "  --local   Install to ~/bin (default)"
        echo "  --global  Install to /usr/local (requires sudo)"
        echo ""
        exit 0
        ;;
    *)
        install_local
        ;;
esac

echo ""
echo -e "${GREEN}🎉 Installation complete!${NC}"
echo ""
echo "Quick start:"
echo "  git-account help    Show all commands"
echo "  git-account add     Add your first account"
echo ""
echo -e "${CYAN}📚 Documentation: README.md${NC}"
