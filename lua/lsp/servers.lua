--- @class lsp.Server
--- @field name string name of lsp (also the module name under `lua/lsp/`)
--- @field mason? string alias name for mason.nvim package

--- 有効化する LSP の一覧。
--- 設定は `lua/lsp/<name>.lua` に置く。mason-tool-installer からも参照される。
--- @type lsp.Server[]
return {
  -- golang
  { name = 'gopls' },
  { name = 'golangci_lint_ls' },

  -- ts/js
  { name = 'biome' },
  { name = 'ts_ls' },
  { name = 'astro' },
  { name = 'eslint' },

  -- deno
  { name = 'denols' },

  -- json
  { name = 'jsonls' },

  -- python
  { name = 'pyright' },
  { name = 'ruff' },

  -- lua
  { name = 'lua_ls' },

  -- rust
  { name = 'rust_analyzer' },

  -- yaml
  { name = 'yamlls' },

  -- terraform
  { name = 'terraformls' },

  -- bash
  { name = 'bashls' },

  -- docker
  { name = 'dockerls' },

  -- efm
  { name = 'efm' },

  -- toml
  { name = 'taplo' },
}
