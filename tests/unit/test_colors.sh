#!/bin/bash
# =============================================================================
# 🧪 test_colors.sh - Tests for lib/colors.sh
# =============================================================================

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source test framework
source "$PROJECT_ROOT/tests/framework/test_utils.sh"

# Source module under test
source "$PROJECT_ROOT/lib/colors.sh"

# =============================================================================
# TESTS
# =============================================================================

test_start "Colors Module"

# -----------------------------------------------------------------------------
# Color Constants
# -----------------------------------------------------------------------------

it "should define COLOR_RED"
assert_not_empty "$COLOR_RED" "COLOR_RED should be defined"

it "should define COLOR_GREEN"
assert_not_empty "$COLOR_GREEN" "COLOR_GREEN should be defined"

it "should define COLOR_YELLOW"
assert_not_empty "$COLOR_YELLOW" "COLOR_YELLOW should be defined"

it "should define COLOR_RESET"
assert_not_empty "$COLOR_RESET" "COLOR_RESET should be defined"

# -----------------------------------------------------------------------------
# print_color function
# -----------------------------------------------------------------------------

it "should output text with print_color"
output=$(print_color "$COLOR_GREEN" "test message")
assert_contains "$output" "test message"

# -----------------------------------------------------------------------------
# print_success function
# -----------------------------------------------------------------------------

it "should output success message with checkmark"
output=$(print_success "Operation done")
assert_contains "$output" "Operation done"
assert_contains "$output" "✅"

# -----------------------------------------------------------------------------
# print_error function
# -----------------------------------------------------------------------------

it "should output error message with X"
output=$(print_error "Something failed")
assert_contains "$output" "Something failed"
assert_contains "$output" "❌"

# -----------------------------------------------------------------------------
# print_warning function
# -----------------------------------------------------------------------------

it "should output warning message"
output=$(print_warning "Be careful")
assert_contains "$output" "Be careful"
assert_contains "$output" "⚠️"

# -----------------------------------------------------------------------------
# print_info function
# -----------------------------------------------------------------------------

it "should output info message"
output=$(print_info "Just FYI")
assert_contains "$output" "Just FYI"
assert_contains "$output" "ℹ️"

# -----------------------------------------------------------------------------
# print_header function
# -----------------------------------------------------------------------------

it "should output header message"
output=$(print_header "Section Title")
assert_contains "$output" "Section Title"

# -----------------------------------------------------------------------------
# print_tip function
# -----------------------------------------------------------------------------

it "should output tip message with lightbulb"
output=$(print_tip "Pro tip here")
assert_contains "$output" "Pro tip here"
assert_contains "$output" "💡"

# =============================================================================
# SUMMARY
# =============================================================================

test_end
