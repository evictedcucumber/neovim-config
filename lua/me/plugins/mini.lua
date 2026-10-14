local pack = require('me.pack')

if not pack.add('nvim-mini', 'mini.nvim', { requireable = false }) then
    return
end

require('mini.icons').setup({})
-- serve plugins that only know nvim-web-devicons (e.g. which-key's health check)
MiniIcons.mock_nvim_web_devicons()
require('mini.ai').setup({})
require('mini.align').setup({})
require('mini.move').setup({})
require('mini.surround').setup({})
require('mini.diff').setup({})

vim.keymap.set('n', '<leader>go', function()
    require('mini.diff').toggle_overlay(0)
end, { desc = '[G]it Diff [O]verlay' })
