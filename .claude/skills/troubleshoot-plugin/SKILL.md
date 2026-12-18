---
name: troubleshoot-plugin
description: この Neovim 設定でプラグインや LSP がエラーを出す・期待どおりに動かないときの調査手順。ユーザーがエラーメッセージやログを貼ってきたとき、「○○ が動かない」「○○ でエラーが出る」と言われたときに使う。
---

# プラグイン・LSP の不具合調査

推測で設定を直さない。**ログで観測 → 再現 → 原因特定 → 修正 → 同じ方法で再確認** の順に進める。

## 1. ログを集める

| 対象 | 場所 |
|---|---|
| Neovim 本体・`vim.notify` | `:messages`、`~/.local/state/nvim/nvim.log` |
| LSP | `~/.local/state/nvim/lsp.log` (`:LspLog`)、`:checkhealth vim.lsp` |
| mason | `~/.local/state/nvim/mason.log` |
| codecompanion | `~/.local/state/nvim/codecompanion.log` |
| その他のプラグイン | `~/.local/state/nvim/` 配下、または `:checkhealth <plugin>` |

- ログのタイムスタンプを `date` と照らし合わせ、ユーザーが報告した時刻のものを見る。
- ログレベルが低くて情報が足りない場合は、headless の再現時だけ一時的に上げる。設定ファイルのログレベルを変えたまま終わらない。

## 2. プラグインのソースで原因を探す

- エラーメッセージの文字列で `~/.local/share/nvim/lazy/<plugin>/` を検索し、どこで出ているかを特定する。
- 設定値がどう解釈されるか (デフォルト値、環境変数の展開、`opts` のマージなど) をソースで確認する。

## 3. 再現する

ユーザーに試してもらう前に、自分で再現する。

- **Neovim の中で**: `nvim --headless -c 'lua ...'` でプラグインの内部 API を直接呼び、結果をファイルに書き出して確認する。
  ```sh
  nvim --headless -c 'lua vim.defer_fn(function()
    local out = {}
    -- 調べたい処理
    vim.fn.writefile(out, "/tmp/.../result.txt"); vim.cmd("qa!")
  end, 2000)'
  ```
- **Neovim の外で**: 外部プロセス (LSP サーバー、ACP エージェントなど) は、stdio に JSON-RPC を直接流して単体で挙動を確かめる。Neovim 側の問題か外部プロセス側の問題かを切り分ける。
- 利用料や外部 API の呼び出しが発生する再現 (AI エージェントへのプロンプト送信など) は、ユーザーに確認してから行う。認証エラーの再現のように課金されないものはそのまま行ってよい。
- 長時間・大量メモリを使う処理には `timeout` と `ulimit -v` を付ける。

## 4. 修正する

- プラグイン本体 (`~/.local/share/nvim/lazy/`) は編集しない。この設定リポジトリ側で回避する。
- 回避策には、**なぜそうしているか** (どのような条件で何が起きるか) をコメントで残す。
- 新しく得た知見で、今後も踏みそうなものは `AGENTS.md` の「ハマりどころ」に追記する。

## 5. 再確認と報告

- 原因の再現に使ったのと同じ方法で、修正後に解消したことを確認する。
- `scripts/check.sh` で他に影響がないことを確認する。
- 起動中の Neovim に状態が残る場合 (環境変数の汚染、読み込み済みのモジュールなど) は、再起動が必要なことをユーザーに伝える。
