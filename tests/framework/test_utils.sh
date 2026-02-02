#!/bin/bash
# =============================================================================
# 🧪 test_utils.sh - Testing Framework
# =============================================================================
#
# A lightweight testing framework for Bash scripts.
# Provides assertion functions, test isolation, and reporting.
#
# Usage:
#   source "tests/framework/test_utils.sh"
#   test_start "My Test Suite"
#   
#   it "should do something"
#   assert_equals "expected" "actual"
#   
#   test_end
#
# =============================================================================

# =============================================================================
# CONFIGURATION
# =============================================================================

# Colors
readonly TEST_RED='\033[0;31m'
readonly TEST_GREEN='\033[0;32m'
readonly TEST_YELLOW='\033[1;33m'
readonly TEST_CYAN='\033[0;36m'
readonly TEST_RESET='\033[0m'
readonly TEST_BOLD='\033[1m'

# Counters
_TEST_PASSED=0
_TEST_FAILED=0
_TEST_SKIPPED=0
_CURRENT_TEST=""
_SUITE_NAME=""

# Test isolation
_TEST_TEMP_DIR=""
_ORIGINAL_CONFIG_DIR=""

# =============================================================================
# TEST LIFECYCLE
# =============================================================================

# Start a test suite
# Usage: test_start "Suite Name"
test_start() {
    _SUITE_NAME="$1"
    _TEST_PASSED=0
    _TEST_FAILED=0
    _TEST_SKIPPED=0
    
    echo ""
    echo -e "${TEST_CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_RESET}"
    echo -e "${TEST_BOLD}🧪 Test Suite: ${_SUITE_NAME}${TEST_RESET}"
    echo -e "${TEST_CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_RESET}"
    echo ""
}

# End a test suite and show summary
# Usage: test_end
test_end() {
    local total=$((_TEST_PASSED + _TEST_FAILED + _TEST_SKIPPED))
    
    echo ""
    echo -e "${TEST_CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_RESET}"
    echo -e "${TEST_BOLD}📊 Results: ${_SUITE_NAME}${TEST_RESET}"
    echo -e "${TEST_CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${TEST_RESET}"
    echo -e "  ${TEST_GREEN}✅ Passed:  ${_TEST_PASSED}${TEST_RESET}"
    echo -e "  ${TEST_RED}❌ Failed:  ${_TEST_FAILED}${TEST_RESET}"
    echo -e "  ${TEST_YELLOW}⏭️  Skipped: ${_TEST_SKIPPED}${TEST_RESET}"
    echo -e "  📝 Total:   ${total}"
    echo ""
    
    if [ $_TEST_FAILED -gt 0 ]; then
        echo -e "${TEST_RED}${TEST_BOLD}❌ SUITE FAILED${TEST_RESET}"
        return 1
    else
        echo -e "${TEST_GREEN}${TEST_BOLD}✅ SUITE PASSED${TEST_RESET}"
        return 0
    fi
}

# Declare a test case
# Usage: it "should do something"
it() {
    _CURRENT_TEST="$1"
}

# Setup test isolation - creates temp directory
# Usage: test_setup
test_setup() {
    _TEST_TEMP_DIR=$(mktemp -d)
    _ORIGINAL_CONFIG_DIR="${CONFIG_DIR:-}"
    export CONFIG_DIR="$_TEST_TEMP_DIR/config"
    export CONFIG_FILE="$CONFIG_DIR/accounts.conf"
    mkdir -p "$CONFIG_DIR"
}

# Teardown test isolation - cleans temp directory
# Usage: test_teardown
test_teardown() {
    if [ -n "$_TEST_TEMP_DIR" ] && [ -d "$_TEST_TEMP_DIR" ]; then
        rm -rf "$_TEST_TEMP_DIR"
    fi
    if [ -n "$_ORIGINAL_CONFIG_DIR" ]; then
        export CONFIG_DIR="$_ORIGINAL_CONFIG_DIR"
    fi
    _TEST_TEMP_DIR=""
}

# Skip a test
# Usage: skip "reason"
skip() {
    local reason="${1:-No reason given}"
    ((_TEST_SKIPPED++))
    echo -e "  ${TEST_YELLOW}⏭️  SKIP${TEST_RESET}: ${_CURRENT_TEST}"
    echo -e "     ${TEST_YELLOW}↳ ${reason}${TEST_RESET}"
}

# =============================================================================
# ASSERTIONS
# =============================================================================

# Assert two values are equal
# Usage: assert_equals "expected" "actual" ["message"]
assert_equals() {
    local expected="$1"
    local actual="$2"
    local message="${3:-Values should be equal}"
    
    if [ "$expected" = "$actual" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected: '$expected'" "Actual:   '$actual'"
    fi
}

# Assert two values are not equal
# Usage: assert_not_equals "not_expected" "actual" ["message"]
assert_not_equals() {
    local not_expected="$1"
    local actual="$2"
    local message="${3:-Values should not be equal}"
    
    if [ "$not_expected" != "$actual" ]; then
        _test_pass
    else
        _test_fail "$message" "Should not be: '$not_expected'"
    fi
}

# Assert value is true (0 or "true")
# Usage: assert_true "$result" ["message"]
assert_true() {
    local value="$1"
    local message="${2:-Value should be true}"
    
    if [ "$value" = "0" ] || [ "$value" = "true" ] || [ "$value" = "yes" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected truthy value, got: '$value'"
    fi
}

# Assert value is false (non-0 or "false")
# Usage: assert_false "$result" ["message"]
assert_false() {
    local value="$1"
    local message="${2:-Value should be false}"
    
    if [ "$value" != "0" ] && [ "$value" != "true" ] && [ "$value" != "yes" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected falsy value, got: '$value'"
    fi
}

# Assert string contains substring
# Usage: assert_contains "haystack" "needle" ["message"]
assert_contains() {
    local haystack="$1"
    local needle="$2"
    local message="${3:-String should contain substring}"
    
    if [[ "$haystack" == *"$needle"* ]]; then
        _test_pass
    else
        _test_fail "$message" "String: '$haystack'" "Should contain: '$needle'"
    fi
}

# Assert string does not contain substring
# Usage: assert_not_contains "haystack" "needle" ["message"]
assert_not_contains() {
    local haystack="$1"
    local needle="$2"
    local message="${3:-String should not contain substring}"
    
    if [[ "$haystack" != *"$needle"* ]]; then
        _test_pass
    else
        _test_fail "$message" "String: '$haystack'" "Should not contain: '$needle'"
    fi
}

# Assert string is empty
# Usage: assert_empty "$value" ["message"]
assert_empty() {
    local value="$1"
    local message="${2:-Value should be empty}"
    
    if [ -z "$value" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected empty, got: '$value'"
    fi
}

# Assert string is not empty
# Usage: assert_not_empty "$value" ["message"]
assert_not_empty() {
    local value="$1"
    local message="${2:-Value should not be empty}"
    
    if [ -n "$value" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected non-empty value"
    fi
}

# Assert file exists
# Usage: assert_file_exists "/path/to/file" ["message"]
assert_file_exists() {
    local path="$1"
    local message="${2:-File should exist}"
    
    if [ -f "$path" ]; then
        _test_pass
    else
        _test_fail "$message" "File does not exist: '$path'"
    fi
}

# Assert directory exists
# Usage: assert_dir_exists "/path/to/dir" ["message"]
assert_dir_exists() {
    local path="$1"
    local message="${2:-Directory should exist}"
    
    if [ -d "$path" ]; then
        _test_pass
    else
        _test_fail "$message" "Directory does not exist: '$path'"
    fi
}

# Assert command succeeds (exit code 0)
# Usage: assert_success "command"
assert_success() {
    local cmd="$1"
    local message="${2:-Command should succeed}"
    
    if eval "$cmd" > /dev/null 2>&1; then
        _test_pass
    else
        _test_fail "$message" "Command failed: '$cmd'"
    fi
}

# Assert command fails (exit code non-0)
# Usage: assert_failure "command"
assert_failure() {
    local cmd="$1"
    local message="${2:-Command should fail}"
    
    if ! eval "$cmd" > /dev/null 2>&1; then
        _test_pass
    else
        _test_fail "$message" "Command should have failed: '$cmd'"
    fi
}

# Assert exit code equals expected
# Usage: run_and_assert_exit_code 0 some_function arg1 arg2
assert_exit_code() {
    local expected="$1"
    shift
    local message="${*: -1}"
    
    # Check if last arg looks like a message
    if [[ "$message" =~ ^[A-Z] ]]; then
        set -- "${@:1:$#-1}"
    else
        message="Exit code should be $expected"
    fi
    
    "$@"
    local actual=$?
    
    if [ "$actual" -eq "$expected" ]; then
        _test_pass
    else
        _test_fail "$message" "Expected exit code: $expected" "Actual exit code: $actual"
    fi
}

# =============================================================================
# MOCKING
# =============================================================================

# Create a mock function
# Usage: mock_function "function_name" "return_value"
mock_function() {
    local func_name="$1"
    local return_value="$2"
    
    eval "${func_name}() { echo '$return_value'; return 0; }"
}

# Create a mock function that fails
# Usage: mock_function_fail "function_name" "error_message" exit_code
mock_function_fail() {
    local func_name="$1"
    local error_msg="$2"
    local exit_code="${3:-1}"
    
    eval "${func_name}() { echo '$error_msg' >&2; return $exit_code; }"
}

# Create a mock command (creates temp script)
# Usage: mock_command "git" "echo 'mocked'"
mock_command() {
    local cmd="$1"
    local behavior="$2"
    
    local mock_dir="$_TEST_TEMP_DIR/mocks"
    mkdir -p "$mock_dir"
    
    cat > "$mock_dir/$cmd" << EOF
#!/bin/bash
$behavior
EOF
    chmod +x "$mock_dir/$cmd"
    export PATH="$mock_dir:$PATH"
}

# =============================================================================
# INTERNAL HELPERS
# =============================================================================

_test_pass() {
    ((_TEST_PASSED++))
    echo -e "  ${TEST_GREEN}✅ PASS${TEST_RESET}: ${_CURRENT_TEST}"
}

_test_fail() {
    ((_TEST_FAILED++))
    local message="$1"
    shift
    
    echo -e "  ${TEST_RED}❌ FAIL${TEST_RESET}: ${_CURRENT_TEST}"
    echo -e "     ${TEST_RED}↳ ${message}${TEST_RESET}"
    
    for detail in "$@"; do
        echo -e "       ${detail}"
    done
}

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

# Create a sample config file for testing
# Usage: create_test_config
create_test_config() {
    cat > "$CONFIG_FILE" << 'EOF'
[personal]
email=personal@example.com
ssh_key=~/.ssh/id_ed25519_personal
username=PersonalUser
gh_host=github.com
gh_user=personal-user
gpg_key=ABC123

[work]
email=work@company.com
ssh_key=~/.ssh/id_ed25519_work
username=WorkUser
gh_host=github.com
gh_user=work-user
gpg_key=XYZ789
EOF
}

# Capture output of a command
# Usage: output=$(capture_output some_function)
capture_output() {
    "$@" 2>&1
}

# Capture only stdout
# Usage: output=$(capture_stdout some_function)
capture_stdout() {
    "$@" 2>/dev/null
}

# Capture only stderr
# Usage: output=$(capture_stderr some_function)
capture_stderr() {
    "$@" 2>&1 >/dev/null
}
