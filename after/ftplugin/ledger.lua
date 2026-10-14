vim.keymap.set(
    'n',
    '<leader>la',
    '<cmd>call ledger#align_commodity_buffer()<CR>',
    { buffer = true, desc = 'Align [L]edger Commodities' }
)
