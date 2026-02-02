# Changelog

## [4.0.2] - 2025-12-25

### 🛠️ Improvements
- **Completions**: Install to `/usr/local/share/zsh/site-functions` for auto-loading
- **Completions**: Always clear zcompdump cache after installation
- **Completions**: Completions now work immediately in new terminals without manual `source ~/.zshrc`

## [4.0.1] - 2025-12-25

### 🐛 Bug Fixes
- **Fixed**: `gpg_create_key_interactive` function was missing, causing `git-account create-gpg` to fail
- **Added**: Interactive GPG key creation wizard with name, email, and key type selection
- **Added**: Unit tests for GPG interactive functions

## [4.0.0] - 2025-01-15

### 🔄 Complete Rebranding
- **Project renamed**: "Git Account Manager" (from "GitHub Multi-Account Manager")
- **New command**: `git-account` (replaces `switch-git` and `switch-github`)
- **New config path**: `~/.config/git-account-manager/`
- **New lib path**: `/usr/local/lib/git-account-manager/`

### 🧹 Code Cleanup
- **Removed legacy files**:
  - `legacy/` folder - old scripts no longer needed
  - `docs/` folder - moved to README
  - `config/` folder - examples in README
  - `lib/github-cli.sh` - GitHub-specific code
  - `bin/switch-github` - replaced by git-account
  - `bin/gh-helper` - interactive menu removed
- **Simplified commands**:
  - `add` (was `add-account`)
  - `edit` (was `edit-account`)
  - `remove` (was `remove-account`)
  - `list` (was `list-accounts`)

### 📝 Simplified Interface
- Clean, consistent command structure
- Provider-agnostic design
- Reduced complexity while maintaining all features

## [3.0.0] - 2025-01-15

### 🌐 Multi-Provider Support (Breaking Change)
- **New providers supported**:
  - 🐙 GitHub (github.com)
  - 🦊 GitLab (gitlab.com + self-hosted)
  - 🪣 Bitbucket (bitbucket.org)
  - 🍵 Gitea/Forgejo (self-hosted)
  - ☁️ Azure DevOps (dev.azure.com)
  - 🔧 Custom (any Git hosting service)

### 🆕 New Files & Commands
- **`lib/providers.sh`**: New module for managing Git providers
  - Provider validation and metadata
  - SSH config generation per provider
  - Clone URL formatting
  - Connection testing for all providers
- **`bin/switch-git`**: New main command supporting all providers
  - `switch-git providers`: List supported providers
  - `switch-git list-grouped`: List accounts by provider
  - `switch-git list-accounts -p <provider>`: Filter by provider
  - `switch-git add-account <name> <provider>`: Add with preset provider
  - `switch-git setup-glab`: Setup GitLab CLI
- **`bin/switch-github`**: Now a wrapper for backward compatibility

### 📝 Configuration Changes
- **New config format** with `provider` and `host` fields:
  ```ini
  [account-name]
  provider=github|gitlab|bitbucket|gitea|azure|custom
  host=github.com
  email=user@example.com
  ssh_key=~/.ssh/id_key
  username=GitUser
  cli_user=CLIUsername
  gpg_key=ABC123
  ```
- **Backward compatible**: Legacy configs without `provider` default to `github`
- **Legacy field support**: `gh_host`→`host`, `gh_user`→`cli_user`

### 🔗 SSH Config Management
- **Automatic SSH config**: Tool now manages `~/.ssh/config` entries
- **Per-account aliases**: Format `<host>-<account_name>`
- **SSH functions**: `ssh_add_config_entry`, `ssh_remove_config_entry`

### 🔄 Backward Compatibility
- `switch-github` command still works (redirects to `switch-git`)
- Legacy config format automatically detected and used
- Existing accounts work without changes

### 🧪 New Tests
- **`test_providers.sh`**: 26 new unit tests for provider module
- Tests cover all 6 providers, SSH config generation, URL parsing

## [2.1.0] - 2025-12-15

### 🏗️ Architecture
- **Modular code structure**: Refactored codebase into `lib/` and `bin/` directories
  - `lib/colors.sh`: Terminal color management
  - `lib/config.sh`: Configuration file handling
  - `lib/ssh.sh`: SSH key management
  - `lib/gpg.sh`: GPG key operations
  - `lib/git.sh`: Git operations
  - `lib/accounts.sh`: High-level account management
  - `lib/utils.sh`: Utility functions
- **Include guards**: Prevent double-loading of library files
- **Improved installation**: Updated `install.sh` for new structure
- **Better maintainability**: Separated concerns for easier testing and development

### 🧪 Testing
- **Comprehensive test suite**: 101 tests across 7 test suites
- **Testing framework**: Custom bash testing framework (`tests/framework/test_utils.sh`)
  - Assert functions: `assert_equals`, `assert_contains`, `assert_true`, etc.
  - Test isolation with temporary directories
  - Colored output with pass/fail indicators
  - Skip functionality for conditional tests
- **Unit tests**: 83 tests covering all modules
  - `test_colors.sh`: 16 tests
  - `test_config.sh`: 17 tests
  - `test_ssh.sh`: 14 tests
  - `test_git.sh`: 14 tests
  - `test_gpg.sh`: 6 tests (3 active, 3 skipped)
  - `test_accounts.sh`: 19 tests
- **Integration tests**: 18 end-to-end workflow tests (`test_full_flow.sh`)
- **Test runner**: `tests/run_tests.sh` with verbose mode and summaries

### 🔧 Configuration
- **Environment variable overrides**: `CONFIG_DIR` can be overridden for testing
- **Validation functions**: Added account validation and getter functions
- **Path utilities**: Enhanced SSH path handling and validation

### 📝 Documentation
- Updated README.md with new modular structure
- Added testing documentation
- Improved code comments and function documentation

## [2.0.0] - 2025-09-30

### 🚀 Major Improvements
- ✅ **Fixed global Git configuration**: Account switching now works for cloning new repositories
- 🎨 **Enhanced user interface** with emojis and friendly messages throughout
- 🌍 **Added global installation script** for system-wide availability
- 📚 **Comprehensive documentation** and code organization improvements

### 🔧 Bug Fixes
- Fixed account switching to update both global and local Git settings
- Fixed syntax errors in setup and switch scripts
- Improved SSH key detection and account management
- Fixed UI alignment issues in gh-helper interface

### ✨ New Features
- Interactive setup wizard with emoji-rich interface
- Global installation support (/usr/local/bin)
- Enhanced error messages and user guidance
- Smart SSH key detection and creation
- Improved clone support for private repositories

### 📝 Technical Changes
- Updated switch-github to configure git settings globally
- Enhanced gh-helper with better visual formatting
- Added comprehensive function documentation
- Improved error handling and user feedback

## [1.0.0] - Previous Release
- Initial release with basic account switching functionality
