vim.keymap.set('n', 'n', 'nzzzv', { desc = '[N]ext Search Result' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous Search Result' })

vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll [D]own Half-Page' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll [U]p Half-Page' })

vim.keymap.set('x', '<', '<gv', { desc = 'Indent Left' })
vim.keymap.set('x', '>', '>gv', { desc = 'Indent Right' })

vim.keymap.set('n', 'J', function()
    local count = vim.v.count > 0 and vim.v.count or ''
    return 'mz' .. count .. 'J`z'
end, { expr = true, desc = '[J]oin Line Below' })

-- clipboard; `x` rather than `v` so these don't fire in select mode (snippet
-- placeholders), where typing `<leader>` (space) should insert text
vim.keymap.set(
    { 'n', 'x' },
    '<leader>y',
    '"+y',
    { desc = '[Y]ank Selection to Clipboard' }
)
vim.keymap.set('n', '<leader>Y', '"+Y', { desc = '[Y]ank Line to Clipboard' })
vim.keymap.set(
    { 'n', 'x' },
    '<leader>p',
    '"+p',
    { desc = '[P]aste from Clipboard' }
)
