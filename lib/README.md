# 📚 Library Modules

This directory contains modular shell script libraries that provide the core functionality for Git Account Manager.

## 🗂️ Module Overview

| File | Description | Dependencies |
|------|-------------|--------------|
| `colors.sh` | Terminal colors and styled output | None |
| `config.sh` | Configuration file management | None |
| `providers.sh` | Provider definitions | None |
| `ssh.sh` | SSH key management | None |
| `gpg.sh` | GPG key management | None |
| `git.sh` | Git operations | None |
| `accounts.sh` | High-level account management | All above |

## 🔧 Architecture

```
accounts.sh (High-level API)
    ├── config.sh    (Configuration storage)
    ├── providers.sh (Provider definitions)
    ├── ssh.sh       (SSH key operations)
    ├── gpg.sh       (GPG key operations)
    ├── git.sh       (Git configuration)
    └── colors.sh    (UI styling)
```

## 📖 Usage

### In your script:

```bash
#!/bin/bash

# Get the script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source the libraries you need
source "$SCRIPT_DIR/lib/colors.sh"
source "$SCRIPT_DIR/lib/accounts.sh"

# Use the functions
print_success "Hello World!"
account_switch "my-account"
```

### Available Functions

#### colors.sh
- `print_color $COLOR "text"` - Print colored text
- `print_success "message"` - Green success message with ✅
- `print_error "message"` - Red error message with ❌
- `print_warning "message"` - Yellow warning with ⚠️
- `print_info "message"` - Blue info message
- `print_tip "message"` - Cyan tip with 💡
- `print_header "title"` - Bold section header
- `print_separator` - Horizontal line

#### config.sh
- `config_get "account" "key"` - Get config value
- `config_list_accounts` - List all accounts
- `config_account_exists "name"` - Check if account exists
- `config_add_account ...` - Add new account
- `config_remove_account "name"` - Remove account

#### ssh.sh
- `ssh_find_keys "account"` - Find matching SSH keys
- `ssh_key_exists "path"` - Check if key exists
- `ssh_create_key "path" "email"` - Create new key
- `ssh_test_connection "path"` - Test GitHub connection
- `ssh_get_public_key "path"` - Get public key content

#### gpg.sh
- `gpg_is_available` - Check if GPG installed
- `gpg_list_keys` - List all GPG keys
- `gpg_get_key_ids` - Get key IDs only
- `gpg_create_key "name" "email"` - Create new key
- `gpg_export_public_key "id"` - Export for GitHub

#### git.sh
- `git_in_repo` - Check if in git repo
- `git_get_email` - Get current email
- `git_set_email "email"` - Set email
- `git_configure_account ...` - Configure all settings

#### github-cli.sh
- `gh_is_available` - Check if gh installed
- `gh_switch_account "user"` - Switch CLI account
- `gh_login` - Authenticate with GitHub

#### accounts.sh
- `account_switch "name"` - Switch to account
- `account_list` - List all accounts
- `account_add "name"` - Add new account
- `account_edit "name"` - Edit account
- `account_remove "name"` - Remove account
- `account_test "name"` - Test connection

## 🧪 Testing

Each module can be tested independently:

```bash
# Test colors
source lib/colors.sh
print_success "Colors work!"

# Test SSH
source lib/ssh.sh
ssh_list_keys

# Test config
source lib/config.sh
config_list_accounts
```

## 📝 Contributing

When adding new functions:

1. Add to the appropriate module based on functionality
2. Include documentation comments with Usage and Returns
3. Follow the naming convention: `module_function_name`
4. Update this README with the new function
