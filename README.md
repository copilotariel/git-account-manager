# 🚀 Git Account Manager

🔀 Manage multiple Git accounts across different providers (GitHub, GitLab, Bitbucket, Gitea, Azure DevOps, and more) on a single machine using SSH keys.

## ✨ Features

- ✅ Easy switching between Git accounts
- 🌐 **Multi-provider support**: GitHub, GitLab, Bitbucket, Gitea, Azure DevOps, custom hosts
- 🔐 Smart SSH key management and auto-detection
- 🔗 Automatic SSH config generation per account
- 🔑 GPG key creation and management
- ✍️ Commit signing support
- 🧪 SSH connection testing and validation
- 💻 Cross-platform shell script compatibility
- 🚀 Interactive setup process with guided wizard

## 🌐 Supported Providers

| Provider | Default Host | Notes |
|----------|-------------|-------|
| 🐙 GitHub | github.com | |
| 🦊 GitLab | gitlab.com | Self-hosted support |
| 🪣 Bitbucket | bitbucket.org | |
| 🍵 Gitea/Forgejo | (self-hosted) | Requires hostname |
| ☁️ Azure DevOps | dev.azure.com | |
| 🔧 Custom | (any host) | Any Git hosting service |

## 📁 Project Structure

```
git-account-manager/
├── bin/
│   └── git-account         # Main command
├── lib/
│   ├── accounts.sh         # Account management
│   ├── colors.sh           # Terminal colors
│   ├── config.sh           # Configuration I/O
│   ├── git.sh              # Git operations
│   ├── gpg.sh              # GPG management
│   ├── providers.sh        # Provider definitions
│   └── ssh.sh              # SSH key management
├── tests/                  # Test suite
├── install.sh              # Installation script
└── README.md
```

## ⚡ Quick Start

1. **Clone this repository:**
   ```bash
   git clone https://github.com/copilotariel/git-account-manager.git
   cd git-account-manager
   ```

2. **Install:**
   ```bash
   # Local installation (~/bin)
   ./install.sh
   
   # OR global installation (/usr/local/bin)
   ./install.sh --global
   ```

3. **Start using:**
   ```bash
   # Add accounts
   git-account add personal              # GitHub (default)
   git-account add work gitlab           # GitLab account
   git-account add company gitea         # Self-hosted Gitea
   
   # Switch between accounts
   git-account personal
   git-account work
   
   # List accounts
   git-account list                      # All accounts
   git-account list -p github            # Only GitHub accounts
   
   # Get help
   git-account help
   ```

## 📖 Commands

### Account Management

```bash
# Add accounts
git-account add personal                  # GitHub (default)
git-account add work gitlab               # GitLab
git-account add company bitbucket         # Bitbucket

# Switch to an account
git-account personal
git-account work

# List accounts
git-account list                          # All accounts
git-account list -p github                # Filter by provider

# Edit/Remove accounts
git-account edit personal
git-account remove old-account

# Test SSH connection
git-account test personal
```

### Provider Commands

```bash
# List supported providers
git-account providers
```

### GPG Commands

```bash
git-account list-gpg                      # Show available GPG keys
git-account create-gpg                    # Create a new GPG key
git-account export-gpg [KEY_ID]           # Export public key
```

### All Commands Reference

| Command | Description |
|---------|-------------|
| `git-account <name>` | Switch to account |
| `git-account list` | List all accounts |
| `git-account list -p <provider>` | List by provider |
| `git-account add <name> [provider]` | Add new account |
| `git-account edit <name>` | Edit account |
| `git-account remove <name>` | Remove account |
| `git-account test <name>` | Test SSH connection |
| `git-account providers` | List providers |
| `git-account list-gpg` | List GPG keys |
| `git-account create-gpg` | Create GPG key |
| `git-account export-gpg [ID]` | Export GPG key |
| `git-account help` | Show help |
| `git-account --version` | Show version |

## 🔧 Configuration

Accounts are stored in `~/.config/git-account-manager/accounts.conf`:

```ini
# GitHub account
[personal]
provider=github
host=github.com
email=personal@example.com
ssh_key=~/.ssh/id_ed25519_personal
username=PersonalUser
gpg_key=ABC123

# GitLab account
[work]
provider=gitlab
host=gitlab.com
email=work@company.com
ssh_key=~/.ssh/id_ed25519_work
username=WorkUser

# Self-hosted GitLab
[company]
provider=gitlab
host=gitlab.mycompany.com
email=me@company.com
ssh_key=~/.ssh/id_ed25519_company
username=CompanyUser
```

## 🔐 SSH Configuration

The tool automatically manages `~/.ssh/config` for each account:

```ssh
# Personal GitHub account
Host github.com-personal
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_personal
    IdentitiesOnly yes

# Work GitLab account  
Host gitlab.com-work
    HostName gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519_work
    IdentitiesOnly yes
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.
