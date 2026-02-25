# Obsidian Git Sync Skill

Obsidian VaultをGitHubと自動同期するためのセットアップスキルです。  
Claude Code / Antigravity 対応。AIなしでもターミナルから実行可能。

## 使い方

### 1. このフォルダを配置

ダウンロードして、あなたのVaultの `.claude/skills/sync-vault/` に配置してください。

```
your-vault/
└── .claude/
    └── skills/
        └── sync-vault/   ← ここに置く
            ├── SKILL.md
            ├── scripts/
            │   └── setup.sh
            └── resources/
                ├── gitignore_template
                └── data_json_template
```

### 2. 事前準備

- [Obsidian Git](https://github.com/denolehov/obsidian-git) プラグインをObsidianのコミュニティプラグインからインストール
- [GitHub](https://github.com) で空のリポジトリを作成

### 3. セットアップ実行

**AIを使う場合（Claude Code / Antigravity）:**

> 「同期の設定をして」と一言伝えるだけ。AIがURLや同期間隔を聞いて、すべて自動で設定します。

**AIなしの場合:**

ターミナルで以下を実行：

```bash
bash .claude/skills/sync-vault/scripts/setup.sh
```

対話形式でURL・同期間隔を入力すれば完了です。

## 機能

- ✅ Git初期化 & GitHubリモート接続
- ✅ `.gitignore` 自動生成（Obsidian用）
- ✅ Obsidian Gitプラグインの自動設定（デフォルト5分おき同期）
- ✅ 起動時の自動プル
- ✅ Vault自動検出（スクリプトの配置場所を問わない）
