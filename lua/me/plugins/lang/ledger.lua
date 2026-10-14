local pack = require('me.pack')

if not pack.add('ledger', 'vim-ledger', { requireable = false }) then
    return
end

vim.g.ledger_bin = 'hledger'
