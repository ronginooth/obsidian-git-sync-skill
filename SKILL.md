---
name: sync-vault
description: Setup Git synchronization between Obsidian vault and GitHub. Triggered by "sync setup", "enable backup", "同期の設定".
version: "1.0.0"
---

# Sync Vault

Setup Git + GitHub synchronization for this Obsidian vault.

## Trigger

- "sync setup" / "enable backup" / "同期の設定" / "バックアップ設定"

## Workflow

### Step 1: Collect user input

1. Ask for **GitHub repository URL** (required).
2. Ask for **sync interval in minutes** (default: 5).

### Step 2: Pre-flight checks

1. Verify `git --version` exists. If missing, guide installation.
2. Verify `.obsidian/plugins/obsidian-git/main.js` exists. If missing, tell user to install "Obsidian Git" from Community Plugins first.

### Step 3: Run setup script

```bash
bash .claude/skills/sync-vault/scripts/setup.sh
```

The script is interactive and will prompt the user for URL and interval.
If running non-interactively (AI mode), execute the steps in the script directly.

### Step 4: Handle auth errors

If push fails:
- **macOS**: `git config --global credential.helper osxkeychain`, retry with PAT.
- **Windows**: Ensure Git Credential Manager installed.

### Step 5: Confirm

1. `git log --oneline -1` to verify.
2. Tell user to **restart Obsidian**.

## Resources

- [scripts/setup.sh](./scripts/setup.sh): Interactive setup (vault auto-detect).
- [resources/gitignore_template](./resources/gitignore_template): Base .gitignore.
- [resources/data_json_template](./resources/data_json_template): Plugin config template.

## Self-check

- [ ] `git remote -v` shows correct URL?
- [ ] `.obsidian/plugins/obsidian-git/data.json` exists?
- [ ] `.gitignore` has Obsidian exclusions?
- [ ] `git push` succeeded?
