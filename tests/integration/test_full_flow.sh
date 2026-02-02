#!/bin/bash
# =============================================================================
# 🧪 test_full_flow.sh - Integration Tests
# =============================================================================
#
# Tests the complete flow of switching between accounts
# Uses isolated environment to avoid affecting real configuration
#
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# =============================================================================
# SETUP
# =============================================================================

# Create isolated test environment
setup_integration_test() {
    test_setup
    
    # Create mock SSH keys
    mkdir -p "$_TEST_TEMP_DIR/.ssh"
    touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal"
    touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal.pub"
    touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_work"
    touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_work.pub"
    chmod 600 "$_TEST_TEMP_DIR/.ssh/"*
    
    # Create test git repo
    mkdir -p "$_TEST_TEMP_DIR/test-repo"
    cd "$_TEST_TEMP_DIR/test-repo"
    git init -q
    git config user.name "Test User"
    git config user.email "test@example.com"
    
    # Create config
    create_test_config
    
    # Save original HOME
    _ORIGINAL_HOME="$HOME"
    export HOME="$_TEST_TEMP_DIR"
}

teardown_integration_test() {
    export HOME="$_ORIGINAL_HOME"
    cd "$PROJECT_ROOT"
    test_teardown
}

# =============================================================================
# TESTS
# =============================================================================

test_start "Integration Tests - Full Flow"

# -----------------------------------------------------------------------------
# Account Configuration Flow
# -----------------------------------------------------------------------------

it "should have valid test configuration"
setup_integration_test
assert_file_exists "$CONFIG_FILE"
result=$(cat "$CONFIG_FILE")
assert_contains "$result" "[personal]"
assert_contains "$result" "[work]"
teardown_integration_test

# -----------------------------------------------------------------------------
# List Accounts Flow
# -----------------------------------------------------------------------------

it "should list configured accounts"
setup_integration_test

# Source all libs - config.sh will use the CONFIG_DIR/CONFIG_FILE we set in test_setup
source "$PROJECT_ROOT/lib/accounts.sh"

result=$(account_list)
assert_contains "$result" "personal"
assert_contains "$result" "work"
teardown_integration_test

# -----------------------------------------------------------------------------
# Account Info Retrieval
# -----------------------------------------------------------------------------

it "should retrieve complete account info"
setup_integration_test

source "$PROJECT_ROOT/lib/accounts.sh"

email=$(account_get_email "personal")
ssh_key=$(account_get_ssh_key "personal")
username=$(account_get_username "personal")

assert_equals "personal@example.com" "$email"
assert_contains "$ssh_key" "personal"
assert_equals "PersonalUser" "$username"
teardown_integration_test

# -----------------------------------------------------------------------------
# Git Configuration Updates
# -----------------------------------------------------------------------------

it "should build correct SSH command"
setup_integration_test

source "$PROJECT_ROOT/lib/git.sh"

ssh_cmd=$(git_build_ssh_command "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal")
assert_contains "$ssh_cmd" "ssh"
assert_contains "$ssh_cmd" "id_ed25519_personal"
teardown_integration_test

# -----------------------------------------------------------------------------
# Multiple Account Scenario
# -----------------------------------------------------------------------------

it "should handle switching between multiple accounts"
setup_integration_test

source "$PROJECT_ROOT/lib/accounts.sh"

# Verify both accounts exist
account_exists "personal"
assert_equals "0" "$?" "Personal account should exist"

account_exists "work"  
assert_equals "0" "$?" "Work account should exist"

# Verify they have different configs
personal_email=$(account_get_email "personal")
work_email=$(account_get_email "work")

assert_not_equals "$personal_email" "$work_email" "Accounts should have different emails"
teardown_integration_test

# -----------------------------------------------------------------------------
# Config Persistence
# -----------------------------------------------------------------------------

it "should persist configuration changes"
setup_integration_test

source "$PROJECT_ROOT/lib/colors.sh"
source "$PROJECT_ROOT/lib/config.sh"

# Add a new value
config_set_value "personal" "test_key" "test_value"

# Read it back (simulating new session by re-reading file)
result=$(config_get_value "personal" "test_key")
assert_equals "test_value" "$result" "Value should persist"
teardown_integration_test

# -----------------------------------------------------------------------------
# SSH Key Detection
# -----------------------------------------------------------------------------

it "should detect mock SSH keys"
setup_integration_test

source "$PROJECT_ROOT/lib/ssh.sh"

# Check key exists
ssh_key_exists "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal"
assert_equals "0" "$?" "Should find personal SSH key"

ssh_key_exists "$_TEST_TEMP_DIR/.ssh/id_ed25519_work"
assert_equals "0" "$?" "Should find work SSH key"
teardown_integration_test

# -----------------------------------------------------------------------------
# Error Handling
# -----------------------------------------------------------------------------

it "should handle missing account gracefully"
setup_integration_test

source "$PROJECT_ROOT/lib/accounts.sh"

account_exists "nonexistent_account_12345"
assert_not_equals "0" "$?" "Should return error for missing account"
teardown_integration_test

it "should handle missing SSH key gracefully"
setup_integration_test

source "$PROJECT_ROOT/lib/ssh.sh"

ssh_key_exists "/nonexistent/path/to/key"
assert_not_equals "0" "$?" "Should return error for missing key"
teardown_integration_test

# =============================================================================
# SUMMARY
# =============================================================================

test_end
