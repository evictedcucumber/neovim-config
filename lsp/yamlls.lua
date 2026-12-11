---@brief
---
--- https://github.com/redhat-developer/yaml-language-server

---@type vim.lsp.Config
return {
    -- not upstream's project-local `node_modules/.bin/yaml-language-server`:
    -- opening a YAML file in an untrusted repo would execute code from it
    cmd = { 'yaml-language-server', '--stdio' },
    filetypes = { 'yaml' },
    -- fetches schema URLs named in the file
    root_dir = require('me.trust').lsp_root({ '.git' }),
    ---@type lspconfig.settings.yamlls
    settings = {
        -- https://github.com/redhat-developer/vscode-redhat-telemetry#how-to-disable-telemetry-reporting
        redhat = { telemetry = { enabled = false } },
    },
}
