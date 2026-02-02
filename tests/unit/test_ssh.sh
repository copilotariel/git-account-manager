#!/bin/bash
# =============================================================================
# 🧪 test_ssh.sh - Tests for lib/ssh.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source dependencies
source "$PROJECT_ROOT/lib/colors.sh"

# Reset include guard
unset _SSH_SH_LOADED

# Source module under test
source "$PROJECT_ROOT/lib/ssh.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "SSH Module"

# -----------------------------------------------------------------------------
# ssh_find_keys function
# -----------------------------------------------------------------------------

it "should find SSH keys matching account name"
test_setup
# Create mock SSH directory with keys
mkdir -p "$_TEST_TEMP_DIR/.ssh"
touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal"
touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_personal.pub"
touch "$_TEST_TEMP_DIR/.ssh/id_rsa_work"

# Override HOME for this test
OLD_HOME="$HOME"
export HOME="$_TEST_TEMP_DIR"

result=$(ssh_find_keys "personal")
assert_contains "$result" "personal"

export HOME="$OLD_HOME"
test_teardown

it "should return empty when no matching keys found"
test_setup
mkdir -p "$_TEST_TEMP_DIR/.ssh"
touch "$_TEST_TEMP_DIR/.ssh/id_ed25519_other"

OLD_HOME="$HOME"
export HOME="$_TEST_TEMP_DIR"

result=$(ssh_find_keys "nonexistent")
assert_empty "$result"

export HOME="$OLD_HOME"
test_teardown

# -----------------------------------------------------------------------------
# ssh_key_exists function
# -----------------------------------------------------------------------------

it "should return true when SSH key exists"
test_setup
mkdir -p "$_TEST_TEMP_DIR/.ssh"
touch "$_TEST_TEMP_DIR/.ssh/id_test"

ssh_key_exists "$_TEST_TEMP_DIR/.ssh/id_test"
assert_equals "0" "$?" "Should return 0 when key exists"
test_teardown

it "should return false when SSH key does not exist"
test_setup
mkdir -p "$_TEST_TEMP_DIR/.ssh"

ssh_key_exists "$_TEST_TEMP_DIR/.ssh/nonexistent"
assert_not_equals "0" "$?" "Should return non-0 when key doesn't exist"
test_teardown

# -----------------------------------------------------------------------------
# ssh_get_default_key_path function
# -----------------------------------------------------------------------------

it "should generate default key path with account name"
result=$(ssh_get_default_key_path "myaccount")
assert_contains "$result" "myaccount"
assert_contains "$result" ".ssh"
assert_contains "$result" "id_ed25519"

# -----------------------------------------------------------------------------
# ssh_expand_path function
# -----------------------------------------------------------------------------

it "should expand ~ in path"
result=$(ssh_expand_path "~/.ssh/id_test")
assert_contains "$result" "$HOME"
assert_not_contains "$result" "~"

it "should keep absolute path unchanged"
result=$(ssh_expand_path "/absolute/path/to/key")
assert_equals "/absolute/path/to/key" "$result"

# -----------------------------------------------------------------------------
# ssh_validate_key function
# -----------------------------------------------------------------------------

it "should validate existing SSH key"
test_setup
mkdir -p "$_TEST_TEMP_DIR/.ssh"
# Create a minimal valid SSH key structure
touch "$_TEST_TEMP_DIR/.ssh/id_test"
chmod 600 "$_TEST_TEMP_DIR/.ssh/id_test"

ssh_validate_key "$_TEST_TEMP_DIR/.ssh/id_test"
assert_equals "0" "$?"
test_teardown

it "should fail validation for non-existent key"
test_setup
ssh_validate_key "$_TEST_TEMP_DIR/.ssh/nonexistent"
assert_not_equals "0" "$?"
test_teardown

# -----------------------------------------------------------------------------
# ssh_get_public_key function
# -----------------------------------------------------------------------------

it "should return public key path"
result=$(ssh_get_public_key "/path/to/id_ed25519")
assert_equals "/path/to/id_ed25519.pub" "$result"

it "should handle paths ending with .pub"
result=$(ssh_get_public_key "/path/to/id_ed25519.pub")
assert_equals "/path/to/id_ed25519.pub" "$result"

# =============================================================================
# SUMMARY
# =============================================================================

test_end
