---@type vim.lsp.Config
return {
    cmd = { "hledger-lsp" },
    filetypes = { "ledger" },
    root_markers = { ".git" },
    on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
    end,
    settings = {
        hledger = {
            features = { formatting = false },
            completion = { accountScope = "all", maxResults = 100 },
            diagnostics = { accountCheck = "strict" },
        },
    },
}
