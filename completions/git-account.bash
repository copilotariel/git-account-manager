#!/bin/bash
# =============================================================================
# 🔤 git-account Bash Completion
# =============================================================================
#
# Installation:
#   Add to ~/.bashrc:
#     source /path/to/git-account.bash
#
#   Or copy to:
#     /etc/bash_completion.d/git-account
#
# =============================================================================

_git_account_get_accounts() {
    local config_file="${HOME}/.config/git-account-manager/accounts.conf"
    if [[ -f "$config_file" ]]; then
        grep '^\[' "$config_file" | tr -d '[]'
    fi
}

_git_account_get_providers() {
    echo "github gitlab bitbucket gitea azure custom"
}

_git_account() {
    local cur prev words cword
    _init_completion || return

    # Main commands
    local commands="add edit remove list test providers help list-gpg create-gpg export-gpg --version"
    
    # Commands that need account name completion
    local account_commands="edit remove test"
    
    # Commands that can take provider as second argument
    local provider_commands="add list"

    case $cword in
        1)
            # First argument: command or account name
            local accounts=$(_git_account_get_accounts)
            COMPREPLY=($(compgen -W "$commands $accounts" -- "$cur"))
            ;;
        2)
            # Second argument depends on first command
            case $prev in
                add)
                    # Add command: first arg is account name (no completion)
                    # But if user wants, show providers as hint
                    COMPREPLY=()
                    ;;
                edit|remove|test)
                    # These commands need account name
                    local accounts=$(_git_account_get_accounts)
                    COMPREPLY=($(compgen -W "$accounts" -- "$cur"))
                    ;;
                list)
                    # List can have -p flag
                    COMPREPLY=($(compgen -W "-p --provider" -- "$cur"))
                    ;;
                export-gpg)
                    # GPG key IDs - try to get from gpg
                    if command -v gpg &>/dev/null; then
                        local keys=$(gpg --list-secret-keys --keyid-format SHORT 2>/dev/null | grep -oP '(?<=sec\s{3}[a-z0-9]+/)[A-F0-9]+')
                        COMPREPLY=($(compgen -W "$keys" -- "$cur"))
                    fi
                    ;;
                *)
                    # If first arg was an account name, no more completion
                    COMPREPLY=()
                    ;;
            esac
            ;;
        3)
            # Third argument
            case ${words[1]} in
                add)
                    # add <name> <provider>
                    local providers=$(_git_account_get_providers)
                    COMPREPLY=($(compgen -W "$providers" -- "$cur"))
                    ;;
                list)
                    # list -p <provider>
                    if [[ "${words[2]}" == "-p" || "${words[2]}" == "--provider" ]]; then
                        local providers=$(_git_account_get_providers)
                        COMPREPLY=($(compgen -W "$providers" -- "$cur"))
                    fi
                    ;;
                *)
                    COMPREPLY=()
                    ;;
            esac
            ;;
        *)
            COMPREPLY=()
            ;;
    esac
}

# Register completion
complete -F _git_account git-account
