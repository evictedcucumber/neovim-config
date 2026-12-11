--- @brief
---
--- https://github.com/PowerShell/PowerShellEditorServices
---
--- `bundle_path` is set in lua/me/lsp/servers.lua.

---@type vim.lsp.Config
return {
    cmd = function(dispatchers)
        local temp_path = vim.fn.stdpath('cache')
        local bundle_path = vim.lsp.config.powershell_es.bundle_path

        local shell = vim.lsp.config.powershell_es.shell or 'pwsh'

        local command_fmt =
            [[& '%s/PowerShellEditorServices/Start-EditorServices.ps1' -BundledModulesPath '%s' -LogPath '%s/powershell_es.log' -SessionDetailsPath '%s/powershell_es.session.json' -FeatureFlags @() -AdditionalModules @() -HostName nvim -HostProfileId 0 -HostVersion 1.0.0 -Stdio -LogLevel Normal]]
        -- single-quoted PowerShell strings escape ' as ''
        local function q(path)
            return (path:gsub("'", "''"))
        end
        local command = command_fmt:format(
            q(bundle_path),
            q(bundle_path),
            q(temp_path),
            q(temp_path)
        )
        local cmd = { shell, '-NoLogo', '-NoProfile', '-Command', command }

        return vim.lsp.rpc.start(cmd, dispatchers)
    end,
    filetypes = { 'ps1' },
    -- loads custom rule modules named in the project's PSScriptAnalyzerSettings
    root_dir = require('me.trust').lsp_root({
        'PSScriptAnalyzerSettings.psd1',
        '.git',
    }),
}
