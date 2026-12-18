---
name: add-lsp
description: この Neovim 設定に LSP サーバー、または efm 経由のフォーマッター・リンターを追加・変更・削除する手順。「○○ の LSP を入れて」「保存時に ○○ でフォーマットしたい」「○○ の補完が効かない」などのときに使う。
---

# LSP / フォーマッター・リンターの追加

## 1. サーバー名とデフォルト設定を確認する

- サーバー名は nvim-lspconfig の名前を使う: `~/.local/share/nvim/lazy/nvim-lspconfig/lsp/<name>.lua`
  - `cmd` / `filetypes` / `root_markers` / `settings` のデフォルト値もここで確認する。
- mason のパッケージ名との対応:
  ```sh
  nvim --headless -c 'lua io.write(vim.inspect(require("mason-lspconfig").get_mappings().lspconfig_to_package["<name>"]).."\n")' -c q
  ```
  - 対応が取れる場合は何もしなくてよい (mason-tool-installer が自動で変換する)。
  - 取れない場合は `lua/lsp/servers.lua` で `mason = '<package>'` を指定する。

## 2. 設定ファイルを作る

`lua/lsp/<name>.lua` に、`lsp.utils.config()` の戻り値を返すファイルを置く。

```lua
-- デフォルトのままでよい場合
return require('lsp.utils').config()
```

```lua
local utils = require('lsp.utils')

return utils.config({
  -- 保存時フォーマットをしない (別のツールでフォーマットする場合)
  disable_format = true,
  -- 保存直前に code action を実行する場合
  on_pre_format = function(client, bufnr)
    utils.code_action(client, bufnr, { 'source.organizeImports' })
  end,
  -- vim.lsp.Config。lspconfig のデフォルトに deep merge される
  lsp = {
    settings = { ... },
  },
})
```

- 同じ filetype に複数の LSP が付く場合、フォーマットを担当しない側は `disable_format = true` にする (例: ts_ls と biome)。
- 実行時の状況 (プロジェクトのルートなど) で値が変わる設定は、モジュール読み込み時ではなく `before_init` で決める。`config.settings` は差し替えずにその場で書き換える (`lua/lsp/pyright.lua` を参照)。

## 3. 一覧に追加する

`lua/lsp/servers.lua` に `{ name = '<name>' }` を言語ごとのコメントの下に追加する。ここに載せたものは `vim.lsp.enable` され、mason の自動インストール対象にもなる。

## 4. LSP ではないフォーマッター・リンターの場合

- efm-langserver 経由で使う: `lua/lsp/efm.lua` にツール定義を追加し、`languages` と `filetypes` の両方に登録する。
- ツール本体のインストールは `lua/configs/mason.lua` の `ensure_installed` に mason のパッケージ名で追加する。

## 5. 確認する

1. 一時ディレクトリに対象言語のサンプルファイルを作る (必要なら `go.mod` や `pyproject.toml` などのルートマーカーも)。
2. `scripts/check.sh <sample file>` を実行し、`lsp:` に追加したサーバーが出ていること、`RESULT: OK` であることを確認する。
   - 初回は mason のインストールが走るため、アタッチしない場合は時間をおいて再実行する。
3. 保存時フォーマットを確かめる場合は、headless で `:write` してファイル内容が整形されたことを確認する。
