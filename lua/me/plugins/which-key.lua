local pack = require('me.pack')

if not pack.add('folke', 'which-key.nvim') then
    return
end

require('which-key').setup({
    preset = 'helix',
    win = { wo = { winblend = 0 } },
    icons = { mappings = true },
    spec = {
        { '<leader>c', group = '[C]ode' },
        { '<leader>g', group = '[G]it' },
        { '<leader>s', group = '[S]earch' },
        { '<leader>u', group = 'Toggle' },
    },
})
