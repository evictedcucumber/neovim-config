local pack = require('me.pack')

if not pack.add('ledger', 'vim-ledger', { requireable = false }) then
    return
end

vim.g.ledger_bin = 'hledger'
-- house style: amounts as `ZAR 1 234.56`, ISO dates
vim.g.ledger_default_commodity = 'ZAR'
vim.g.ledger_commodity_sep = ' '
vim.g.ledger_date_format = '%Y-%m-%d'
