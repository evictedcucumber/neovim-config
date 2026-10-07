vim.wo[0][0].wrap = true
vim.wo[0][0].linebreak = true
vim.wo[0][0].colorcolumn = ''
vim.wo[0][0].number = false
vim.wo[0][0].relativenumber = false
vim.wo[0][0].signcolumn = 'no'

vim.bo.tabstop = 2
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2

-- move by screen line unless given a count (keeps `5j` with relativenumber);
-- not mapped in operator-pending mode, where gj/gk are charwise and would
-- break linewise `dj`/`yk`
vim.keymap.set({ 'n', 'x' }, 'j', function()
    return vim.v.count == 0 and 'gj' or 'j'
end, { buffer = true, expr = true, silent = true })
vim.keymap.set({ 'n', 'x' }, 'k', function()
    return vim.v.count == 0 and 'gk' or 'k'
end, { buffer = true, expr = true, silent = true })
vim.keymap.set(
    { 'n', 'x', 'o' },
    '0',
    'g0',
    { buffer = true, noremap = true, silent = true }
)
vim.keymap.set(
    { 'n', 'x', 'o' },
    '^',
    'g^',
    { buffer = true, noremap = true, silent = true }
)
vim.keymap.set(
    { 'n', 'x', 'o' },
    '$',
    'g$',
    { buffer = true, noremap = true, silent = true }
)
