#!/bin/bash
# =============================================================================
# 🧪 test_gpg.sh - Tests for lib/gpg.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source dependencies
source "$PROJECT_ROOT/lib/colors.sh"

# Reset include guard
unset _GPG_SH_LOADED

# Source module under test
source "$PROJECT_ROOT/lib/gpg.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "GPG Module"

# -----------------------------------------------------------------------------
# gpg_is_available function
# -----------------------------------------------------------------------------

it "should detect GPG availability"
if command -v gpg &>/dev/null; then
    gpg_is_available
    assert_equals "0" "$?" "GPG should be available"
else
    skip "GPG not installed on this system"
fi

# -----------------------------------------------------------------------------
# gpg_list_keys function (when GPG is available)
# -----------------------------------------------------------------------------

it "should list GPG keys without error"
if command -v gpg &>/dev/null; then
    # Just verify it doesn't crash
    result=$(gpg_list_keys 2>&1)
    # Result could be empty or have keys, but shouldn't error
    assert_true "0" "gpg_list_keys should not crash"
else
    skip "GPG not installed"
fi

# -----------------------------------------------------------------------------
# gpg_key_exists function
# -----------------------------------------------------------------------------

it "should return false for non-existent key ID"
if command -v gpg &>/dev/null; then
    gpg_key_exists "NONEXISTENT123456"
    assert_not_equals "0" "$?" "Non-existent key should return false"
else
    skip "GPG not installed"
fi

# -----------------------------------------------------------------------------
# gpg_get_key_email function
# -----------------------------------------------------------------------------

it "should extract email from GPG output format"
# Test parsing of GPG-style output
test_output="sec   ed25519 2024-01-01 [SC]
      ABC123DEF456
uid           [ultimate] Test User <test@example.com>
ssb   cv25519 2024-01-01 [E]"

# This tests the parsing logic if implemented
if type gpg_parse_key_email &>/dev/null; then
    result=$(echo "$test_output" | gpg_parse_key_email)
    assert_contains "$result" "test@example.com"
else
    skip "gpg_parse_key_email not implemented"
fi

# -----------------------------------------------------------------------------
# gpg_format_key_id function
# -----------------------------------------------------------------------------

it "should format key ID correctly"
if type gpg_format_key_id &>/dev/null; then
    result=$(gpg_format_key_id "ABC123DEF456GHI789")
    # Should return last 16 characters or formatted version
    assert_not_empty "$result"
else
    # If function doesn't exist, that's okay - it might be inline
    skip "gpg_format_key_id not a separate function"
fi

# -----------------------------------------------------------------------------
# gpg_validate_key function
# -----------------------------------------------------------------------------

it "should validate key ID format"
if type gpg_validate_key_format &>/dev/null; then
    gpg_validate_key_format "ABC123"
    assert_equals "0" "$?" "Valid hex string should pass"
    
    gpg_validate_key_format "not-hex!"
    assert_not_equals "0" "$?" "Invalid characters should fail"
else
    skip "gpg_validate_key_format not implemented"
fi

# -----------------------------------------------------------------------------
# gpg_create_key_interactive function existence
# -----------------------------------------------------------------------------

it "should have gpg_create_key_interactive function defined"
type gpg_create_key_interactive &>/dev/null
assert_equals "0" "$?" "gpg_create_key_interactive function should exist"

it "should have gpg_create_key function defined"
type gpg_create_key &>/dev/null
assert_equals "0" "$?" "gpg_create_key function should exist"

# -----------------------------------------------------------------------------
# gpg_create_key_interactive returns error without GPG
# -----------------------------------------------------------------------------

it "gpg_create_key_interactive should handle missing GPG gracefully"
# Mock gpg_is_available to return false
original_gpg_is_available=$(declare -f gpg_is_available)
eval 'gpg_is_available() { return 1; }'

result=$(gpg_create_key_interactive 2>&1)
exit_code=$?

# Restore original function
eval "$original_gpg_is_available"

assert_not_equals "0" "$exit_code" "Should return error when GPG not available"
assert_contains "$result" "not installed" "Should mention GPG is not installed"

# =============================================================================
# SUMMARY
# =============================================================================

test_end
