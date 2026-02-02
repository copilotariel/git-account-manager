#!/bin/bash
# =============================================================================
# 🧪 test_providers.sh - Unit Tests for providers.sh
# =============================================================================

# Get the directory where this script is located
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"

# Source test utilities
source "$TEST_DIR/../framework/test_utils.sh"

# Source the module being tested
source "$PROJECT_ROOT/lib/providers.sh"

# =============================================================================
# TESTS
# =============================================================================

test_provider_list() {
    test_start "provider_list returns all providers"
    
    local providers=$(provider_list)
    
    assert_contains "$providers" "github" "Should include github"
    assert_contains "$providers" "gitlab" "Should include gitlab"
    assert_contains "$providers" "bitbucket" "Should include bitbucket"
    assert_contains "$providers" "gitea" "Should include gitea"
    assert_contains "$providers" "azure" "Should include azure"
    assert_contains "$providers" "custom" "Should include custom"
    
    test_end
}

test_provider_is_valid_github() {
    test_start "provider_is_valid returns true for github"
    
    provider_is_valid "github"
    assert_true $? "github should be valid"
    
    test_end
}

test_provider_is_valid_gitlab() {
    test_start "provider_is_valid returns true for gitlab"
    
    provider_is_valid "gitlab"
    assert_true $? "gitlab should be valid"
    
    test_end
}

test_provider_is_valid_invalid() {
    test_start "provider_is_valid returns false for invalid provider"
    
    provider_is_valid "invalid_provider"
    assert_false $? "invalid_provider should not be valid"
    
    test_end
}

test_provider_display_name_github() {
    test_start "provider_display_name returns 'GitHub' for github"
    
    local name=$(provider_display_name "github")
    assert_equals "$name" "GitHub" "Should return GitHub"
    
    test_end
}

test_provider_display_name_gitlab() {
    test_start "provider_display_name returns 'GitLab' for gitlab"
    
    local name=$(provider_display_name "gitlab")
    assert_equals "$name" "GitLab" "Should return GitLab"
    
    test_end
}

test_provider_display_name_bitbucket() {
    test_start "provider_display_name returns 'Bitbucket' for bitbucket"
    
    local name=$(provider_display_name "bitbucket")
    assert_equals "$name" "Bitbucket" "Should return Bitbucket"
    
    test_end
}

test_provider_emoji_github() {
    test_start "provider_emoji returns octopus for github"
    
    local emoji=$(provider_emoji "github")
    assert_equals "$emoji" "🐙" "Should return 🐙"
    
    test_end
}

test_provider_emoji_gitlab() {
    test_start "provider_emoji returns fox for gitlab"
    
    local emoji=$(provider_emoji "gitlab")
    assert_equals "$emoji" "🦊" "Should return 🦊"
    
    test_end
}

test_provider_default_host_github() {
    test_start "provider_default_host returns github.com for github"
    
    local host=$(provider_default_host "github")
    assert_equals "$host" "github.com" "Should return github.com"
    
    test_end
}

test_provider_default_host_gitlab() {
    test_start "provider_default_host returns gitlab.com for gitlab"
    
    local host=$(provider_default_host "gitlab")
    assert_equals "$host" "gitlab.com" "Should return gitlab.com"
    
    test_end
}

test_provider_default_host_gitea() {
    test_start "provider_default_host returns empty for gitea (self-hosted)"
    
    local host=$(provider_default_host "gitea")
    assert_equals "$host" "" "Should return empty for gitea"
    
    test_end
}

test_provider_ssh_user() {
    test_start "provider_ssh_user returns 'git' for all providers"
    
    assert_equals "$(provider_ssh_user github)" "git" "github ssh user"
    assert_equals "$(provider_ssh_user gitlab)" "git" "gitlab ssh user"
    assert_equals "$(provider_ssh_user bitbucket)" "git" "bitbucket ssh user"
    
    test_end
}

test_provider_ssh_alias() {
    test_start "provider_ssh_alias creates correct alias format"
    
    local alias=$(provider_ssh_alias "personal" "github" "")
    assert_equals "$alias" "github.com-personal" "Should format as host-account"
    
    test_end
}

test_provider_ssh_alias_custom_host() {
    test_start "provider_ssh_alias uses custom host when specified"
    
    local alias=$(provider_ssh_alias "work" "gitlab" "gitlab.mycompany.com")
    assert_equals "$alias" "gitlab.mycompany.com-work" "Should use custom host"
    
    test_end
}

test_provider_effective_host_default() {
    test_start "provider_effective_host returns default when no host specified"
    
    local host=$(provider_effective_host "github" "")
    assert_equals "$host" "github.com" "Should return default host"
    
    test_end
}

test_provider_effective_host_custom() {
    test_start "provider_effective_host returns custom host when specified"
    
    local host=$(provider_effective_host "gitlab" "gitlab.example.com")
    assert_equals "$host" "gitlab.example.com" "Should return custom host"
    
    test_end
}

test_provider_ssh_config() {
    test_start "provider_ssh_config generates valid SSH config block"
    
    local config=$(provider_ssh_config "personal" "github" "" "~/.ssh/id_github")
    
    assert_contains "$config" "Host github.com-personal" "Should have Host line"
    assert_contains "$config" "HostName github.com" "Should have HostName"
    assert_contains "$config" "User git" "Should have User git"
    assert_contains "$config" "IdentityFile" "Should have IdentityFile"
    assert_contains "$config" "IdentitiesOnly yes" "Should have IdentitiesOnly"
    
    test_end
}

test_provider_clone_url_github() {
    test_start "provider_clone_url formats GitHub URL correctly"
    
    local url=$(provider_clone_url "github" "" "personal" "owner" "repo")
    assert_equals "$url" "git@github.com-personal:owner/repo.git" "Should format correctly"
    
    test_end
}

test_provider_clone_url_gitlab() {
    test_start "provider_clone_url formats GitLab URL correctly"
    
    local url=$(provider_clone_url "gitlab" "gitlab.example.com" "work" "owner" "repo")
    assert_equals "$url" "git@gitlab.example.com-work:owner/repo.git" "Should format correctly"
    
    test_end
}

test_provider_parse_url_github() {
    test_start "provider_parse_url detects GitHub from URL"
    
    local result=$(provider_parse_url "git@github.com:owner/repo.git")
    local provider=$(echo "$result" | cut -d' ' -f1)
    
    assert_equals "$provider" "github" "Should detect github provider"
    
    test_end
}

test_provider_parse_url_gitlab() {
    test_start "provider_parse_url detects GitLab from URL"
    
    local result=$(provider_parse_url "git@gitlab.com:owner/repo.git")
    local provider=$(echo "$result" | cut -d' ' -f1)
    
    assert_equals "$provider" "gitlab" "Should detect gitlab provider"
    
    test_end
}

test_provider_parse_url_components() {
    test_start "provider_parse_url extracts all URL components"
    
    local result=$(provider_parse_url "git@github.com:myowner/myrepo.git")
    local host=$(echo "$result" | cut -d' ' -f2)
    local owner=$(echo "$result" | cut -d' ' -f3)
    local repo=$(echo "$result" | cut -d' ' -f4)
    
    assert_equals "$host" "github.com" "Should extract host"
    assert_equals "$owner" "myowner" "Should extract owner"
    assert_equals "$repo" "myrepo" "Should extract repo"
    
    test_end
}

test_provider_validate_host_with_default() {
    test_start "provider_validate_host passes for provider with default"
    
    provider_validate_host "github" ""
    assert_true $? "Should pass validation for github without host"
    
    test_end
}

test_provider_validate_host_gitea_without_host() {
    test_start "provider_validate_host fails for gitea without host"
    
    provider_validate_host "gitea" ""
    assert_false $? "Should fail for gitea without host"
    
    test_end
}

test_provider_validate_host_gitea_with_host() {
    test_start "provider_validate_host passes for gitea with host"
    
    provider_validate_host "gitea" "gitea.example.com"
    assert_true $? "Should pass for gitea with host"
    
    test_end
}

# =============================================================================
# RUN TESTS
# =============================================================================

run_tests() {
    echo "🧪 Running providers.sh tests..."
    echo ""
    
    test_provider_list
    test_provider_is_valid_github
    test_provider_is_valid_gitlab
    test_provider_is_valid_invalid
    test_provider_display_name_github
    test_provider_display_name_gitlab
    test_provider_display_name_bitbucket
    test_provider_emoji_github
    test_provider_emoji_gitlab
    test_provider_default_host_github
    test_provider_default_host_gitlab
    test_provider_default_host_gitea
    test_provider_ssh_user
    test_provider_ssh_alias
    test_provider_ssh_alias_custom_host
    test_provider_effective_host_default
    test_provider_effective_host_custom
    test_provider_ssh_config
    test_provider_clone_url_github
    test_provider_clone_url_gitlab
    test_provider_parse_url_github
    test_provider_parse_url_gitlab
    test_provider_parse_url_components
    test_provider_validate_host_with_default
    test_provider_validate_host_gitea_without_host
    test_provider_validate_host_gitea_with_host
}

run_tests
