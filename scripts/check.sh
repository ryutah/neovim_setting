#!/usr/bin/env bash
# headless の nvim でこの設定を読み込み、起動エラーと LSP のアタッチ状況を確認する。
#
# usage:
#   scripts/check.sh [file ...]
#
# 例:
#   scripts/check.sh                       # 起動時のエラーだけ確認
#   scripts/check.sh /tmp/x/main.go a.py   # ファイルを開いて LSP のアタッチも確認
#
# 環境変数:
#   NVIM_CHECK_TIMEOUT          全体のタイムアウト秒 (default: 120)
#   NVIM_CHECK_STARTUP_WAIT_MS  起動後に待つミリ秒 (default: 3000)
#   NVIM_CHECK_LSP_WAIT_MS      LSP のアタッチを待つミリ秒 (default: 15000)
#
# 注意: 実際の設定 (~/.config/nvim) と同じデータディレクトリを使うため、
#       未インストールのプラグインや mason パッケージがあるとインストールが走る。

set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd)

files=()
for f in "$@"; do
  files+=("$(realpath -m "$f")")
done

NVIM_CHECK_FILES=$(printf '%s\n' "${files[@]+"${files[@]}"}") \
  timeout "${NVIM_CHECK_TIMEOUT:-120}" \
  nvim --headless -c "luafile ${script_dir}/check.lua"
