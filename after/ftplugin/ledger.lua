-- diagnostics from the ledger's checks on open and save (see lua/me/ledger.lua)
local ledger = require('me.ledger')
local bufnr = vim.api.nvim_get_current_buf()
local root = ledger.root(bufnr)
if root then
    ledger.attach(bufnr, root)
end
