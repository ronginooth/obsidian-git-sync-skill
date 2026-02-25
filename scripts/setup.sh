#!/bin/bash
set -euo pipefail

# ============================================================
#  Obsidian Git Sync セットアップ
#  実行: bash .claude/skills/sync-vault/scripts/setup.sh
#  どこから実行しても .obsidian フォルダを自動検出します
# ============================================================

echo ""
echo "🔧 Obsidian Git 同期セットアップ"
echo "================================"
echo ""

# --- 0. Vault自動検出 ---
find_vault_root() {
    local dir
    dir="$(cd "$(dirname "$0")" && pwd)"
    while [ "$dir" != "/" ]; do
        if [ -d "$dir/.obsidian" ]; then echo "$dir"; return 0; fi
        dir="$(dirname "$dir")"
    done
    dir="$(pwd)"
    while [ "$dir" != "/" ]; do
        if [ -d "$dir/.obsidian" ]; then echo "$dir"; return 0; fi
        dir="$(dirname "$dir")"
    done
    return 1
}

VAULT_ROOT="$(find_vault_root)" || {
    echo "❌ Obsidian Vaultが見つかりません。"
    echo "   このスクリプトをVault内に配置して実行してください。"
    read -rp "Enterキーで終了..." _
    exit 1
}

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
echo "📁 Vault検出: $VAULT_ROOT"
cd "$VAULT_ROOT"

# --- 1. Gitチェック ---
if ! command -v git &> /dev/null; then
    echo "❌ Gitがインストールされていません。"
    echo "  macOS : xcode-select --install"
    echo "  Windows: https://git-scm.com/download/win"
    read -rp "Enterキーで終了..." _
    exit 1
fi

# --- 2. プラグインチェック ---
if [ ! -f ".obsidian/plugins/obsidian-git/main.js" ]; then
    echo "⚠️  Obsidian Gitプラグインが見つかりません。"
    echo "   Obsidian → 設定 → コミュニティプラグイン → 「Obsidian Git」をインストールしてください。"
    read -rp "Enterキーで終了..." _
    exit 1
fi

# --- 3. URL入力 ---
echo ""
echo "GitHubリポジトリのURLを入力してください"
echo "（例: https://github.com/username/my-notes.git）"
read -rp "> " REPO_URL
if [ -z "$REPO_URL" ]; then
    echo "❌ URLが入力されませんでした。"; read -rp "Enterキーで終了..." _; exit 1
fi

# --- 4. 同期間隔 ---
echo ""
echo "同期間隔は何分にしますか？ [デフォルト: 5]"
read -rp "> " INTERVAL_INPUT
INTERVAL="${INTERVAL_INPUT:-5}"

# --- 5. Git初期化 ---
echo ""
if [ ! -d ".git" ]; then
    git init
    echo "✅ Gitリポジトリを初期化しました。"
else
    echo "ℹ️  Gitリポジトリはすでに存在します。"
fi

# --- 6. リモート設定 ---
git remote remove origin 2>/dev/null || true
git remote add origin "$REPO_URL"
git branch -M main
echo "✅ リモートを設定: $REPO_URL"

# --- 7. .gitignore（リソースからコピー） ---
TEMPLATE="$SCRIPT_DIR/resources/gitignore_template"
if [ ! -f ".gitignore" ]; then
    if [ -f "$TEMPLATE" ]; then
        cp "$TEMPLATE" .gitignore
    else
        cat > .gitignore << 'GITIGNORE'
.DS_Store
Thumbs.db
.obsidian/workspace
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache/
.obsidian/indexed-db/
GITIGNORE
    fi
    echo "✅ .gitignore を作成しました。"
elif ! grep -q ".obsidian/workspace.json" .gitignore; then
    if [ -f "$TEMPLATE" ]; then
        echo "" >> .gitignore
        cat "$TEMPLATE" >> .gitignore
    fi
    echo "✅ .gitignore にObsidian除外設定を追加しました。"
else
    echo "ℹ️  .gitignore は設定済みです。"
fi

# --- 8. プラグイン設定（リソースから生成） ---
PLUGIN_DIR=".obsidian/plugins/obsidian-git"
mkdir -p "$PLUGIN_DIR"
DATA_TEMPLATE="$SCRIPT_DIR/resources/data_json_template"
if [ -f "$DATA_TEMPLATE" ]; then
    sed "s/\"autoSaveInterval\": 5/\"autoSaveInterval\": $INTERVAL/" "$DATA_TEMPLATE" > "$PLUGIN_DIR/data.json"
else
    cat > "$PLUGIN_DIR/data.json" << EOF
{
  "autoSaveInterval": $INTERVAL,
  "autoPullOnBoot": true,
  "disablePush": false,
  "pullBeforePush": true,
  "autoCommitMessage": "vault backup: {{date}}",
  "commitMessage": "vault backup: {{date}}",
  "differentIntervalCommitAndPush": false
}
EOF
fi
echo "✅ プラグイン設定完了（${INTERVAL}分おきに同期）"

# --- 9. コミット＆プッシュ ---
git add .
git commit -m "Initialize Obsidian Git sync" || echo "ℹ️  コミットするものがありません。"

echo ""
echo "GitHubにプッシュします..."
if git push -u origin main; then
    echo ""
    echo "🎉 セットアップ完了！ Obsidianを再起動してください。"
else
    echo ""
    echo "⚠️  プッシュ失敗。認証設定が必要です。"
    echo ""
    echo "【macOS】"
    echo "  1. https://github.com/settings/tokens でPATを作成"
    echo "  2. git config --global credential.helper osxkeychain"
    echo "  3. git push -u origin main を再実行（パスワード欄にPATを入力）"
    echo ""
    echo "【Windows】"
    echo "  Git for Windows再インストール時にGit Credential Managerを有効にしてください。"
fi

echo ""
read -rp "Enterキーで終了..." _
