-- poetry で作成した仮想環境で lsp を実行できるようにするために、 python のパスを取得する
-- see:
--   - https://kitagry.github.io/blog/programmings/2021/04/pyright-vim/
--- @param root_dir string
--- @return string|nil
local function python_path(root_dir)
  local venv_python = vim.fs.joinpath(root_dir, '.venv', 'bin', 'python')
  if vim.fn.executable(venv_python) == 1 then
    return venv_python
  end

  if vim.fn.executable('poetry') ~= 1 then
    return nil
  end
  local result = vim.system({ 'poetry', 'env', 'info', '-p' }, { cwd = root_dir, text = true }):wait()
  if result.code ~= 0 then
    return nil
  end
  return vim.fs.joinpath(vim.trim(result.stdout), 'bin', 'python')
end

return require('lsp.utils').config({
  disable_format = true,
  lsp = {
    -- 起動時の cwd ではなく、LSP のルートディレクトリを基準に仮想環境を探す
    before_init = function(_, config)
      local path = python_path(config.root_dir or vim.fn.getcwd())
      -- client は config.settings の参照を保持しているので、テーブルを差し替えずにその場で書き換える
      if path and config.settings then
        config.settings.python = vim.tbl_extend('force', config.settings.python or {}, { pythonPath = path })
      end
    end,
  }
})
