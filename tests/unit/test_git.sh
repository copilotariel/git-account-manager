#!/bin/bash
# =============================================================================
# 🧪 test_git.sh - Tests for lib/git.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source dependencies
source "$PROJECT_ROOT/lib/colors.sh"

# Reset include guard
unset _GIT_SH_LOADED

# Source module under test
source "$PROJECT_ROOT/lib/git.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "Git Module"

# -----------------------------------------------------------------------------
# git_in_repo function
# -----------------------------------------------------------------------------

it "should return true when in a git repository"
# We're testing from within the project which is a git repo
cd "$PROJECT_ROOT"
git_in_repo
assert_equals "0" "$?" "Should be in a git repo"

it "should return false when not in a git repository"
test_setup
cd "$_TEST_TEMP_DIR"
git_in_repo
assert_not_equals "0" "$?" "Should not be in a git repo"
cd "$PROJECT_ROOT"
test_teardown

# -----------------------------------------------------------------------------
# git_get_current_user function
# -----------------------------------------------------------------------------

it "should get current git user name"
result=$(git_get_current_user)
# Should return something (we can't know the exact value)
assert_not_empty "$result" "Should return current git user"

# -----------------------------------------------------------------------------
# git_get_current_email function
# -----------------------------------------------------------------------------

it "should get current git email"
result=$(git_get_current_email)
assert_not_empty "$result" "Should return current git email"
assert_contains "$result" "@" "Email should contain @"

# -----------------------------------------------------------------------------
# git_config_get function
# -----------------------------------------------------------------------------

it "should get git config value"
result=$(git_config_get "user.name")
assert_not_empty "$result"

it "should return empty for non-existent config"
result=$(git_config_get "nonexistent.key.12345")
assert_empty "$result"

# -----------------------------------------------------------------------------
# git_build_ssh_command function
# -----------------------------------------------------------------------------

it "should build SSH command with key path"
result=$(git_build_ssh_command "/path/to/key")
assert_contains "$result" "ssh"
assert_contains "$result" "/path/to/key"
assert_contains "$result" "-i"

it "should include StrictHostKeyChecking option"
result=$(git_build_ssh_command "/path/to/key")
assert_contains "$result" "StrictHostKeyChecking"

# -----------------------------------------------------------------------------
# git_get_remote_url function
# -----------------------------------------------------------------------------

it "should get remote URL when in repo"
cd "$PROJECT_ROOT"
result=$(git_get_remote_url)
assert_not_empty "$result" "Should return remote URL"
assert_contains "$result" "github"

# -----------------------------------------------------------------------------
# git_is_github_repo function
# -----------------------------------------------------------------------------

it "should identify GitHub repository"
cd "$PROJECT_ROOT"
git_is_github_repo
assert_equals "0" "$?" "Should be a GitHub repo"

# =============================================================================
# SUMMARY
# =============================================================================

test_end
