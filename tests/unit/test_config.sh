#!/bin/bash
# =============================================================================
# 🧪 test_config.sh - Tests for lib/config.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source dependencies
source "$PROJECT_ROOT/lib/colors.sh"

# Reset include guard to allow re-sourcing
unset _CONFIG_SH_LOADED

# Source module under test
source "$PROJECT_ROOT/lib/config.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "Config Module"

# -----------------------------------------------------------------------------
# Configuration Constants
# -----------------------------------------------------------------------------

it "should define CONFIG_DIR"
assert_not_empty "$CONFIG_DIR" "CONFIG_DIR should be defined"

it "should define CONFIG_FILE"
assert_not_empty "$CONFIG_FILE" "CONFIG_FILE should be defined"

it "should use .config directory"
assert_contains "$CONFIG_DIR" ".config"

# -----------------------------------------------------------------------------
# init_config function
# -----------------------------------------------------------------------------

it "should create config directory with init_config"
test_setup
init_config
assert_dir_exists "$CONFIG_DIR" "Config directory should be created"
test_teardown

it "should create config file with init_config"
test_setup
init_config
assert_file_exists "$CONFIG_FILE" "Config file should be created"
test_teardown

# -----------------------------------------------------------------------------
# config_get_value function
# -----------------------------------------------------------------------------

it "should get email value from config"
test_setup
create_test_config
result=$(config_get_value "personal" "email")
assert_equals "personal@example.com" "$result"
test_teardown

it "should get ssh_key value from config"
test_setup
create_test_config
result=$(config_get_value "work" "ssh_key")
assert_equals "~/.ssh/id_ed25519_work" "$result"
test_teardown

it "should get username value from config"
test_setup
create_test_config
result=$(config_get_value "personal" "username")
assert_equals "PersonalUser" "$result"
test_teardown

it "should return empty for non-existent account"
test_setup
create_test_config
result=$(config_get_value "nonexistent" "email")
assert_empty "$result" "Should return empty for non-existent account"
test_teardown

it "should return empty for non-existent key"
test_setup
create_test_config
result=$(config_get_value "personal" "nonexistent_key")
assert_empty "$result" "Should return empty for non-existent key"
test_teardown

# -----------------------------------------------------------------------------
# config_list_accounts function
# -----------------------------------------------------------------------------

it "should list all accounts"
test_setup
create_test_config
result=$(config_list_accounts)
assert_contains "$result" "personal"
assert_contains "$result" "work"
test_teardown

it "should return empty for empty config"
test_setup
init_config
echo "" > "$CONFIG_FILE"
result=$(config_list_accounts)
assert_empty "$result" "Should return empty for empty config"
test_teardown

# -----------------------------------------------------------------------------
# config_account_exists function
# -----------------------------------------------------------------------------

it "should return true for existing account"
test_setup
create_test_config
config_account_exists "personal"
assert_equals "0" "$?" "Should return 0 for existing account"
test_teardown

it "should return false for non-existing account"
test_setup
create_test_config
config_account_exists "nonexistent"
assert_not_equals "0" "$?" "Should return non-0 for non-existing account"
test_teardown

# -----------------------------------------------------------------------------
# config_set_value function
# -----------------------------------------------------------------------------

it "should set a new value in config"
test_setup
create_test_config
config_set_value "personal" "new_key" "new_value"
result=$(config_get_value "personal" "new_key")
assert_equals "new_value" "$result"
test_teardown

it "should update an existing value in config"
test_setup
create_test_config
config_set_value "personal" "email" "updated@example.com"
result=$(config_get_value "personal" "email")
assert_equals "updated@example.com" "$result"
test_teardown

# =============================================================================
# SUMMARY
# =============================================================================

test_end
