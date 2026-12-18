# AGENTS.md

個人用の Neovim 設定 (Lua, プラグイン管理は lazy.nvim)。AI エージェント (Claude Code / Antigravity など) 共通の作業ガイド。

## 最初に知っておくこと

- **このリポジトリは `~/.config/nvim` にシンボリックリンクされている「本番の設定」**。ファイルを編集した瞬間に、ユーザーが次に起動する Neovim に反映される。壊れた状態で作業を終えない。
- 対象は Neovim 0.12 系 (`nvim --version` で確認)。`vim.lsp.config` / `vim.lsp.enable` などの新しい API を前提にしている。
- 実行環境は WSL2。`reg.exe` (Windows のテーマ判定) や `explorer.exe` (ブラウザ起動) を使う箇所がある。
- プラグインの実装・ドキュメントは `~/.local/share/nvim/lazy/<plugin>/` にある。**API や設定項目は推測せず、ここのソースと `doc/` を読んで確認する**。

## ディレクトリ構成

| パス | 役割 |
|---|---|
| `init.lua` | 各モジュールを読み込む順序だけを定義 |
| `lua/base.lua` / `keymap.lua` / `filetype.lua` / `colorscheme.lua` | 基本オプション・キーマップ・filetype・配色 |
| `lua/command.lua` | ユーザーコマンド (`:UpdateTools` など外部ツールのインストール) |
| `lua/plugins.lua` | lazy.nvim のプラグイン定義 |
| `lua/configs/<plugin>.lua` | プラグインごとの設定 (`plugins.lua` の `load_config('<name>')` から読む) |
| `lua/lsp/servers.lua` | 有効化する LSP の一覧 (mason の自動インストール対象にもなる) |
| `lua/lsp/<server>.lua` | LSP ごとの設定 (`require('lsp.utils').config({...})` を返す) |
| `lua/lsp/utils.lua` | LSP 共通処理 (保存時フォーマット、code action) |
| `lua/utils/` | 汎用ユーティリティ |
| `ftplugin/` / `syntax/` / `snippets/` | filetype 別設定・シンタックス・snipmate 形式のスニペット |
| `configs/home/` | ホームディレクトリにリンクする各種ツール設定 (`scripts/setup.sh` が配置) |
| `lazy-lock.json` | プラグインのバージョン固定 |
| `.claude/skills/<name>/SKILL.md` | エージェント用の skill (定型作業の手順)。Antigravity には `.agents/skills.json` 経由で同じものを読ませている |

## コーディング規約

- インデントはスペース 2 (`.editorconfig` に従う)。コメントは日本語でよい。
- `require` はドット区切り (`require('lsp.utils')`)。スラッシュ区切りは別モジュール扱いになり二重読み込みの原因になるため使わない。
- モジュールは `local M = {} ... return M` の形にする (即時実行関数で包まない)。
- プラグイン設定は `lua/configs/<name>.lua` に置き、`plugins.lua` から `load_config('<name>')` で読む。
  - `vim.g.*` を設定するだけのもの → `init = load_config(...)` (プラグイン読み込み前に適用される)
  - `require('xxx').setup()` やキーマップ → `config = load_config(...)`
  - lazy.nvim の `opts` と `config = function() ... end` を併用しない (`config` 関数は `opts` を受け取らないと無視される)。
- LSP の追加・変更は `.claude/skills/add-lsp/SKILL.md`、プラグインの追加は `.claude/skills/add-plugin/SKILL.md` の手順に従う。

## 検証

変更後は必ず headless 起動で確認する。ユーザーに「再起動して確認して」と丸投げしない。

```sh
scripts/check.sh                       # 起動時のエラー確認
scripts/check.sh path/to/main.go a.py  # ファイルを開き、LSP のアタッチとエラーも確認
```

- 出力の `RESULT: OK` / `RESULT: NG` と終了コードで判定する。
- 確認用のファイルはリポジトリ外 (一時ディレクトリ) に作る。
- 保存時フォーマットなど特定の挙動を確かめたい場合は、`nvim --headless -c 'lua ...'` で該当処理を直接呼び、結果をファイルに書き出して確認する。
- **`lua-language-server --check` でプラグインディレクトリ (`~/.local/share/nvim/lazy`) をライブラリに含めない**。メモリを使い切って PC がフリーズした実績がある。

## やってはいけないこと / 確認が必要なこと

- `:Lazy update` / `:Lazy sync` / `:MasonUpdate` などプラグイン・ツールの一括更新は、ユーザーの指示なしに実行しない (`lazy-lock.json` が変わる)。
- `lazy-lock.json` の差分は、プラグイン追加・更新の意図があるときだけコミットに含める。
- AI エージェント系プラグイン (codecompanion など) の動作確認で、実際にプロンプトを送ると利用枠を消費する。セッション作成までで確認するか、事前にユーザーに確認する。
- `~/.local/share/nvim/` 配下 (プラグイン本体・mason パッケージ) は直接編集しない。

## ハマりどころ (過去に実際に踏んだもの)

- `vim.fn.executable()` / `vim.fn.has()` などは `0` を返しても Lua では真になる。必ず `== 1` で比較する。
- LSP の `before_init` で `config.settings` を別テーブルに差し替えても、クライアントには反映されない (クライアントは元のテーブルの参照を保持している)。その場で書き換える。
- 保存時フォーマットは `vim.lsp.buf.format({ id = client.id })` のようにクライアントを限定する。限定しないと `disable_format` の LSP でも整形され、複数 LSP で二重に走る。
- codecompanion の `claude_code` アダプタは、`CLAUDE_CODE_OAUTH_TOKEN` が未設定だと変数名の文字列そのものをトークンとして渡し、`Authentication required` になる (`plugins.lua` で対処済み)。
- headless 起動直後は mason のインストールが非同期で進行中のことがある。`is_installed()` ではなく実行ファイルの存在と `is_installing()` で完了を待つ。
- プラグインの不具合調査は `.claude/skills/troubleshoot-plugin/SKILL.md` の手順で、ログ確認 → 再現 → 修正の順に進める。
