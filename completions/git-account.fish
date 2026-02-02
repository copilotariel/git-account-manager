# =============================================================================
# 🔤 git-account Fish Completion
# =============================================================================
#
# Installation:
#   Copy to:
#     ~/.config/fish/completions/git-account.fish
#
# =============================================================================

function __git_account_accounts
    set -l config_file "$HOME/.config/git-account-manager/accounts.conf"
    if test -f "$config_file"
        grep '^\[' "$config_file" | tr -d '[]'
    end
end

function __git_account_providers
    echo -e "github\tGitHub (github.com)"
    echo -e "gitlab\tGitLab (gitlab.com)"
    echo -e "bitbucket\tBitbucket (bitbucket.org)"
    echo -e "gitea\tGitea/Forgejo (self-hosted)"
    echo -e "azure\tAzure DevOps"
    echo -e "custom\tCustom Git hosting"
end

function __git_account_needs_command
    set -l cmd (commandline -opc)
    test (count $cmd) -eq 1
end

function __git_account_using_command
    set -l cmd (commandline -opc)
    test (count $cmd) -gt 1; and test "$cmd[2]" = "$argv[1]"
end

function __git_account_needs_account
    set -l cmd (commandline -opc)
    if test (count $cmd) -eq 2
        switch $cmd[2]
            case edit remove test
                return 0
        end
    end
    return 1
end

# Main commands
complete -c git-account -f -n __git_account_needs_command -a add -d "Add a new account"
complete -c git-account -f -n __git_account_needs_command -a edit -d "Edit an existing account"
complete -c git-account -f -n __git_account_needs_command -a remove -d "Remove an account"
complete -c git-account -f -n __git_account_needs_command -a list -d "List all accounts"
complete -c git-account -f -n __git_account_needs_command -a test -d "Test SSH connection"
complete -c git-account -f -n __git_account_needs_command -a providers -d "List supported providers"
complete -c git-account -f -n __git_account_needs_command -a list-gpg -d "List GPG keys"
complete -c git-account -f -n __git_account_needs_command -a create-gpg -d "Create GPG key"
complete -c git-account -f -n __git_account_needs_command -a export-gpg -d "Export GPG key"
complete -c git-account -f -n __git_account_needs_command -a help -d "Show help"
complete -c git-account -f -n __git_account_needs_command -l version -d "Show version"

# Account names for switching (first argument)
complete -c git-account -f -n __git_account_needs_command -a "(__git_account_accounts)" -d "Switch to account"

# Account completion for edit, remove, test
complete -c git-account -f -n __git_account_needs_account -a "(__git_account_accounts)"

# Provider completion for add command (second argument)
complete -c git-account -f -n "__git_account_using_command add" -a "(__git_account_providers)"

# Provider filter for list command
complete -c git-account -f -n "__git_account_using_command list" -s p -l provider -d "Filter by provider"
complete -c git-account -f -n "__fish_seen_subcommand_from -p --provider" -a "(__git_account_providers)"
