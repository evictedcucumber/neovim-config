-- diagnostics from the ledger's checks on open and save (see lua/me/ledger.lua)
local root = vim.fs.root(0, 'main.journal')
if root and vim.fn.executable('hledger') == 1 then
    require('me.ledger').attach(vim.api.nvim_get_current_buf(), root)
end
