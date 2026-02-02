#!/bin/bash
# =============================================================================
# 🔐 gpg.sh - GPG Key Management
# =============================================================================
#
# Description:
#   Functions for managing GPG keys - listing, creation, export, and
#   configuration for signed Git commits.
#
# Features:
#   - List existing GPG keys
#   - Create new GPG keys with wizard
#   - Export public keys for GitHub
#   - Configure Git for commit signing
#
# =============================================================================

# Include guard
[[ -n "${_GPG_SH_LOADED:-}" ]] && return 0
_GPG_SH_LOADED=1

# =============================================================================
# GPG AVAILABILITY
# =============================================================================

# Check if GPG is installed
# Usage: gpg_is_available
# Returns: 0 if available, 1 if not
gpg_is_available() {
    command -v gpg > /dev/null 2>&1
}

# =============================================================================
# GPG KEY LISTING
# =============================================================================

# List all secret GPG keys with their details
# Usage: gpg_list_keys
# Output: Key ID and user info for each key
gpg_list_keys() {
    if ! gpg_is_available; then
        echo "GPG is not installed"
        return 1
    fi
    
    gpg --list-secret-keys --keyid-format LONG 2>/dev/null
}

# Get key IDs only
# Usage: gpg_get_key_ids
# Returns: list of key IDs (one per line)
gpg_get_key_ids() {
    if ! gpg_is_available; then
        return 1
    fi
    
    gpg --list-secret-keys --keyid-format LONG 2>/dev/null | \
        grep "^sec" | \
        sed 's/.*\/\([A-F0-9]\{16\}\).*/\1/'
}

# Get user info for a specific key
# Usage: gpg_get_key_user "KEY_ID"
# Returns: user name and email
gpg_get_key_user() {
    local key_id="$1"
    
    gpg --list-secret-keys --keyid-format LONG "$key_id" 2>/dev/null | \
        grep "^uid" | \
        sed 's/uid[[:space:]]*\[.*\][[:space:]]*//'
}

# Check if a GPG key exists
# Usage: gpg_key_exists "KEY_ID"
# Returns: 0 if exists, 1 if not
gpg_key_exists() {
    local key_id="$1"
    gpg --list-secret-keys "$key_id" > /dev/null 2>&1
}

# Find GPG keys by email
# Usage: gpg_find_by_email "email@example.com"
# Returns: matching key IDs
gpg_find_by_email() {
    local email="$1"
    
    gpg --list-secret-keys --keyid-format LONG 2>/dev/null | \
        grep -B 2 "$email" | \
        grep "^sec" | \
        sed 's/.*\/\([A-F0-9]\{16\}\).*/\1/'
}

# =============================================================================
# GPG KEY CREATION
# =============================================================================

# Interactive GPG key creation wizard
# Usage: gpg_create_key_interactive
# Returns: new key ID on success
gpg_create_key_interactive() {
    if ! gpg_is_available; then
        echo "GPG is not installed. Please install GPG first."
        return 1
    fi
    
    echo "Creating a new GPG key for signing commits..."
    echo ""
    
    # Get user name
    read -rp "Enter your full name: " name
    if [ -z "$name" ]; then
        echo "Error: Name cannot be empty"
        return 1
    fi
    
    # Get email
    read -rp "Enter your email address: " email
    if [ -z "$email" ]; then
        echo "Error: Email cannot be empty"
        return 1
    fi
    
    # Choose key type
    echo ""
    echo "Select key type:"
    echo "  1) Ed25519 (recommended - modern and secure)"
    echo "  2) RSA 4096 (compatible with older systems)"
    read -rp "Choice [1]: " key_choice
    
    local key_type="ed25519"
    case "$key_choice" in
        2) key_type="rsa4096" ;;
        *) key_type="ed25519" ;;
    esac
    
    echo ""
    echo "Creating $key_type key for: $name <$email>"
    echo "You will be prompted for a passphrase..."
    echo ""
    
    local new_key
    new_key=$(gpg_create_key "$name" "$email" "$key_type")
    
    if [ $? -eq 0 ] && [ -n "$new_key" ]; then
        echo ""
        echo "✅ GPG key created successfully!"
        echo "   Key ID: $new_key"
        echo ""
        echo "To export your public key for GitHub, run:"
        echo "   git-account export-gpg $new_key"
        return 0
    else
        echo "❌ Failed to create GPG key"
        return 1
    fi
}

# Create a new GPG key (non-interactive)
# Usage: gpg_create_key "Full Name" "email@example.com" ["ed25519"|"rsa4096"]
# Returns: new key ID on success
gpg_create_key() {
    local name="$1"
    local email="$2"
    local key_type="${3:-ed25519}"
    
    if ! gpg_is_available; then
        echo "GPG is not installed"
        return 1
    fi
    
    local batch_file="/tmp/gpg-batch-$$"
    
    case "$key_type" in
        ed25519)
            cat > "$batch_file" << EOF
%echo Generating Ed25519 GPG key
Key-Type: EDDSA
Key-Curve: Ed25519
Subkey-Type: ECDH
Subkey-Curve: Curve25519
Name-Real: $name
Name-Email: $email
Expire-Date: 2y
%ask-passphrase
%commit
%echo Done
EOF
            ;;
        rsa4096)
            cat > "$batch_file" << EOF
%echo Generating RSA 4096-bit GPG key
Key-Type: RSA
Key-Length: 4096
Subkey-Type: RSA
Subkey-Length: 4096
Name-Real: $name
Name-Email: $email
Expire-Date: 2y
%ask-passphrase
%commit
%echo Done
EOF
            ;;
        *)
            echo "Unknown key type: $key_type"
            return 1
            ;;
    esac
    
    if gpg --batch --generate-key "$batch_file"; then
        rm -f "$batch_file"
        
        # Get the new key ID
        local new_key=$(gpg_find_by_email "$email" | tail -1)
        echo "$new_key"
        return 0
    else
        rm -f "$batch_file"
        return 1
    fi
}

# =============================================================================
# GPG KEY EXPORT
# =============================================================================

# Export public key in ASCII armor format (for GitHub)
# Usage: gpg_export_public_key "KEY_ID"
# Returns: ASCII armored public key
gpg_export_public_key() {
    local key_id="$1"
    
    if ! gpg_key_exists "$key_id"; then
        echo "Key not found: $key_id"
        return 1
    fi
    
    gpg --armor --export "$key_id"
}

# =============================================================================
# GIT CONFIGURATION
# =============================================================================

# Configure Git to use a specific GPG key for signing
# Usage: gpg_configure_git "KEY_ID" [--global]
gpg_configure_git() {
    local key_id="$1"
    local global_flag="${2:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global user.signingkey "$key_id"
        git config --global commit.gpgsign true
    else
        git config user.signingkey "$key_id"
        git config commit.gpgsign true
    fi
}

# Disable GPG signing
# Usage: gpg_disable_signing [--global]
gpg_disable_signing() {
    local global_flag="${1:-}"
    
    if [ "$global_flag" = "--global" ]; then
        git config --global --unset commit.gpgsign
    else
        git config --unset commit.gpgsign
    fi
}
