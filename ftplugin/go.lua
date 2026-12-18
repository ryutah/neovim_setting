-- foo.go <-> foo_test.go を切り替える
local function toggle_test()
  local path = vim.api.nvim_buf_get_name(0)
  local target = path:match('_test%.go$') and path:gsub('_test%.go$', '.go') or path:gsub('%.go$', '_test.go')

  if vim.fn.filereadable(target) == 1 then
    vim.cmd.edit(vim.fn.fnameescape(target))
  end
end

vim.api.nvim_buf_create_user_command(0, 'GoToggleTest', toggle_test, {})
