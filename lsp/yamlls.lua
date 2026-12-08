---@brief
---
--- https://github.com/redhat-developer/yaml-language-server

---@type vim.lsp.Config
return {
    -- not upstream's project-local `node_modules/.bin/yaml-language-server`:
    -- opening a YAML file in an untrusted repo would execute code from it
    cmd = { 'yaml-language-server', '--stdio' },
    filetypes = { 'yaml' },
    root_markers = { '.git' },
    ---@type lspconfig.settings.yamlls
    settings = {
        -- https://github.com/redhat-developer/vscode-redhat-telemetry#how-to-disable-telemetry-reporting
        redhat = { telemetry = { enabled = false } },
        -- off by default upstream
        yaml = { format = { enable = true } },
    },
    on_init = function(client)
        -- formatting is off by default upstream, so the server doesn't advertise it;
        -- force the capability so LspAttach checks see it (nvim-lspconfig#4016)
        client.server_capabilities.documentFormattingProvider = true
    end,
}
