#!/bin/bash
# =============================================================================
# 👥 accounts.sh - Account Management
# =============================================================================
#
# Description:
#   High-level functions for managing Git accounts - adding, removing,
#   editing, and switching between accounts.
#   Supports multiple providers: GitHub, GitLab, Bitbucket, Gitea, Azure, custom
#
# Dependencies:
#   - lib/config.sh
#   - lib/ssh.sh
#   - lib/gpg.sh
#   - lib/git.sh
#   - lib/providers.sh
#
# =============================================================================

# Include guard
[[ -n "${_ACCOUNTS_SH_LOADED:-}" ]] && return 0
_ACCOUNTS_SH_LOADED=1

# Get the directory where this script is located
ACCOUNTS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source dependencies
source "$ACCOUNTS_LIB_DIR/config.sh"
source "$ACCOUNTS_LIB_DIR/ssh.sh"
source "$ACCOUNTS_LIB_DIR/gpg.sh"
source "$ACCOUNTS_LIB_DIR/git.sh"
source "$ACCOUNTS_LIB_DIR/colors.sh"
source "$ACCOUNTS_LIB_DIR/providers.sh"

# =============================================================================
# ACCOUNT SWITCHING
# =============================================================================

# Switch to a specific account
# Usage: account_switch "account_name"
# Returns: 0 on success, 1 on failure
account_switch() {
    local account_name="$1"
    
    # Validate account exists
    if ! config_account_exists "$account_name"; then
        print_error "Account '$account_name' not found"
        echo "Available accounts:"
        config_list_accounts | sed 's/^/  - /'
        return 1
    fi
    
    # Get account configuration
    local provider=$(config_get_provider "$account_name")
    local host=$(config_get_host "$account_name")
    local email=$(config_get "$account_name" "email")
    local ssh_key=$(config_get "$account_name" "ssh_key")
    local username=$(config_get "$account_name" "username")
    local cli_user=$(config_get_cli_user "$account_name")
    local gpg_key=$(config_get "$account_name" "gpg_key")
    
    # Get provider info
    local provider_emoji=$(provider_emoji "$provider")
    local provider_name=$(provider_display_name "$provider")
    
    # Validate required fields
    if [ -z "$email" ] || [ -z "$ssh_key" ] || [ -z "$username" ]; then
        print_error "Account '$account_name' is missing required configuration"
        print_tip "Use 'git-account edit $account_name' to fix"
        return 1
    fi
    
    echo "Switching to $account_name account ($provider_emoji $provider_name)..."
    
    # Configure git
    git_configure_account "$username" "$email" "$ssh_key" "$gpg_key"
    
    if [ -n "$gpg_key" ]; then
        echo "Set GPG signing key: $gpg_key"
    fi
    
    # Configure SSH host alias
    local ssh_alias=$(provider_ssh_alias "$account_name" "$provider" "$host")
    ssh_add_config_entry "$ssh_alias" "$host" "$ssh_key" "$account_name ($provider_name)"
    
    # Switch CLI context based on provider
    _switch_cli_context "$provider" "$host" "$cli_user"
    
    # Success message
    print_success "Successfully switched to $account_name account!"
    echo "$provider_emoji Provider: $provider_name"
    echo "🌐 Host: $host"
    echo "📧 Email: $email"
    echo "🔑 Using SSH key: $ssh_key"
    echo "🔗 SSH alias: $ssh_alias"
    if [ -n "$gpg_key" ]; then
        echo "✅ Using GPG key: $gpg_key"
    fi
    echo "🚀 Happy coding!"
    
    return 0
}

# Internal: Switch CLI context for provider
_switch_cli_context() {
    local provider="$1"
    local host="$2"
    local cli_user="$3"
    
    case "$provider" in
        github)
            # GitHub CLI (gh)
            if command -v gh > /dev/null 2>&1 && [ -n "$cli_user" ]; then
                echo "Switching GitHub CLI context..."
                if gh auth switch --hostname "${host:-github.com}" --user "$cli_user" 2>/dev/null; then
                    echo "  ✓ GitHub CLI switched to $cli_user"
                else
                    print_warning "Failed to switch GitHub CLI context"
                    print_tip "You may need to authenticate: gh auth login"
                fi
            fi
            ;;
        gitlab)
            # GitLab CLI (glab)
            if command -v glab > /dev/null 2>&1 && [ -n "$cli_user" ]; then
                echo "Switching GitLab CLI context..."
                # Note: glab uses different authentication mechanism
                print_tip "For GitLab CLI, run: glab auth login --hostname $host"
            fi
            ;;
        *)
            # Other providers - no CLI switch needed
            ;;
    esac
}

# =============================================================================
# ACCOUNT LISTING
# =============================================================================

# List all accounts with details
# Usage: account_list [provider]
account_list() {
    local filter_provider="$1"
    
    if [ -n "$filter_provider" ]; then
        echo "Configured accounts ($(provider_display_name "$filter_provider")):"
        local accounts=$(config_list_accounts_by_provider "$filter_provider")
    else
        echo "Configured accounts:"
        local accounts=$(config_list_accounts)
    fi
    
    if [ -z "$accounts" ]; then
        echo "  No accounts configured"
        print_tip "Use 'git-account add <name>' to add an account"
        return 0
    fi
    
    while IFS= read -r account; do
        local provider=$(config_get_provider "$account")
        local host=$(config_get_host "$account")
        local email=$(config_get "$account" "email")
        local emoji=$(provider_emoji "$provider")
        echo "  $emoji $account ($email) - $host"
    done <<< "$accounts"
}

# List accounts grouped by provider
# Usage: account_list_grouped
account_list_grouped() {
    echo "Configured accounts by provider:"
    echo ""
    
    local providers=$(config_list_providers)
    
    if [ -z "$providers" ]; then
        echo "  No accounts configured"
        print_tip "Use 'git-account add <name>' to add an account"
        return 0
    fi
    
    while IFS= read -r provider; do
        local emoji=$(provider_emoji "$provider")
        local name=$(provider_display_name "$provider")
        echo "$emoji $name:"
        
        local accounts=$(config_list_accounts_by_provider "$provider")
        while IFS= read -r account; do
            local host=$(config_get_host "$account")
            local email=$(config_get "$account" "email")
            echo "  • $account ($email) - $host"
        done <<< "$accounts"
        echo ""
    done <<< "$providers"
}

# =============================================================================
# ACCOUNT CREATION
# =============================================================================

# Add a new account interactively
# Usage: account_add "account_name" [provider]
account_add() {
    local account_name="$1"
    local preset_provider="$2"
    
    # Validate account name
    if [ -z "$account_name" ]; then
        print_error "Account name is required"
        print_tip "Usage: git-account add <account_name>"
        return 1
    fi
    
    # Check if already exists
    if config_account_exists "$account_name"; then
        print_warning "Account '$account_name' already exists"
        print_tip "Use 'git-account edit $account_name' to modify"
        return 1
    fi
    
    print_header "🎆 Adding new account: $account_name"
    echo "📝 Let's collect some information..."
    echo ""
    
    # Select provider
    local provider=""
    if [ -n "$preset_provider" ] && provider_is_valid "$preset_provider"; then
        provider="$preset_provider"
        echo "🌐 Provider: $(provider_emoji "$provider") $(provider_display_name "$provider")"
    else
        echo "🌐 Select Git provider:"
        echo "  1. 🐙 GitHub (github.com)"
        echo "  2. 🦊 GitLab (gitlab.com or self-hosted)"
        echo "  3. 🪣 Bitbucket (bitbucket.org)"
        echo "  4. 🍵 Gitea/Forgejo (self-hosted)"
        echo "  5. ☁️  Azure DevOps (dev.azure.com)"
        echo "  6. 🔧 Custom (other Git hosting)"
        echo ""
        read -p "Select provider (1-6): " provider_choice
        
        case "$provider_choice" in
            1) provider="github" ;;
            2) provider="gitlab" ;;
            3) provider="bitbucket" ;;
            4) provider="gitea" ;;
            5) provider="azure" ;;
            6) provider="custom" ;;
            *) provider="github" ;;
        esac
    fi
    
    local provider_emoji_str=$(provider_emoji "$provider")
    local provider_name=$(provider_display_name "$provider")
    echo "  Selected: $provider_emoji_str $provider_name"
    echo ""
    
    # Get default host for provider
    local default_host=$(provider_default_host "$provider")
    
    # Host configuration
    local host=""
    if [ -z "$default_host" ]; then
        # Self-hosted - must specify
        read -p "🌐 Hostname (required): " host
        if [ -z "$host" ]; then
            print_error "Hostname is required for $provider_name"
            return 1
        fi
    else
        read -p "🌐 Hostname (default: $default_host): " host
        [ -z "$host" ] && host="$default_host"
    fi
    
    # Collect basic info
    read -p "📧 Email: " email
    read -p "👤 Git username: " username
    
    # Smart SSH key detection
    echo ""
    echo "🔍 Looking for SSH keys..."
    local suggested_keys=($(ssh_find_keys "$account_name"))
    
    local ssh_key=""
    if [ ${#suggested_keys[@]} -gt 0 ]; then
        echo "🎉 Found potential SSH keys:"
        for i in "${!suggested_keys[@]}"; do
            echo "  🔑 $((i+1)). ${suggested_keys[i]}"
        done
        echo "  ✏️ $((${#suggested_keys[@]}+1)). Enter custom path"
        echo ""
        read -p "🎯 Select SSH key (1-$((${#suggested_keys[@]}+1))): " key_choice
        
        if [[ "$key_choice" =~ ^[0-9]+$ ]] && [ "$key_choice" -ge 1 ] && [ "$key_choice" -le "${#suggested_keys[@]}" ]; then
            ssh_key="${suggested_keys[$((key_choice-1))]}"
        else
            read -p "🔑 SSH key path: " ssh_key
        fi
    else
        read -p "🔑 SSH key path (default: ~/.ssh/id_ed25519_$account_name): " ssh_key
        [ -z "$ssh_key" ] && ssh_key="~/.ssh/id_ed25519_$account_name"
    fi
    
    # CLI username (for gh, glab, etc.)
    local cli_user=""
    case "$provider" in
        github)
            read -p "🐙 GitHub username (for gh CLI): " cli_user
            ;;
        gitlab)
            read -p "🦊 GitLab username (for glab CLI): " cli_user
            ;;
        *)
            read -p "👤 CLI username (optional): " cli_user
            ;;
    esac
    
    # GPG key
    read -p "🔐 GPG key ID (optional): " gpg_key
    
    # Check if SSH key exists, offer to create
    if ! ssh_key_exists "$ssh_key"; then
        echo ""
        print_warning "SSH key not found at: $ssh_key"
        read -p "Would you like to create it now? (y/n): " create_key
        
        if [[ $create_key =~ ^[Yy]$ ]]; then
            echo "🔧 Creating SSH key..."
            if ssh_create_key "$ssh_key" "$email"; then
                print_success "SSH key created!"
                echo ""
                echo "📋 Public key (add this to $provider_name):"
                print_separator
                ssh_get_public_key "$ssh_key"
                print_separator
                echo ""
                read -p "Press Enter when you've added the key to $provider_name..."
            else
                print_error "Failed to create SSH key"
            fi
        fi
    fi
    
    # Add SSH config entry
    local ssh_alias=$(provider_ssh_alias "$account_name" "$provider" "$host")
    ssh_add_config_entry "$ssh_alias" "$host" "$ssh_key" "$account_name ($provider_name)"
    
    # Add to configuration
    if config_add_account "$account_name" "$email" "$ssh_key" "$username" "$host" "$cli_user" "$gpg_key" "$provider"; then
        print_success "Account '$account_name' added successfully!"
        echo ""
        echo "📋 Summary:"
        echo "  $provider_emoji_str Provider: $provider_name"
        echo "  🌐 Host: $host"
        echo "  📧 Email: $email"
        echo "  🔑 SSH key: $ssh_key"
        echo "  🔗 SSH alias: $ssh_alias"
        echo ""
        print_tip "Use 'git-account $account_name' to switch to this account"
        print_tip "Clone repos with: git clone git@${ssh_alias}:owner/repo.git"
    else
        print_error "Failed to add account"
        return 1
    fi
}

# =============================================================================
# ACCOUNT EDITING
# =============================================================================

# Edit an existing account
# Usage: account_edit "account_name"
account_edit() {
    local account_name="$1"
    
    if [ -z "$account_name" ]; then
        print_error "Account name is required"
        return 1
    fi
    
    if ! config_account_exists "$account_name"; then
        print_error "Account '$account_name' not found"
        return 1
    fi
    
    print_header "Editing account: $account_name"
    echo ""
    
    # Get current values
    local current_email=$(config_get "$account_name" "email")
    local current_username=$(config_get "$account_name" "username")
    local current_ssh_key=$(config_get "$account_name" "ssh_key")
    local current_gh_host=$(config_get "$account_name" "gh_host")
    local current_gh_user=$(config_get "$account_name" "gh_user")
    local current_gpg_key=$(config_get "$account_name" "gpg_key")
    
    # Prompt for new values
    read -p "📧 Email [$current_email]: " email
    read -p "👤 Git username [$current_username]: " username
    read -p "🔑 SSH key path [$current_ssh_key]: " ssh_key
    read -p "🌐 GitHub hostname [$current_gh_host]: " gh_host
    read -p "🐙 GitHub username [$current_gh_user]: " gh_user
    read -p "🔐 GPG key ID [$current_gpg_key]: " gpg_key
    
    # Use current if empty
    [ -z "$email" ] && email="$current_email"
    [ -z "$username" ] && username="$current_username"
    [ -z "$ssh_key" ] && ssh_key="$current_ssh_key"
    [ -z "$gh_host" ] && gh_host="$current_gh_host"
    [ -z "$gh_user" ] && gh_user="$current_gh_user"
    [ -z "$gpg_key" ] && gpg_key="$current_gpg_key"
    
    # Remove and re-add (simpler than updating individual fields)
    config_remove_account "$account_name"
    config_add_account "$account_name" "$email" "$ssh_key" "$username" "$gh_host" "$gh_user" "$gpg_key"
    
    print_success "Account '$account_name' updated!"
}

# =============================================================================
# ACCOUNT REMOVAL
# =============================================================================

# Remove an account
# Usage: account_remove "account_name"
account_remove() {
    local account_name="$1"
    
    if [ -z "$account_name" ]; then
        print_error "Account name is required"
        return 1
    fi
    
    if ! config_account_exists "$account_name"; then
        print_error "Account '$account_name' not found"
        return 1
    fi
    
    echo "Are you sure you want to remove account '$account_name'? (y/N)"
    read -r confirm
    
    if [[ ! $confirm =~ ^[Yy]$ ]]; then
        echo "Operation cancelled"
        return 0
    fi
    
    config_remove_account "$account_name"
    print_success "Account '$account_name' removed"
}

# =============================================================================
# ACCOUNT TESTING
# =============================================================================

# Test SSH connection for an account
# Usage: account_test "account_name"
account_test() {
    local account_name="$1"
    
    if [ -z "$account_name" ]; then
        print_error "Account name is required"
        return 1
    fi
    
    if ! config_account_exists "$account_name"; then
        print_error "Account '$account_name' not found"
        return 1
    fi
    
    local ssh_key=$(config_get "$account_name" "ssh_key")
    local gh_user=$(config_get "$account_name" "gh_user")
    
    print_header "Testing connection for: $account_name"
    echo "Expected GitHub username: $gh_user"
    echo "Using SSH key: $ssh_key"
    echo ""
    echo "SSH Connection result:"
    
    local result=$(ssh_test_connection "$ssh_key")
    echo "$result"
    echo ""
    
    if [ "$result" = "$gh_user" ]; then
        print_success "SSH connection successful and username matches!"
    elif [ "$result" != "Connection failed" ]; then
        print_warning "SSH works but username mismatch"
        echo "  Expected: $gh_user"
        echo "  Actual: $result"
        print_tip "Add the SSH key to the correct GitHub account"
    else
        print_error "SSH connection failed"
    fi
}

# =============================================================================
# VALIDATION FUNCTIONS
# =============================================================================

# Validate account name format
# Usage: account_validate_name "name"
# Returns: 0 if valid, 1 if invalid
account_validate_name() {
    local name="$1"
    
    # Must not be empty
    if [ -z "$name" ]; then
        return 1
    fi
    
    # Must match pattern: alphanumeric, hyphen, underscore
    if [[ ! "$name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        return 1
    fi
    
    return 0
}

# Check if account exists (alias)
account_exists() {
    config_account_exists "$@"
}

# =============================================================================
# ACCOUNT INFO GETTERS
# =============================================================================

# Get account email
account_get_email() {
    config_get "$1" "email"
}

# Get account SSH key
account_get_ssh_key() {
    config_get "$1" "ssh_key"
}

# Get account username
account_get_username() {
    config_get "$1" "username"
}

# Get account GPG key
account_get_gpg_key() {
    config_get "$1" "gpg_key"
}

# Get account GitHub user
account_get_gh_user() {
    config_get "$1" "gh_user"
}

# Get account GitHub host
account_get_gh_host() {
    config_get "$1" "gh_host"
}

# =============================================================================
# ACCOUNT LIST HELPERS
# =============================================================================

# List accounts with emails
account_list_with_emails() {
    local accounts=$(config_list_accounts)
    
    if [ -z "$accounts" ]; then
        return 0
    fi
    
    while IFS= read -r account; do
        local email=$(config_get "$account" "email")
        echo "$account ($email)"
    done <<< "$accounts"
}

# Count accounts
account_count() {
    local accounts=$(config_list_accounts)
    
    if [ -z "$accounts" ]; then
        echo "0"
        return
    fi
    
    echo "$accounts" | wc -l | tr -d ' '
}

