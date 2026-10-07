local pack = require('pack')

if not pack.add('ledger', 'vim-ledger', { requireable = false }) then
    return
end

vim.g.ledger_bin = 'hledger'

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('me_ledger', { clear = true }),
    pattern = 'ledger',
    callback = function(ev)
        vim.keymap.set(
            'n',
            '<leader>la',
            '<cmd>call ledger#align_commodity_buffer()<CR>',
            { buffer = ev.buf, desc = 'Align [L]edger Commodities' }
        )
    end,
})
