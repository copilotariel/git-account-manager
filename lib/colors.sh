#!/bin/bash
# =============================================================================
# 🎨 colors.sh - Terminal Colors and Styling
# =============================================================================
#
# Description:
#   ANSI color codes and styled output functions for consistent UI across
#   all scripts in the GitHub Multi-Account Manager.
#
# Usage:
#   source "$(dirname "$0")/lib/colors.sh"
#   print_success "Operation completed!"
#   print_error "Something went wrong"
#
# =============================================================================

# Include guard
[[ -n "${_COLORS_SH_LOADED:-}" ]] && return 0
_COLORS_SH_LOADED=1

# =============================================================================
# COLOR DEFINITIONS
# =============================================================================

# Basic colors
COLOR_RED='\033[0;31m'
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[1;33m'
COLOR_BLUE='\033[0;34m'
COLOR_PURPLE='\033[0;35m'
COLOR_CYAN='\033[0;36m'
COLOR_WHITE='\033[1;37m'
COLOR_RESET='\033[0m'

# Bold colors
COLOR_BOLD='\033[1m'
COLOR_DIM='\033[2m'

# =============================================================================
# OUTPUT FUNCTIONS
# =============================================================================

# Print text with specified color
# Usage: print_color $COLOR_GREEN "Success message"
print_color() {
    local color="$1"
    local text="$2"
    printf "${color}${text}${COLOR_RESET}\n"
}

# Print success message (green with checkmark)
# Usage: print_success "Task completed"
print_success() {
    printf "${COLOR_GREEN}✅ $1${COLOR_RESET}\n"
}

# Print error message (red with X)
# Usage: print_error "Something failed"
print_error() {
    printf "${COLOR_RED}❌ $1${COLOR_RESET}\n"
}

# Print warning message (yellow with warning sign)
# Usage: print_warning "Be careful"
print_warning() {
    printf "${COLOR_YELLOW}⚠️  $1${COLOR_RESET}\n"
}

# Print info message (blue with info icon)
# Usage: print_info "Some information"
print_info() {
    printf "${COLOR_BLUE}ℹ️  $1${COLOR_RESET}\n"
}

# Print tip/hint message (cyan with lightbulb)
# Usage: print_tip "Try this instead"
print_tip() {
    printf "${COLOR_CYAN}💡 $1${COLOR_RESET}\n"
}

# Print header/title (cyan, bold)
# Usage: print_header "Section Title"
print_header() {
    printf "\n${COLOR_CYAN}${COLOR_BOLD}$1${COLOR_RESET}\n"
}

# Print step indicator (for multi-step processes)
# Usage: print_step 1 5 "Installing dependencies"
print_step() {
    local current="$1"
    local total="$2"
    local message="$3"
    printf "${COLOR_PURPLE}[$current/$total]${COLOR_RESET} $message\n"
}

# =============================================================================
# DECORATIVE ELEMENTS
# =============================================================================

# Print a horizontal separator line
# Usage: print_separator
print_separator() {
    printf "${COLOR_DIM}════════════════════════════════════════${COLOR_RESET}\n"
}

# Print a box around text
# Usage: print_box "Title" "Subtitle"
print_box() {
    local title="$1"
    local subtitle="${2:-}"
    
    print_color $COLOR_CYAN "╔════════════════════════════════════════╗"
    printf "${COLOR_CYAN}║${COLOR_RESET}        $title        ${COLOR_CYAN}║${COLOR_RESET}\n"
    if [ -n "$subtitle" ]; then
        printf "${COLOR_CYAN}║${COLOR_RESET}    $subtitle      ${COLOR_CYAN}║${COLOR_RESET}\n"
    fi
    print_color $COLOR_CYAN "╚════════════════════════════════════════╝"
}
