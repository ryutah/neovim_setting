---
name: add-plugin
description: この Neovim 設定に lazy.nvim のプラグインを追加・設定変更・削除する手順。「○○ プラグインを入れて」「○○ の設定を変えたい」「このプラグインはもう使わない」などのときに使う。
---

# プラグインの追加・変更

## 1. プラグインの仕様を確認する

- 設定項目・必須の依存・推奨の遅延読み込み条件を、README / `doc/` で確認する。
- インストール済みなら `~/.local/share/nvim/lazy/<plugin>/` のソースを直接読む。推測で設定項目を書かない。
- 既存のプラグインと機能が重複しないか、`lua/plugins.lua` を確認する。

## 2. `lua/plugins.lua` にスペックを追加する

```lua
{
  'owner/repo',
  dependencies = { ... },
  -- 遅延読み込みできる場合は指定する
  ft = { 'go' },          -- filetype
  cmd = { 'FooOpen' },    -- コマンド
  -- vim.g.* だけを設定する場合 (読み込み前に適用される)
  init = load_config('foo'),
  -- setup() やキーマップを設定する場合 (読み込み後に実行される)
  config = load_config('foo'),
},
```

- 設定が `require('foo').setup({...})` だけなら、`opts = { ... }` で書いてもよい。その場合 `config` 関数は書かない (書くと `opts` が無視される)。
- 設定が数行を超える場合や、キーマップを含む場合は `lua/configs/<name>.lua` に分ける。ファイル名はプラグイン名を snake_case にしたもの。

## 3. キーマップの衝突を確認する

追加するキーが既に使われていないか、`lua/` と `ftplugin/` を検索して確認する。

```sh
grep -rn "'<Leader>x'" lua ftplugin
```

leader は Space。既存のプレフィックスは `<Leader>b` (buffer)、`<Leader>s` (split)、`<Leader>d` (dap)、`<Leader><Leader>` (fzf-lua)。

## 4. インストールして確認する

```sh
nvim --headless '+Lazy! install' +qa   # 未インストールのものだけ入れる (他のプラグインは更新しない)
scripts/check.sh                       # 起動エラーがないこと
```

- `Lazy! install` で `lazy-lock.json` に追加したプラグインの行が増える。他のプラグインの行が変わっていないか `git diff lazy-lock.json` で確認する。
- ft / cmd で遅延読み込みしている場合は、対象のファイルを開いた状態でも確認する (`scripts/check.sh sample.<ext>`)。

## 削除する場合

`lua/plugins.lua` のスペックと `lua/configs/<name>.lua` を消し、他のファイルから参照されていないことを `grep` で確認する。`nvim --headless '+Lazy! clean' +qa` で本体を消し、`lazy-lock.json` から該当行が消えたことを確認する。
