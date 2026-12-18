local bin_dir = vim.fs.joinpath(vim.fn.stdpath('data'), 'custom', 'bin')
local plantuml_jar_path = vim.fs.joinpath(bin_dir, 'plantuml.jar')

vim.g.plantuml_jar_path = plantuml_jar_path

--- Get the latest stable PlantUML version (e.g. "v1.2026.10") from GitHub releases
--- @return string|nil
local function get_latest_stable_plantuml_version()
  local response = require('plenary.curl').get('https://api.github.com/repos/plantuml/plantuml/releases', {
    query = { per_page = 10 },
    timeout = 300000,
  })
  if response.status ~= 200 then
    return nil
  end

  for _, release in ipairs(vim.json.decode(response.body) or {}) do
    -- jar ファイルが含まれる release のみ対象とするために、tag_name に snapshot / native が含まれていないものを返す
    if not release.tag_name:find('snapshot') and not release.tag_name:find('native') then
      return release.tag_name
    end
  end
end

local function install_plantuml()
  vim.print('Installing plantuml...')

  local version = get_latest_stable_plantuml_version()
  if not version then
    vim.notify('Failed to get the latest plantuml version', vim.log.levels.ERROR)
    return
  end

  local url = string.format(
    'https://github.com/plantuml/plantuml/releases/download/%s/plantuml-%s.jar',
    version,
    version:sub(2)
  )
  vim.print(url)

  vim.fn.mkdir(bin_dir, 'p')
  require('plenary.curl').get(url, {
    output = plantuml_jar_path,
    timeout = 300000,
  })

  vim.print('Installed plantuml ' .. version)
end

--- @param name string
--- @param cmd string[]
local function install_by_command(name, cmd)
  vim.print('Installing ' .. name .. '...')
  -- コマンドが存在しない場合 vim.system はエラーを投げるので pcall する
  local ok, result = pcall(function()
    return vim.system(cmd, { text = true }):wait()
  end)
  if not ok or result.code ~= 0 then
    local reason = ok and result.stderr or tostring(result)
    vim.notify('Failed to install ' .. name .. ':\n' .. (reason or ''), vim.log.levels.ERROR)
    return
  end
  vim.print('Installed ' .. name)
end

local function install_tools()
  install_plantuml()
  install_by_command('gotests', { 'go', 'install', 'github.com/cweill/gotests/gotests@latest' })
  install_by_command('treesitter-cli', { 'cargo', 'install', 'tree-sitter-cli' })
  install_by_command('swagger-ui-watcher', { 'npm', 'install', '-g', 'swagger-ui-watcher' })
end

vim.api.nvim_create_user_command('UpdateTools', install_tools, {})
