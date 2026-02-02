#!/bin/bash
# =============================================================================
# 🧪 run_tests.sh - Test Runner
# =============================================================================
#
# Runs all tests in the test suite and provides a summary report.
#
# Usage:
#   ./tests/run_tests.sh           Run all tests
#   ./tests/run_tests.sh unit      Run only unit tests
#   ./tests/run_tests.sh integration  Run only integration tests
#   ./tests/run_tests.sh -v        Verbose mode
#
# =============================================================================

# Don't exit on error - we want to run all tests
# set -e

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# Counters
SUITES_PASSED=0
SUITES_FAILED=0
TOTAL_PASSED=0
TOTAL_FAILED=0

# Options
VERBOSE=false
TEST_TYPE="all"

# =============================================================================
# ARGUMENT PARSING
# =============================================================================

while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        unit)
            TEST_TYPE="unit"
            shift
            ;;
        integration)
            TEST_TYPE="integration"
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [options] [test-type]"
            echo ""
            echo "Options:"
            echo "  -v, --verbose    Show detailed output"
            echo "  -h, --help       Show this help"
            echo ""
            echo "Test types:"
            echo "  unit            Run only unit tests"
            echo "  integration     Run only integration tests"
            echo "  (default)       Run all tests"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# =============================================================================
# FUNCTIONS
# =============================================================================

print_header() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}║${RESET}${BOLD}                    🧪 GitHub Multi-Account Manager                ${RESET}${CYAN}║${RESET}"
    echo -e "${CYAN}║${RESET}${BOLD}                         Test Suite Runner                         ${RESET}${CYAN}║${RESET}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
}

run_test_file() {
    local test_file="$1"
    local test_name=$(basename "$test_file" .sh)
    
    echo -e "${CYAN}▶ Running:${RESET} $test_name"
    
    if $VERBOSE; then
        if bash "$test_file"; then
            ((SUITES_PASSED++))
        else
            ((SUITES_FAILED++))
        fi
    else
        # Capture output and show only summary
        output=$(bash "$test_file" 2>&1)
        exit_code=$?
        
        # Extract pass/fail counts - strip ANSI codes, split on colon
        passed=$(echo "$output" | sed 's/\x1b\[[0-9;]*m//g' | grep "Passed:" | tail -1 | awk -F':' '{print $2}' | tr -d ' ')
        failed=$(echo "$output" | sed 's/\x1b\[[0-9;]*m//g' | grep "Failed:" | tail -1 | awk -F':' '{print $2}' | tr -d ' ')
        
        # Default to 0 if not found or empty
        [[ -z "$passed" || ! "$passed" =~ ^[0-9]+$ ]] && passed=0
        [[ -z "$failed" || ! "$failed" =~ ^[0-9]+$ ]] && failed=0
        
        TOTAL_PASSED=$((TOTAL_PASSED + passed))
        TOTAL_FAILED=$((TOTAL_FAILED + failed))
        
        if [ $exit_code -eq 0 ]; then
            echo -e "  ${GREEN}✅ PASSED${RESET} (${passed} tests)"
            ((SUITES_PASSED++))
        else
            echo -e "  ${RED}❌ FAILED${RESET} (${failed} failures)"
            ((SUITES_FAILED++))
            # Show failure details
            echo "$output" | grep -A2 "❌ FAIL" | head -20
        fi
    fi
}

run_unit_tests() {
    echo -e "${BOLD}📦 Unit Tests${RESET}"
    echo -e "${CYAN}─────────────────────────────────────────${RESET}"
    
    for test_file in "$SCRIPT_DIR"/unit/test_*.sh; do
        if [ -f "$test_file" ]; then
            run_test_file "$test_file"
        fi
    done
    echo ""
}

run_integration_tests() {
    echo -e "${BOLD}🔗 Integration Tests${RESET}"
    echo -e "${CYAN}─────────────────────────────────────────${RESET}"
    
    for test_file in "$SCRIPT_DIR"/integration/test_*.sh; do
        if [ -f "$test_file" ]; then
            run_test_file "$test_file"
        fi
    done
    echo ""
}

print_summary() {
    local total_suites=$((SUITES_PASSED + SUITES_FAILED))
    
    echo -e "${CYAN}══════════════════════════════════════════════════════════════════${RESET}"
    echo -e "${BOLD}📊 Final Summary${RESET}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════════${RESET}"
    echo ""
    echo -e "  Test Suites:  ${GREEN}${SUITES_PASSED} passed${RESET}, ${RED}${SUITES_FAILED} failed${RESET}, ${total_suites} total"
    
    if ! $VERBOSE; then
        local total_tests=$((TOTAL_PASSED + TOTAL_FAILED))
        echo -e "  Tests:        ${GREEN}${TOTAL_PASSED} passed${RESET}, ${RED}${TOTAL_FAILED} failed${RESET}, ${total_tests} total"
    fi
    
    echo ""
    
    if [ $SUITES_FAILED -eq 0 ]; then
        echo -e "${GREEN}${BOLD}✅ All test suites passed!${RESET}"
        return 0
    else
        echo -e "${RED}${BOLD}❌ Some test suites failed!${RESET}"
        return 1
    fi
}

# =============================================================================
# MAIN
# =============================================================================

print_header

# Ensure we're in the project root
cd "$PROJECT_ROOT"

# Run tests based on type
case $TEST_TYPE in
    unit)
        run_unit_tests
        ;;
    integration)
        run_integration_tests
        ;;
    all)
        run_unit_tests
        run_integration_tests
        ;;
esac

print_summary
exit $?
