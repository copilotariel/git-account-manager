#!/bin/bash
# =============================================================================
# 🔄 git.sh - Git Operations
# =============================================================================
#
# Description:
#   Functions for Git configuration and operations related to
#   multi-account management.
#
# Features:
#   - Configure user identity (name, email)
#   - Configure SSH command
#   - Get current configuration
#   - Validate git repository
#
# =============================================================================

# Include guard
[[ -n "${_GIT_SH_LOADED:-}" ]] && return 0
_GIT_SH_LOADED=1

# =============================================================================
# VALIDATION
# =============================================================================

# Check if we're in a git repository
# Usage: git_in_repo
# Returns: 0 if in repo, 1 if not
git_in_repo() {
    git rev-parse --git-dir > /dev/null 2>&1
}

# Require being in a git repository (exit with message if not)
# Usage: git_require_repo
git_require_repo() {
    if ! git_in_repo; then
        echo "❌ Not in a git repository"
        echo "📍 Please navigate to your project folder first"
        exit 1
    fi
}

# =============================================================================
# CONFIGURATION GETTERS
# =============================================================================

# Get current git user name
# Usage: git_get_name [--global]
git_get_name() {
    local global_flag="${1:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.name 2>/dev/null || echo ""
    else
        git config user.name 2>/dev/null || echo ""
    fi
}

# Get current git user email
# Usage: git_get_email [--global]
git_get_email() {
    local global_flag="${1:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.email 2>/dev/null || echo ""
    else
        git config user.email 2>/dev/null || echo ""
    fi
}

# Get current SSH command
# Usage: git_get_ssh_command [--global]
git_get_ssh_command() {
    local global_flag="${1:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global core.sshCommand 2>/dev/null || echo ""
    else
        git config core.sshCommand 2>/dev/null || echo ""
    fi
}

# Get current GPG signing key
# Usage: git_get_signing_key [--global]
git_get_signing_key() {
    local global_flag="${1:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.signingkey 2>/dev/null || echo ""
    else
        git config user.signingkey 2>/dev/null || echo ""
    fi
}

# Get all current configuration as a summary
# Usage: git_get_status
# Returns: formatted status string
git_get_status() {
    echo "Name: $(git_get_name)"
    echo "Email: $(git_get_email)"
    echo "SSH Command: $(git_get_ssh_command)"
    echo "GPG Key: $(git_get_signing_key)"
}

# =============================================================================
# CONFIGURATION SETTERS
# =============================================================================

# Set git user name
# Usage: git_set_name "John Doe" [--global]
git_set_name() {
    local name="$1"
    local global_flag="${2:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.name "$name"
    else
        git config user.name "$name"
    fi
}

# Set git user email
# Usage: git_set_email "john@example.com" [--global]
git_set_email() {
    local email="$1"
    local global_flag="${2:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.email "$email"
    else
        git config user.email "$email"
    fi
}

# Set SSH command
# Usage: git_set_ssh_command "ssh -i ~/.ssh/id_ed25519_account" [--global]
git_set_ssh_command() {
    local ssh_command="$1"
    local global_flag="${2:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global core.sshCommand "$ssh_command"
    else
        git config core.sshCommand "$ssh_command"
    fi
}

# Set GPG signing key
# Usage: git_set_signing_key "KEY_ID" [--global]
git_set_signing_key() {
    local key_id="$1"
    local global_flag="${2:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.signingkey "$key_id"
    else
        git config user.signingkey "$key_id"
    fi
}

# =============================================================================
# ACCOUNT SWITCHING
# =============================================================================

# Configure all settings for an account
# Usage: git_configure_account "name" "email" "ssh_key" ["gpg_key"]
git_configure_account() {
    local name="$1"
    local email="$2"
    local ssh_key="$3"
    local gpg_key="${4:-}"
    
    local ssh_key_expanded="${ssh_key/#\~/$HOME}"
    local ssh_command="ssh -i $ssh_key_expanded"
    
    # Set global configuration (for cloning new repos)
    git config --global user.name "$name"
    git config --global user.email "$email"
    git config --global core.sshCommand "$ssh_command"
    
    # Set local configuration (if in a repo)
    if git_in_repo; then
        git config user.name "$name"
        git config user.email "$email"
        git config core.sshCommand "$ssh_command"
        
        if [ -n "$gpg_key" ]; then
            git config user.signingkey "$gpg_key"
        fi
    fi
    
    # Set global GPG key if specified
    if [ -n "$gpg_key" ]; then
        git config --global user.signingkey "$gpg_key"
    fi
}

# =============================================================================
# REMOTE OPERATIONS
# =============================================================================

# Get the remote URL for origin
# Usage: git_get_remote_url
git_get_remote_url() {
    git remote get-url origin 2>/dev/null || echo ""
}

# Extract owner/repo from GitHub URL
# Usage: git_parse_github_url
# Returns: "owner/repo" format
git_parse_github_url() {
    local url=$(git_get_remote_url)
    
    if [ -z "$url" ]; then
        return 1
    fi
    
    # Handle SSH format: git@github.com:owner/repo.git
    if [[ "$url" == git@github.com:* ]]; then
        echo "$url" | sed 's/git@github.com:\(.*\)\.git/\1/'
    # Handle HTTPS format: https://github.com/owner/repo.git
    elif [[ "$url" == https://github.com/* ]]; then
        echo "$url" | sed 's|https://github.com/\(.*\)\.git|\1|'
    else
        echo "$url"
    fi
}

# =============================================================================
# ADDITIONAL UTILITIES
# =============================================================================

# Get current user (alias)
git_get_current_user() {
    git_get_name
}

# Get current email (alias)
git_get_current_email() {
    git_get_email
}

# Generic git config get
git_config_get() {
    local key="$1"
    git config "$key" 2>/dev/null || echo ""
}

# Build SSH command string for git
git_build_ssh_command() {
    local key_path="$1"
    echo "ssh -i $key_path -o StrictHostKeyChecking=accept-new"
}

# Check if remote is GitHub
git_is_github_repo() {
    local url=$(git_get_remote_url)
    [[ "$url" == *github.com* ]]
}

