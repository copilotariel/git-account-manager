# 🔤 Shell Completions for git-account

This directory contains shell completion scripts for `git-account`.

## Zsh

### Option 1: Manual setup
Add to your `~/.zshrc`:
```bash
fpath=(/path/to/git-account-manager/completions $fpath)
autoload -Uz compinit && compinit
```

### Option 2: System-wide
```bash
sudo cp completions/_git-account /usr/local/share/zsh/site-functions/
```

### Option 3: Oh My Zsh
```bash
mkdir -p ~/.oh-my-zsh/completions
cp completions/_git-account ~/.oh-my-zsh/completions/
```

Then restart your shell or run: `source ~/.zshrc`

## Bash

### Option 1: Manual setup
Add to your `~/.bashrc`:
```bash
source /path/to/git-account-manager/completions/git-account.bash
```

### Option 2: System-wide
```bash
sudo cp completions/git-account.bash /etc/bash_completion.d/git-account
```

Then restart your shell or run: `source ~/.bashrc`

## Fish

Copy to your Fish completions directory:
```bash
cp completions/git-account.fish ~/.config/fish/completions/
```

## What's Supported

The completions provide:

| Context | Completion |
|---------|------------|
| `git-account <TAB>` | Commands + account names |
| `git-account edit <TAB>` | Account names only |
| `git-account remove <TAB>` | Account names only |
| `git-account test <TAB>` | Account names only |
| `git-account add name <TAB>` | Provider names |
| `git-account list -p <TAB>` | Provider names |
| `git-account export-gpg <TAB>` | GPG key IDs |

## Testing

After installation, test it:
```bash
# Type and press TAB
git-account <TAB>          # Shows commands and accounts
git-account ed<TAB>        # Completes to "edit"
git-account edit <TAB>     # Shows account names
git-account add myaccount <TAB>  # Shows providers
```
