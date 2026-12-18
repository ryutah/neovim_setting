local M = {}

local cache = {}

--- check if the current system is WSL2
--- @return boolean
function M.is_wsl2()
  if cache.is_wsl2 == nil then
    cache.is_wsl2 = vim.uv.os_uname().release:lower():find('microsoft') ~= nil
  end
  return cache.is_wsl2
end

-- check if the current system is using light theme
-- see
--   - https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/reg-query
--   - https://stackoverflow.com/questions/53961305/how-to-get-data-from-a-registry-key-value-via-command-line
--   - https://www7390uo.sakura.ne.jp/wordpress/archives/1359
--- @return boolean
function M.is_apps_use_light_theme()
  if cache.is_apps_use_light_theme == nil then
    local ok, result = pcall(function()
      return vim.system({
        'reg.exe', 'query',
        [[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize]],
        '/v', 'AppsUseLightTheme',
      }, { text = true }):wait()
    end)
    -- 出力例: "    AppsUseLightTheme    REG_DWORD    0x1"
    cache.is_apps_use_light_theme = ok
        and result.code == 0
        and result.stdout:match('AppsUseLightTheme%s+REG_DWORD%s+0x1%f[%X]') ~= nil
  end
  return cache.is_apps_use_light_theme
end

--- WSL2 上で Windows がライトテーマかどうか
--- @return boolean
function M.is_light_theme()
  return M.is_wsl2() and M.is_apps_use_light_theme()
end

return M
