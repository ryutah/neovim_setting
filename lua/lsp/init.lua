local utils = require('lsp.utils')
local servers = require('lsp.servers')

local function setup_lsps()
  local names = {}

  for _, server in ipairs(servers) do
    vim.lsp.config(server.name, require('lsp.' .. server.name))
    table.insert(names, server.name)
  end

  vim.lsp.enable(names)
end

local function setup_diagnostic()
  -- refs: https://smarttech101.com/nvim-lsp-diagnostics-keybindings-signs-virtual-texts
  vim.diagnostic.config({
    virtual_lines = false, -- turn off because it is noisy
    float = true,
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = '',
        [vim.diagnostic.severity.WARN] = '',
        [vim.diagnostic.severity.HINT] = '',
        [vim.diagnostic.severity.INFO] = '',
      },
      numhl = {
        [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
        [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
        [vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
        [vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
      }
    }
  })

  -- see: https://xbgneb0083.hatenablog.com/entry/2022_6_12_avoid_conflict_lsp_hover if you want to use hover
  -- e.g.
  --   vim.api.nvim_create_autocmd('LspAttach', {
  --     callback = function()
  --       local diagnostic_hover_augroup_name = "lspconfig-diagnostic"
  --       vim.api.nvim_create_augroup(diagnostic_hover_augroup_name, { clear = true })
  --       vim.api.nvim_create_autocmd({ "CursorHold" }, {
  --         group = diagnostic_hover_augroup_name,
  --         callback = function()
  --           vim.diagnostic.open_float()
  --         end
  --       })
  --     end
  --   })
end

local function setup_keymaps()
  -- see also configs/fzf_lua.lua
  vim.keymap.set('n', '<Leader>e', vim.diagnostic.open_float)

  vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
      -- enable lsp completion triggered by <c-x><c-o>
      vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

      local opts = { buffer = ev.buf }
      vim.keymap.set('n', '<Leader>D', vim.lsp.buf.type_definition, opts)
      vim.keymap.set('n', '<Leader>rn', vim.lsp.buf.rename, opts)
      vim.keymap.set('n', '<Leader>f', utils.format, opts)
    end
  })
end

setup_lsps()
setup_diagnostic()
setup_keymaps()
