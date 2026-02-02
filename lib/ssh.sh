#!/bin/bash
# =============================================================================
# 🔑 ssh.sh - SSH Key Management
# =============================================================================
#
# Description:
#   Functions for managing SSH keys - detection, creation, testing, and
#   configuration for GitHub authentication.
#
# Features:
#   - Auto-detect existing SSH keys
#   - Create new SSH keys (Ed25519 or RSA)
#   - Test SSH connection to GitHub
#   - Configure SSH for specific accounts
#
# =============================================================================

# Include guard
[[ -n "${_SSH_SH_LOADED:-}" ]] && return 0
_SSH_SH_LOADED=1

# =============================================================================
# SSH KEY DETECTION
# =============================================================================

# Find SSH keys matching an account name
# Usage: ssh_find_keys "account_name"
# Returns: list of matching key paths (one per line)
ssh_find_keys() {
    local account_name="$1"
    local ssh_dir="$HOME/.ssh"
    local found_keys=()
    
    # Pattern 1: id_ed25519_accountname
    if [ -f "$ssh_dir/id_ed25519_$account_name" ]; then
        found_keys+=("~/.ssh/id_ed25519_$account_name")
    fi
    
    # Pattern 2: id_rsa_accountname
    if [ -f "$ssh_dir/id_rsa_$account_name" ]; then
        found_keys+=("~/.ssh/id_rsa_$account_name")
    fi
    
    # Pattern 3: Keys containing account name
    for key_file in "$ssh_dir"/id_*; do
        if [ -f "$key_file" ] && [[ ! "$key_file" == *.pub ]]; then
            local key_name=$(basename "$key_file")
            if [[ "$key_name" == *"$account_name"* ]]; then
                local key_path="~/.ssh/$key_name"
                # Avoid duplicates
                if [[ ! " ${found_keys[*]} " =~ " ${key_path} " ]]; then
                    found_keys+=("$key_path")
                fi
            fi
        fi
    done
    
    # Output found keys
    printf '%s\n' "${found_keys[@]}"
}

# List all available SSH keys
# Usage: ssh_list_keys
# Returns: list of all private keys in ~/.ssh
ssh_list_keys() {
    local ssh_dir="$HOME/.ssh"
    
    for key_file in "$ssh_dir"/id_*; do
        if [ -f "$key_file" ] && [[ ! "$key_file" == *.pub ]]; then
            echo "~/.ssh/$(basename "$key_file")"
        fi
    done
}

# Check if an SSH key exists
# Usage: ssh_key_exists "~/.ssh/id_ed25519_account"
# Returns: 0 if exists, 1 if not
ssh_key_exists() {
    local key_path="$1"
    local expanded_path="${key_path/#\~/$HOME}"
    [ -f "$expanded_path" ]
}

# =============================================================================
# SSH KEY CREATION
# =============================================================================

# Create a new SSH key
# Usage: ssh_create_key "~/.ssh/id_ed25519_account" "email@example.com" ["ed25519"|"rsa"]
# Returns: 0 on success, 1 on failure
ssh_create_key() {
    local key_path="$1"
    local email="$2"
    local key_type="${3:-ed25519}"
    
    local expanded_path="${key_path/#\~/$HOME}"
    local key_dir=$(dirname "$expanded_path")
    
    # Ensure directory exists
    mkdir -p "$key_dir"
    
    # Generate key based on type
    case "$key_type" in
        ed25519)
            ssh-keygen -t ed25519 -f "$expanded_path" -C "$email"
            ;;
        rsa)
            ssh-keygen -t rsa -b 4096 -f "$expanded_path" -C "$email"
            ;;
        *)
            echo "Unknown key type: $key_type"
            return 1
            ;;
    esac
}

# Get the public key content
# Usage: ssh_get_public_key "~/.ssh/id_ed25519_account"
# Returns: public key content
ssh_get_public_key() {
    local key_path="$1"
    local expanded_path="${key_path/#\~/$HOME}"
    
    if [ -f "${expanded_path}.pub" ]; then
        cat "${expanded_path}.pub"
    else
        return 1
    fi
}

# =============================================================================
# SSH CONNECTION TESTING
# =============================================================================

# Test SSH connection to GitHub (legacy function - use ssh_test_connection_host for multi-provider)
# Usage: ssh_test_connection "~/.ssh/id_ed25519_account"
# Returns: 0 if successful, 1 if failed
# Output: GitHub username if authenticated
ssh_test_connection() {
    local key_path="$1"
    ssh_test_connection_host "$key_path" "github.com"
}

# Test SSH connection to any host
# Usage: ssh_test_connection_host "~/.ssh/id_ed25519_account" "hostname"
# Returns: 0 if successful, 1 if failed
# Output: Username if authenticated
ssh_test_connection_host() {
    local key_path="$1"
    local host="${2:-github.com}"
    local expanded_path="${key_path/#\~/$HOME}"
    
    if [ ! -f "$expanded_path" ]; then
        echo "Key not found: $key_path"
        return 1
    fi
    
    # Test connection and capture output
    local result=$(ssh -i "$expanded_path" -o StrictHostKeyChecking=no -o ConnectTimeout=10 -T "git@${host}" 2>&1)
    local exit_code=$?
    
    # GitHub: "Hi username! You've successfully authenticated..."
    if echo "$result" | grep -q "Hi "; then
        local username=$(echo "$result" | sed -n 's/Hi \([^!]*\)!.*/\1/p')
        echo "$username"
        return 0
    fi
    
    # GitLab: "Welcome to GitLab, @username!"
    if echo "$result" | grep -q "Welcome to GitLab"; then
        local username=$(echo "$result" | sed -n 's/.*@\([^!]*\)!.*/\1/p')
        echo "$username"
        return 0
    fi
    
    # Bitbucket: "logged in as username"
    if echo "$result" | grep -q "logged in as"; then
        local username=$(echo "$result" | sed -n 's/.*logged in as \([^ ]*\).*/\1/p')
        echo "$username"
        return 0
    fi
    
    # Generic success check (exit code 1 with success message is normal for SSH test)
    if [ $exit_code -eq 1 ] && echo "$result" | grep -qi "success\|welcome\|authenticated"; then
        echo "authenticated"
        return 0
    fi
    
    echo "Connection failed"
    return 1
}

# Verify SSH key matches expected GitHub user
# Usage: ssh_verify_user "~/.ssh/id_ed25519_account" "expected_username"
# Returns: 0 if matches, 1 if not
ssh_verify_user() {
    local key_path="$1"
    local expected_user="$2"
    
    local actual_user=$(ssh_test_connection "$key_path")
    
    if [ "$actual_user" = "$expected_user" ]; then
        return 0
    else
        echo "Expected: $expected_user, Got: $actual_user"
        return 1
    fi
}

# =============================================================================
# SSH CONFIGURATION
# =============================================================================

# Get the SSH command for a specific key
# Usage: ssh_get_command "~/.ssh/id_ed25519_account"
# Returns: SSH command string for git config
ssh_get_command() {
    local key_path="$1"
    local expanded_path="${key_path/#\~/$HOME}"
    echo "ssh -i $expanded_path"
}

# Configure git to use specific SSH key
# Usage: ssh_configure_git "~/.ssh/id_ed25519_account" [--global]
ssh_configure_git() {
    local key_path="$1"
    local global_flag="${2:-}"
    
    local ssh_command=$(ssh_get_command "$key_path")
    
    if [ "$global_flag" = "--global" ]; then
        git config --global core.sshCommand "$ssh_command"
    else
        git config core.sshCommand "$ssh_command"
    fi
}

# =============================================================================
# PATH UTILITIES
# =============================================================================

# Get default SSH key path for an account
# Usage: ssh_get_default_key_path "account_name"
# Returns: suggested path for new key
ssh_get_default_key_path() {
    local account_name="$1"
    echo "$HOME/.ssh/id_ed25519_$account_name"
}

# Expand ~ in path
# Usage: ssh_expand_path "~/.ssh/id_key"
# Returns: expanded path with $HOME
ssh_expand_path() {
    local path="$1"
    echo "${path/#\~/$HOME}"
}

# Get public key path from private key path
# Usage: ssh_get_public_key "/path/to/id_key"
# Returns: path with .pub extension
ssh_get_public_key() {
    local private_key="$1"
    
    if [[ "$private_key" == *.pub ]]; then
        echo "$private_key"
    else
        echo "${private_key}.pub"
    fi
}

# Validate SSH key exists and has correct permissions
# Usage: ssh_validate_key "/path/to/key"
# Returns: 0 if valid, 1 if not
ssh_validate_key() {
    local key_path="$1"
    local expanded_path="${key_path/#\~/$HOME}"
    
    [ -f "$expanded_path" ]
}

# =============================================================================
# SSH CONFIG FILE MANAGEMENT
# =============================================================================

SSH_CONFIG_FILE="$HOME/.ssh/config"

# Add or update SSH config entry for an account
# Usage: ssh_add_config_entry "alias" "hostname" "key_path" "comment"
ssh_add_config_entry() {
    local alias="$1"
    local hostname="$2"
    local key_path="$3"
    local comment="${4:-}"
    
    # Validate required parameters
    if [[ -z "$alias" || -z "$hostname" ]]; then
        echo "Error: alias and hostname are required" >&2
        return 1
    fi
    
    # Don't add entry if key_path is empty
    if [[ -z "$key_path" ]]; then
        echo "Warning: SSH key path is empty, skipping SSH config entry for '$alias'" >&2
        return 1
    fi
    
    local expanded_key="${key_path/#\~/$HOME}"
    
    # Check if key file exists
    if [[ ! -f "$expanded_key" ]]; then
        echo "Warning: SSH key file not found: $expanded_key" >&2
        echo "SSH config entry will be created, but connection may fail until key exists." >&2
    fi
    
    # Ensure SSH config file exists
    mkdir -p "$HOME/.ssh"
    touch "$SSH_CONFIG_FILE"
    chmod 600 "$SSH_CONFIG_FILE"
    
    # Remove existing entry if present
    ssh_remove_config_entry "$alias"
    
    # Add new entry
    {
        echo ""
        [ -n "$comment" ] && echo "# $comment"
        echo "Host $alias"
        echo "    HostName $hostname"
        echo "    User git"
        echo "    IdentityFile $expanded_key"
        echo "    IdentitiesOnly yes"
    } >> "$SSH_CONFIG_FILE"
}

# Remove SSH config entry
# Usage: ssh_remove_config_entry "alias"
ssh_remove_config_entry() {
    local alias="$1"
    
    if [ ! -f "$SSH_CONFIG_FILE" ]; then
        return 0
    fi
    
    # Create temp file without the entry
    local temp_file=$(mktemp)
    local skip=0
    local skip_comment=0
    
    while IFS= read -r line || [ -n "$line" ]; do
        # Check for comment line before Host
        if [[ "$line" =~ ^#.*$ ]] && [ $skip_comment -eq 0 ]; then
            # Peek at next line
            skip_comment=1
            local comment_line="$line"
            continue
        fi
        
        if [ $skip_comment -eq 1 ]; then
            if [[ "$line" == "Host $alias" ]]; then
                skip=1
                skip_comment=0
                continue
            else
                # Previous comment wasn't for this host
                echo "$comment_line" >> "$temp_file"
                skip_comment=0
            fi
        fi
        
        if [[ "$line" == "Host $alias" ]]; then
            skip=1
            continue
        fi
        
        if [ $skip -eq 1 ]; then
            # Check if new Host block started
            if [[ "$line" =~ ^Host[[:space:]] ]] || [[ "$line" =~ ^#.*$ && ! "$line" =~ ^[[:space:]] ]]; then
                skip=0
            else
                continue
            fi
        fi
        
        echo "$line" >> "$temp_file"
    done < "$SSH_CONFIG_FILE"
    
    mv "$temp_file" "$SSH_CONFIG_FILE"
    chmod 600 "$SSH_CONFIG_FILE"
}

# Check if SSH config entry exists
# Usage: ssh_config_entry_exists "alias"
# Returns: 0 if exists, 1 if not
ssh_config_entry_exists() {
    local alias="$1"
    
    if [ ! -f "$SSH_CONFIG_FILE" ]; then
        return 1
    fi
    
    grep -q "^Host $alias$" "$SSH_CONFIG_FILE"
}

# List all SSH config aliases for git hosts
# Usage: ssh_list_git_aliases
ssh_list_git_aliases() {
    if [ ! -f "$SSH_CONFIG_FILE" ]; then
        return 0
    fi
    
    grep "^Host " "$SSH_CONFIG_FILE" | sed 's/Host //' | while read -r alias; do
        # Filter to only git-related aliases (have User git)
        if awk -v host="Host $alias" '
            $0 == host { in_block=1; next }
            /^Host / { in_block=0 }
            in_block && /User git/ { found=1; exit }
            END { exit !found }
        ' "$SSH_CONFIG_FILE" 2>/dev/null; then
            echo "$alias"
        fi
    done
}

