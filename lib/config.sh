#!/bin/bash
# =============================================================================
# ⚙️ config.sh - Configuration Management
# =============================================================================
#
# Description:
#   Functions for reading and writing account configuration.
#   Handles the INI-style accounts.conf file.
#
# Configuration File Format:
#   [account_name]
#   provider=github|gitlab|bitbucket|gitea|azure|custom
#   host=github.com  (or gitlab.mycompany.com for self-hosted)
#   email=user@example.com
#   ssh_key=~/.ssh/id_ed25519_account
#   username=GitUsername
#   cli_user=CLIUsername  (for gh/glab CLI tools)
#   gpg_key=GPG_KEY_ID
#
# Legacy Format (still supported, assumes GitHub):
#   [account_name]
#   email=user@example.com
#   ssh_key=~/.ssh/id_ed25519_account
#   username=GitUsername
#   gh_host=github.com
#   gh_user=GitHubUsername
#   gpg_key=GPG_KEY_ID
#
# =============================================================================

# Include guard
[[ -n "${_CONFIG_SH_LOADED:-}" ]] && return 0
_CONFIG_SH_LOADED=1

# =============================================================================
# CONSTANTS
# =============================================================================

# Allow overriding via environment variables (useful for testing)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/git-account-manager}"
CONFIG_FILE="${CONFIG_FILE:-$CONFIG_DIR/accounts.conf}"

# =============================================================================
# INITIALIZATION
# =============================================================================

# Ensure config directory exists
# Usage: init_config
init_config() {
    if [ ! -d "$CONFIG_DIR" ]; then
        mkdir -p "$CONFIG_DIR"
    fi
    
    if [ ! -f "$CONFIG_FILE" ]; then
        touch "$CONFIG_FILE"
    fi
}

# =============================================================================
# READ OPERATIONS
# =============================================================================

# Get a configuration value for a specific account
# Usage: config_get "account_name" "key"
# Returns: value or empty string if not found
config_get() {
    local account="$1"
    local key="$2"
    
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    
    awk -v account="[$account]" -v key="$key" '
        $0 == account { in_section = 1; next }
        /^\[.*\]/ { in_section = 0; next }
        in_section && $0 ~ "^" key "=" {
            sub("^" key "=", "")
            print $0
            exit
        }
    ' "$CONFIG_FILE"
}

# List all configured account names
# Usage: config_list_accounts
# Returns: account names (one per line)
config_list_accounts() {
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    
    grep '^\[.*\]$' "$CONFIG_FILE" | sed 's/\[\(.*\)\]/\1/'
}

# Check if an account exists in configuration
# Usage: config_account_exists "account_name"
# Returns: 0 if exists, 1 if not
config_account_exists() {
    local account="$1"
    config_list_accounts | grep -q "^$account$"
}

# Get all values for a specific account
# Usage: config_get_account "account_name"
# Returns: all key=value pairs for the account
config_get_account() {
    local account="$1"
    
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    
    awk -v account="[$account]" '
        $0 == account { in_section = 1; next }
        /^\[.*\]/ { in_section = 0 }
        in_section && /=/ { print }
    ' "$CONFIG_FILE"
}

# =============================================================================
# WRITE OPERATIONS
# =============================================================================

# Add a new account to configuration
# Usage: config_add_account "name" "email" "ssh_key" "username" "host" "cli_user" "gpg_key" "provider"
config_add_account() {
    local name="$1"
    local email="$2"
    local ssh_key="$3"
    local username="$4"
    local host="${5:-github.com}"
    local cli_user="$6"
    local gpg_key="${7:-}"
    local provider="${8:-github}"
    
    init_config
    
    # Check if account already exists
    if config_account_exists "$name"; then
        return 1
    fi
    
    # Append account to config file
    {
        echo ""
        echo "[$name]"
        echo "provider=$provider"
        echo "host=$host"
        echo "email=$email"
        echo "ssh_key=$ssh_key"
        echo "username=$username"
        echo "cli_user=$cli_user"
        echo "gpg_key=$gpg_key"
    } >> "$CONFIG_FILE"
}

# Remove an account from configuration
# Usage: config_remove_account "account_name"
config_remove_account() {
    local account="$1"
    
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    
    awk -v account="[$account]" '
        $0 == account { skip=1; next }
        /^\[.*\]/ { skip=0 }
        !skip
    ' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
}

# Update a specific key for an account
# Usage: config_set "account_name" "key" "value"
config_set() {
    local account="$1"
    local key="$2"
    local value="$3"
    
    if [ ! -f "$CONFIG_FILE" ]; then
        return 1
    fi
    
    # This is a simplified version - for complex updates, 
    # consider removing and re-adding the account
    local temp_file="$CONFIG_FILE.tmp"
    local in_section=0
    local key_found=0
    
    while IFS= read -r line; do
        if [[ "$line" == "[$account]" ]]; then
            in_section=1
            echo "$line"
        elif [[ "$line" =~ ^\[.*\]$ ]]; then
            # New section started, add key if not found
            if [ $in_section -eq 1 ] && [ $key_found -eq 0 ]; then
                echo "$key=$value"
            fi
            in_section=0
            key_found=0
            echo "$line"
        elif [ $in_section -eq 1 ] && [[ "$line" == "$key="* ]]; then
            echo "$key=$value"
            key_found=1
        else
            echo "$line"
        fi
    done < "$CONFIG_FILE" > "$temp_file"
    
    # Handle case where key wasn't found and we're still in section at EOF
    if [ $in_section -eq 1 ] && [ $key_found -eq 0 ]; then
        echo "$key=$value" >> "$temp_file"
    fi
    
    mv "$temp_file" "$CONFIG_FILE"
}

# =============================================================================
# ALIASES (for backward compatibility and cleaner API)
# =============================================================================

# Alias for config_get
config_get_value() {
    config_get "$@"
}

# Alias for config_set
config_set_value() {
    config_set "$@"
}

# =============================================================================
# PROVIDER-AWARE FUNCTIONS
# =============================================================================

# Get the provider for an account (defaults to "github" for legacy accounts)
# Usage: config_get_provider "account_name"
# Returns: provider name
config_get_provider() {
    local account="$1"
    local provider=$(config_get "$account" "provider")
    
    # If no provider set, check for legacy gh_host field
    if [ -z "$provider" ]; then
        local gh_host=$(config_get "$account" "gh_host")
        if [ -n "$gh_host" ]; then
            # Legacy account, assume github
            provider="github"
        fi
    fi
    
    echo "${provider:-github}"
}

# Get the host for an account (handles legacy gh_host field)
# Usage: config_get_host "account_name"
# Returns: hostname
config_get_host() {
    local account="$1"
    local host=$(config_get "$account" "host")
    
    # If no host set, check for legacy gh_host field
    if [ -z "$host" ]; then
        host=$(config_get "$account" "gh_host")
    fi
    
    echo "${host:-github.com}"
}

# Get CLI user for an account (handles legacy gh_user field)
# Usage: config_get_cli_user "account_name"
# Returns: CLI username
config_get_cli_user() {
    local account="$1"
    local cli_user=$(config_get "$account" "cli_user")
    
    # If no cli_user set, check for legacy gh_user field
    if [ -z "$cli_user" ]; then
        cli_user=$(config_get "$account" "gh_user")
    fi
    
    echo "$cli_user"
}

# List accounts filtered by provider
# Usage: config_list_accounts_by_provider "provider_name"
# Returns: account names (one per line)
config_list_accounts_by_provider() {
    local filter_provider="$1"
    
    for account in $(config_list_accounts); do
        local provider=$(config_get_provider "$account")
        if [ "$provider" = "$filter_provider" ]; then
            echo "$account"
        fi
    done
}

# Get all unique providers in use
# Usage: config_list_providers
# Returns: provider names (one per line)
config_list_providers() {
    local providers=()
    
    for account in $(config_list_accounts); do
        local provider=$(config_get_provider "$account")
        # Add if not already in array
        if [[ ! " ${providers[*]} " =~ " ${provider} " ]]; then
            providers+=("$provider")
        fi
    done
    
    printf '%s\n' "${providers[@]}"
}
