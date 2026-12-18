--- @class lsp.utils.ConfigOpt
--- @field disable_format? boolean if disabled, format will not be applied
--- @field on_pre_format? fun(client: vim.lsp.Client, bufnr: number) callback function to be called on BufWritePre
--- @field lsp? vim.lsp.Config

local M = {}

local group = vim.api.nvim_create_augroup('lsp_on_attach', { clear = true })

--- apply code actions of the given kinds synchronously
--- @param client vim.lsp.Client
--- @param bufnr number
--- @param kinds string[]
function M.code_action(client, bufnr, kinds)
  local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
  --- @diagnostic disable-next-line: inject-field
  params.context = { only = kinds, diagnostics = {} }

  local response = client:request_sync('textDocument/codeAction', params, 1000, bufnr) or {}

  for _, action in pairs(response.result or {}) do
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

--- format current buffer with all attached clients
function M.format()
  vim.lsp.buf.format({ async = false })
end

--- generate lsp config
--- @param opts? lsp.utils.ConfigOpt
--- @return vim.lsp.Config
function M.config(opts)
  local o = opts or {}

  --- @type vim.lsp.Config
  local default_config = {
    on_attach = function(client, bufnr)
      require('lsp_signature').on_attach()

      -- nvim-treesitter のハイライトが無効になってしまうため、semanticTokensProvider を無効にする
      -- see:
      --   - https://github.com/neovim/nvim-lspconfig/issues/2481
      client.server_capabilities.semanticTokensProvider = nil

      -- 再アタッチ時に autocmd が重複しないよう、同じバッファ・クライアントの既存定義を消す
      local desc = 'lsp format on save: ' .. client.name
      for _, au in ipairs(vim.api.nvim_get_autocmds({ group = group, buffer = bufnr, event = 'BufWritePre' })) do
        if au.desc == desc then
          vim.api.nvim_del_autocmd(au.id)
        end
      end

      vim.api.nvim_create_autocmd('BufWritePre', {
        group = group,
        buffer = bufnr,
        desc = desc,
        callback = function()
          if o.on_pre_format then
            o.on_pre_format(client, bufnr)
          end
          if not o.disable_format and client:supports_method('textDocument/formatting', bufnr) then
            -- 自分自身でのみフォーマットする（disable_format なクライアントで整形されたり、二重に整形されるのを防ぐ）
            vim.lsp.buf.format({ async = false, bufnr = bufnr, id = client.id })
          end
        end,
      })
    end
  }

  return vim.tbl_deep_extend('force', default_config, o.lsp or {})
end

return M
