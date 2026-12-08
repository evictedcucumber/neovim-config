---@brief
---
--- Formatting is left to conform (`hledger-fmt`).

---@type vim.lsp.Config
return {
    cmd = { 'hledger-lsp' },
    filetypes = { 'ledger' },
    root_markers = { 'main.journal', '.git' },
    settings = {
        hledger = {
            features = { formatting = false },
            -- offer every declared account, not only ones with a balance
            completion = { accountScope = 'all' },
        },
    },
}
