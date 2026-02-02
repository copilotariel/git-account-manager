# Troubleshooting Guide

## Common Issues and Solutions

### 1. "Permission denied" when pushing/pulling

**Problem:** You get `Permission denied (publickey)` error.

**Solution:**
```bash
# Test your SSH connection
git-account test <account-name>

# Or test manually
ssh -T git@github.com
ssh -T git@gitlab.com

# Test with specific key
ssh -i ~/.ssh/id_ed25519_mykey -T git@github.com

# Check if your key is added to SSH agent
ssh-add -l

# Add your key to SSH agent
ssh-add ~/.ssh/id_ed25519_mykey
```

### 2. Wrong account being used

**Problem:** Commits are showing the wrong author.

**Solution:**
```bash
# Check current git config
git config user.name
git config user.email

# Use git-account to switch
git-account <account-name>

# Or manually set
git config user.name "Your Name"
git config user.email "your.email@example.com"
```

### 3. SSH key not found

**Problem:** `Could not open a connection to your authentication agent` or key not found.

**Solution:**
```bash
# Start SSH agent
eval "$(ssh-agent -s)"

# Add your keys
ssh-add ~/.ssh/id_ed25519_account1

# List added keys
ssh-add -l
```

### 4. Command not found

**Problem:** `command not found: git-account`

**Solution:**
```bash
# Check if ~/bin is in PATH
echo $PATH

# Add to PATH
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc   # For zsh
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc  # For bash

# Reload shell config
source ~/.zshrc  # or ~/.bashrc
```

### 5. SSH config issues

**Problem:** SSH config has errors (e.g., "no argument after keyword").

**Solution:**
```bash
# Check SSH config syntax
ssh -T git@github.com

# If you see "no argument after keyword", edit the config
nano ~/.ssh/config

# Look for empty IdentityFile lines and fix them:
# BAD:  IdentityFile 
# GOOD: IdentityFile ~/.ssh/id_ed25519_mykey

# Test after fixing
ssh -T git@github.com
```

### 6. Account missing SSH key

**Problem:** `git-account test` shows empty key path.

**Solution:**
```bash
# Edit the account to add SSH key
git-account edit <account-name>

# Enter the path when prompted:
# SSH key: ~/.ssh/id_ed25519_mykey

# Or create a new key first
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_mykey -C "email@example.com"
```

### 7. Git config conflicts

**Problem:** Global git config conflicts with local settings.

**Solution:**
```bash
# Check global config
git config --global --list

# Check local config
git config --local --list

# Unset global config if needed
git config --global --unset user.name
git config --global --unset user.email
```

## Reset Everything

If you want to start fresh:

```bash
# Remove git configs for current repo
git config --unset user.name
git config --unset user.email

# Remove SSH keys from agent
ssh-add -D

# Re-add specific key
ssh-add ~/.ssh/id_ed25519_mykey
```

## Getting Help

1. Check the main README.md file
2. Test your connection: `git-account test <account>`
3. Verify your git config: `git config --list`
4. Check provider's SSH documentation:
   - GitHub: https://docs.github.com/en/authentication/connecting-to-github-with-ssh
   - GitLab: https://docs.gitlab.com/ee/user/ssh.html
   - Bitbucket: https://support.atlassian.com/bitbucket-cloud/docs/set-up-an-ssh-key/
