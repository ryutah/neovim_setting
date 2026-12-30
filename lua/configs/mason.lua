local M = {}

function M.setup()
  local ensure_installed = {
    'tree-sitter-cli', -- used by nvim-treesitter (パーサーのビルド)

    -- daps
    'delve',
    'debugpy',

    -- formatters
    'prettierd',
    'sql-formatter',
    'shfmt',
    'buf', -- also use as linter

    -- linters
    'sqlfluff',
    'tflint',
    'markdownlint',
    'hadolint',
    'golangci-lint',

    -- ai agents
    'claude-agent-acp', -- used by codecompanion.nvim (claude_code adapter)
  }

  for _, server in ipairs(require('lsp.servers')) do
    table.insert(ensure_installed, server.mason or server.name)
  end

  require('mason').setup()
  require('mason-tool-installer').setup({
    ensure_installed = ensure_installed,
    auto_update = false,
    run_on_start = true,
  })
  require("mason-lspconfig").setup()
end

return M
