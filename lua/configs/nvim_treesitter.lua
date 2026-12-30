-- =============================================================================
-- 1. nvim-treesitter (main ブランチ仕様) の設定
-- =============================================================================
local ts = require('nvim-treesitter')

-- パーサーの一括指定と自動インストール
local function install_parsers()
  ts.install({
    'comment',
    'markdown_inline',
  })
end

-- パーサーのビルドには tree-sitter CLI が必要。CLI は mason が起動後に非同期で入れるため、
-- 初回起動時などまだ無い場合は、mason のインストール完了を待ってから実行する
if vim.fn.executable('tree-sitter') == 1 then
  install_parsers()
else
  require('mason-registry'):on('package:install:success', vim.schedule_wrap(function(pkg)
    if pkg.name == 'tree-sitter-cli' then
      install_parsers()
    end
  end))
end

-- =============================================================================
-- 2. ハイライト & インデントの有効化設定 (安全な pcall 方式)
-- =============================================================================
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    -- パーサーが無いファイルタイプでは失敗するので pcall で握りつぶす
    pcall(vim.treesitter.start, ev.buf)
    -- インデントも treesitter にする場合は、成功時に以下を設定する
    --   vim.bo[ev.buf].indentexpr = "v:lua.vim.treesitter.indentexpr()"
  end,
})


-- =============================================================================
-- 3. nvim-treesitter-context の設定
-- =============================================================================
require('treesitter-context').setup({
  max_lines = 5,
})
