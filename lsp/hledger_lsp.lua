---@type vim.lsp.Config
return {
    cmd = { "hledger-lsp" },
    filetypes = { "ledger" },
    root_markers = { ".git" },
    -- hledger-fmt formats instead, through 'formatprg' in after/ftplugin.
    on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
    end,
    settings = {
        hledger = { features = { formatting = false } },
    },
}
