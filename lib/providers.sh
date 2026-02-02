#!/bin/bash
# =============================================================================
# 🌐 providers.sh - Git Provider Management
# =============================================================================
#
# Description:
#   Functions for managing different Git hosting providers.
#   Supports GitHub, GitLab, Bitbucket, Gitea, Azure DevOps, and custom hosts.
#
# Supported Providers:
#   - github    : GitHub (github.com)
#   - gitlab    : GitLab (gitlab.com or self-hosted)
#   - bitbucket : Bitbucket (bitbucket.org)
#   - gitea     : Gitea/Forgejo (self-hosted)
#   - azure     : Azure DevOps (dev.azure.com)
#   - custom    : Any other Git hosting service
#
# =============================================================================

# Include guard
[[ -n "${_PROVIDERS_SH_LOADED:-}" ]] && return 0
_PROVIDERS_SH_LOADED=1

# =============================================================================
# PROVIDER DEFINITIONS
# =============================================================================

# Default hosts for each provider
declare -A PROVIDER_DEFAULT_HOSTS=(
    [github]="github.com"
    [gitlab]="gitlab.com"
    [bitbucket]="bitbucket.org"
    [gitea]=""  # Must be specified
    [azure]="dev.azure.com"
    [custom]="" # Must be specified
)

# SSH users for each provider
declare -A PROVIDER_SSH_USERS=(
    [github]="git"
    [gitlab]="git"
    [bitbucket]="git"
    [gitea]="git"
    [azure]="git"
    [custom]="git"
)

# Display names for providers
declare -A PROVIDER_DISPLAY_NAMES=(
    [github]="GitHub"
    [gitlab]="GitLab"
    [bitbucket]="Bitbucket"
    [gitea]="Gitea/Forgejo"
    [azure]="Azure DevOps"
    [custom]="Custom Host"
)

# Emojis for providers
declare -A PROVIDER_EMOJIS=(
    [github]="🐙"
    [gitlab]="🦊"
    [bitbucket]="🪣"
    [gitea]="🍵"
    [azure]="☁️"
    [custom]="🔧"
)

# =============================================================================
# PROVIDER VALIDATION
# =============================================================================

# List all supported providers
# Usage: provider_list
# Returns: List of provider names (one per line)
provider_list() {
    echo "github"
    echo "gitlab"
    echo "bitbucket"
    echo "gitea"
    echo "azure"
    echo "custom"
}

# Check if a provider is valid
# Usage: provider_is_valid "provider_name"
# Returns: 0 if valid, 1 if not
provider_is_valid() {
    local provider="$1"
    provider_list | grep -q "^${provider}$"
}

# Get the display name for a provider
# Usage: provider_display_name "provider_name"
# Returns: Human-readable provider name
provider_display_name() {
    local provider="$1"
    echo "${PROVIDER_DISPLAY_NAMES[$provider]:-$provider}"
}

# Get the emoji for a provider
# Usage: provider_emoji "provider_name"
# Returns: Provider emoji
provider_emoji() {
    local provider="$1"
    echo "${PROVIDER_EMOJIS[$provider]:-🔗}"
}

# =============================================================================
# HOST MANAGEMENT
# =============================================================================

# Get the default host for a provider
# Usage: provider_default_host "provider_name"
# Returns: Default hostname or empty for self-hosted
provider_default_host() {
    local provider="$1"
    echo "${PROVIDER_DEFAULT_HOSTS[$provider]:-}"
}

# Get the SSH user for a provider
# Usage: provider_ssh_user "provider_name"
# Returns: SSH username (usually "git")
provider_ssh_user() {
    local provider="$1"
    echo "${PROVIDER_SSH_USERS[$provider]:-git}"
}

# Validate host for a provider
# Usage: provider_validate_host "provider_name" "hostname"
# Returns: 0 if valid, 1 if not
provider_validate_host() {
    local provider="$1"
    local host="$2"
    
    # Check if host is required but missing
    if [ -z "$host" ]; then
        local default_host=$(provider_default_host "$provider")
        if [ -z "$default_host" ]; then
            # Provider requires explicit host
            return 1
        fi
    fi
    
    return 0
}

# Get effective host (with default fallback)
# Usage: provider_effective_host "provider_name" "hostname"
# Returns: The hostname to use
provider_effective_host() {
    local provider="$1"
    local host="$2"
    
    if [ -n "$host" ]; then
        echo "$host"
    else
        provider_default_host "$provider"
    fi
}

# =============================================================================
# SSH CONFIGURATION
# =============================================================================

# Generate SSH Host alias for an account
# Usage: provider_ssh_alias "account_name" "provider" "hostname"
# Returns: SSH host alias (e.g., "github.com-personal")
provider_ssh_alias() {
    local account_name="$1"
    local provider="$2"
    local host="$3"
    
    local effective_host=$(provider_effective_host "$provider" "$host")
    echo "${effective_host}-${account_name}"
}

# Generate SSH config block for an account
# Usage: provider_ssh_config "account_name" "provider" "hostname" "ssh_key_path"
# Returns: SSH config block (multi-line)
provider_ssh_config() {
    local account_name="$1"
    local provider="$2"
    local host="$3"
    local ssh_key="$4"
    
    local effective_host=$(provider_effective_host "$provider" "$host")
    local ssh_user=$(provider_ssh_user "$provider")
    local alias=$(provider_ssh_alias "$account_name" "$provider" "$host")
    
    # Expand ~ in key path
    local expanded_key="${ssh_key/#\~/$HOME}"
    
    cat << EOF
# ${account_name} ($(provider_display_name "$provider"))
Host ${alias}
    HostName ${effective_host}
    User ${ssh_user}
    IdentityFile ${expanded_key}
    IdentitiesOnly yes
EOF
}

# =============================================================================
# CONNECTION TESTING
# =============================================================================

# Test SSH connection to a provider
# Usage: provider_test_connection "provider" "hostname" "ssh_key_path"
# Returns: 0 if successful, 1 if failed
# Output: Authentication result message
provider_test_connection() {
    local provider="$1"
    local host="$2"
    local ssh_key="$3"
    
    local effective_host=$(provider_effective_host "$provider" "$host")
    local ssh_user=$(provider_ssh_user "$provider")
    local expanded_key="${ssh_key/#\~/$HOME}"
    
    if [ ! -f "$expanded_key" ]; then
        echo "Key not found: $ssh_key"
        return 1
    fi
    
    # Test connection
    local result=$(ssh -i "$expanded_key" -o StrictHostKeyChecking=no -o ConnectTimeout=10 \
        -T "${ssh_user}@${effective_host}" 2>&1)
    local exit_code=$?
    
    # Parse result based on provider
    case "$provider" in
        github)
            if echo "$result" | grep -q "successfully authenticated"; then
                local username=$(echo "$result" | grep -oP "Hi \K[^!]+")
                echo "Authenticated as: $username"
                return 0
            fi
            ;;
        gitlab)
            if echo "$result" | grep -q "Welcome to GitLab"; then
                local username=$(echo "$result" | grep -oP "Welcome to GitLab, @\K[^!]+")
                echo "Authenticated as: $username"
                return 0
            fi
            ;;
        bitbucket)
            if echo "$result" | grep -q "logged in as"; then
                echo "$result"
                return 0
            fi
            ;;
        gitea|custom)
            # Generic check - if we get a welcome message, it's successful
            if echo "$result" | grep -qi "welcome\|success\|authenticated\|Hi "; then
                echo "$result"
                return 0
            fi
            ;;
        azure)
            if echo "$result" | grep -q "remote:"; then
                echo "Connection successful"
                return 0
            fi
            ;;
    esac
    
    # Check for common success patterns
    if [ $exit_code -eq 1 ] && echo "$result" | grep -qi "successfully\|welcome\|Hi "; then
        echo "$result" | head -1
        return 0
    fi
    
    echo "Connection failed: $result"
    return 1
}

# =============================================================================
# CLONE URL FORMATTING
# =============================================================================

# Format a clone URL for a specific account
# Usage: provider_clone_url "provider" "hostname" "account_name" "owner" "repo"
# Returns: SSH clone URL using account's host alias
provider_clone_url() {
    local provider="$1"
    local host="$2"
    local account_name="$3"
    local owner="$4"
    local repo="$5"
    
    local alias=$(provider_ssh_alias "$account_name" "$provider" "$host")
    local ssh_user=$(provider_ssh_user "$provider")
    
    case "$provider" in
        azure)
            # Azure DevOps has different URL format
            echo "${ssh_user}@${alias}:v3/${owner}/${repo}/${repo}"
            ;;
        *)
            # Standard Git hosting format
            echo "${ssh_user}@${alias}:${owner}/${repo}.git"
            ;;
    esac
}

# Parse a clone URL to extract provider, host, owner, and repo
# Usage: provider_parse_url "git@github.com:owner/repo.git"
# Returns: "provider host owner repo" (space-separated)
provider_parse_url() {
    local url="$1"
    local provider="custom"
    local host=""
    local owner=""
    local repo=""
    
    # SSH format: git@host:owner/repo.git
    if [[ "$url" =~ ^git@([^:]+):([^/]+)/(.+)(\.git)?$ ]]; then
        host="${BASH_REMATCH[1]}"
        owner="${BASH_REMATCH[2]}"
        repo="${BASH_REMATCH[3]}"
        repo="${repo%.git}"
        
        # Detect provider from host
        case "$host" in
            github.com*) provider="github" ;;
            gitlab.com*|*gitlab*) provider="gitlab" ;;
            bitbucket.org*) provider="bitbucket" ;;
            dev.azure.com*|*azure*) provider="azure" ;;
            *gitea*|*forgejo*) provider="gitea" ;;
        esac
    # HTTPS format: https://host/owner/repo.git
    elif [[ "$url" =~ ^https?://([^/]+)/([^/]+)/(.+)(\.git)?$ ]]; then
        host="${BASH_REMATCH[1]}"
        owner="${BASH_REMATCH[2]}"
        repo="${BASH_REMATCH[3]}"
        repo="${repo%.git}"
        
        # Detect provider from host
        case "$host" in
            github.com*) provider="github" ;;
            gitlab.com*|*gitlab*) provider="gitlab" ;;
            bitbucket.org*) provider="bitbucket" ;;
            dev.azure.com*|*azure*) provider="azure" ;;
            *gitea*|*forgejo*) provider="gitea" ;;
        esac
    fi
    
    echo "$provider $host $owner $repo"
}

# =============================================================================
# PROVIDER INFORMATION
# =============================================================================

# Print information about a provider
# Usage: provider_info "provider_name"
provider_info() {
    local provider="$1"
    local emoji=$(provider_emoji "$provider")
    local name=$(provider_display_name "$provider")
    local default_host=$(provider_default_host "$provider")
    local ssh_user=$(provider_ssh_user "$provider")
    
    echo "$emoji $name"
    echo "   Default host: ${default_host:-'(must be specified)'}"
    echo "   SSH user: $ssh_user"
}

# Print all providers with their info
# Usage: provider_list_all
provider_list_all() {
    echo "Supported Git Providers:"
    echo ""
    for provider in $(provider_list); do
        provider_info "$provider"
        echo ""
    done
}
