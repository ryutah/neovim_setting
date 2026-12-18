-- headless の nvim で設定を読み込み、エラーの有無と LSP のアタッチ状況を確認する。
-- scripts/check.sh から呼ばれる。対象ファイルは環境変数 NVIM_CHECK_FILES (改行区切り) で受け取る。

local wait_ms = tonumber(vim.env.NVIM_CHECK_LSP_WAIT_MS) or 15000
local files = vim.split(vim.env.NVIM_CHECK_FILES or '', '\n', { trimempty = true })

local failed = false

local function out(msg)
  io.stdout:write(msg .. '\n')
end

local function check_messages(label)
  local messages = vim.api.nvim_exec2('messages', { output = true }).output
  local errors = {}
  for _, line in ipairs(vim.split(messages, '\n', { trimempty = true })) do
    if line:match('Error') or line:match('^E%d+:') or line:match('stack traceback') then
      table.insert(errors, line)
    end
  end
  if #errors > 0 then
    failed = true
    out(string.format('[NG] %s: %d error line(s) in :messages', label, #errors))
    for _, line in ipairs(errors) do
      out('     ' .. line)
    end
  else
    out(string.format('[OK] %s: no errors in :messages', label))
  end
  vim.cmd('messages clear')
end

local function run()
  check_messages('startup')

  for _, file in ipairs(files) do
    local ok, err = pcall(vim.cmd.edit, vim.fn.fnameescape(file))
    if not ok then
      failed = true
      out(string.format('[NG] %s: failed to open: %s', file, err))
    else
      local bufnr = vim.api.nvim_get_current_buf()
      -- 対象 filetype の LSP が有効化されていれば、アタッチされるまで待つ
      local expected = vim.tbl_filter(function(cfg)
        return vim.tbl_contains(cfg.filetypes or {}, vim.bo[bufnr].filetype)
      end, vim.tbl_map(function(name)
        return vim.lsp.config[name] or {}
      end, vim.tbl_keys(vim.lsp._enabled_configs or {})))

      if #expected > 0 then
        vim.wait(wait_ms, function()
          return #vim.lsp.get_clients({ bufnr = bufnr }) > 0
        end, 200)
        -- 複数の LSP がアタッチされる場合に備えて少し待つ
        vim.wait(2000)
      end

      local names = vim.tbl_map(function(c)
        return c.name
      end, vim.lsp.get_clients({ bufnr = bufnr }))
      table.sort(names)
      out(string.format('[--] %s (filetype=%s) lsp: %s', file, vim.bo[bufnr].filetype,
        #names > 0 and table.concat(names, ', ') or '(none)'))
      check_messages(file)
    end
  end

  out(failed and 'RESULT: NG' or 'RESULT: OK')
  vim.cmd(failed and 'cquit 1' or 'qall!')
end

-- 起動直後の非同期処理 (lazy.nvim / mason など) を少し待ってから確認する
vim.defer_fn(function()
  local ok, err = xpcall(run, debug.traceback)
  if not ok then
    out('[NG] check script error: ' .. tostring(err))
    vim.cmd('cquit 1')
  end
end, tonumber(vim.env.NVIM_CHECK_STARTUP_WAIT_MS) or 3000)
