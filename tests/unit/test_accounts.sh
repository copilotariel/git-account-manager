#!/bin/bash
# =============================================================================
# 🧪 test_accounts.sh - Tests for lib/accounts.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source dependencies (accounts.sh sources its own dependencies)
# Reset include guards
unset _COLORS_SH_LOADED
unset _CONFIG_SH_LOADED
unset _SSH_SH_LOADED
unset _GPG_SH_LOADED
unset _GIT_SH_LOADED
unset _ACCOUNTS_SH_LOADED

# Set up isolated environment before sourcing
test_setup

# Source module under test
source "$PROJECT_ROOT/lib/accounts.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "Accounts Module"

# -----------------------------------------------------------------------------
# account_validate_name function
# -----------------------------------------------------------------------------

it "should accept valid account name"
account_validate_name "personal"
assert_equals "0" "$?" "Simple name should be valid"

it "should accept account name with hyphen"
account_validate_name "my-account"
assert_equals "0" "$?" "Name with hyphen should be valid"

it "should accept account name with underscore"
account_validate_name "my_account"
assert_equals "0" "$?" "Name with underscore should be valid"

it "should accept account name with numbers"
account_validate_name "account123"
assert_equals "0" "$?" "Name with numbers should be valid"

it "should reject empty account name"
account_validate_name ""
assert_not_equals "0" "$?" "Empty name should be invalid"

it "should reject account name with spaces"
account_validate_name "my account"
assert_not_equals "0" "$?" "Name with spaces should be invalid"

it "should reject account name with special chars"
account_validate_name "account@work"
assert_not_equals "0" "$?" "Name with @ should be invalid"

# -----------------------------------------------------------------------------
# account_get_info function
# -----------------------------------------------------------------------------

it "should get account email"
create_test_config
result=$(account_get_email "personal")
assert_equals "personal@example.com" "$result"

it "should get account ssh key"
create_test_config
result=$(account_get_ssh_key "work")
assert_equals "~/.ssh/id_ed25519_work" "$result"

it "should get account username"
create_test_config
result=$(account_get_username "personal")
assert_equals "PersonalUser" "$result"

it "should get account gpg key"
create_test_config
result=$(account_get_gpg_key "personal")
assert_equals "ABC123" "$result"

# -----------------------------------------------------------------------------
# account_exists function (from config)
# -----------------------------------------------------------------------------

it "should find existing account"
create_test_config
account_exists "personal"
assert_equals "0" "$?"

it "should not find non-existing account"
create_test_config
account_exists "nonexistent"
assert_not_equals "0" "$?"

# -----------------------------------------------------------------------------
# account_list function
# -----------------------------------------------------------------------------

it "should list all accounts"
create_test_config
result=$(account_list)
assert_contains "$result" "personal"
assert_contains "$result" "work"

it "should show email in account list"
create_test_config
result=$(account_list_with_emails)
assert_contains "$result" "personal@example.com"
assert_contains "$result" "work@company.com"

# -----------------------------------------------------------------------------
# account_count function
# -----------------------------------------------------------------------------

it "should count accounts correctly"
create_test_config
result=$(account_count)
assert_equals "2" "$result" "Should have 2 accounts"

it "should return 0 for empty config"
echo "" > "$CONFIG_FILE"
result=$(account_count)
assert_equals "0" "$result" "Should have 0 accounts"

# =============================================================================
# CLEANUP & SUMMARY
# =============================================================================

test_teardown
test_end
