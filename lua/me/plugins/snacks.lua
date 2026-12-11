local pack = require('me.pack')

if not pack.add('folke', 'snacks.nvim') then
    return
end

local exclude = {
    '**/*.lock',
    '**/build/',
    '**/.cache/',
    '**/target/',
    '**/.trash/',
    '**/.direnv/',
}
require('snacks').setup({
    picker = {
        layout = { preset = 'ivy' },
        matcher = { cwd_bonus = true, frecency = true },
        sources = {
            grep = { hidden = true, exclude = exclude },
            files = { hidden = true, exclude = exclude },
        },
    },
    explorer = { replace_netrw = true },
    -- skip treesitter/LSP/etc. on files > 1.5MB or with very long lines
    bigfile = { enabled = true },
    indent = { animate = { enabled = false } },
    quickfile = { enabled = true },
    input = { enabled = true },
    -- doc rendering would fetch remote images named in markdown; render-markdown
    -- handles LaTeX math
    image = {
        enabled = true,
        doc = { enabled = false },
        math = { enabled = false },
    },
    notifier = { enabled = true },
})

vim.keymap.set('n', '-', function()
    require('snacks').explorer.open()
end, { desc = 'Open File Explorer' })

vim.keymap.set('n', '<leader>sf', function()
    require('snacks').picker.files()
end, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>sg', function()
    require('snacks').picker.grep()
end, { desc = '[S]earch [G]rep' })
vim.keymap.set('n', '<leader>sh', function()
    require('snacks').picker.help()
end, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sk', function()
    require('snacks').picker.keymaps()
end, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sb', function()
    require('snacks').picker.buffers()
end, { desc = '[S]earch [B]uffers' })
vim.keymap.set('n', '<leader>sd', function()
    require('snacks').picker.diagnostics()
end, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', function()
    require('snacks').picker.resume()
end, { desc = '[S]earch [R]esume' })
vim.keymap.set('n', '<leader>s.', function()
    require('snacks').picker.recent()
end, { desc = '[S]earch Recent Files' })
vim.keymap.set({ 'n', 'x' }, '<leader>sw', function()
    require('snacks').picker.grep_word()
end, { desc = '[S]earch Current [W]ord' })
vim.keymap.set('n', '<leader>su', function()
    require('snacks').picker.undo()
end, { desc = '[S]earch [U]ndo History' })
vim.keymap.set('n', '<leader>gs', function()
    require('snacks').picker.git_status()
end, { desc = '[G]it [S]tatus' })
vim.keymap.set('n', '<leader>gl', function()
    require('snacks').picker.git_log()
end, { desc = '[G]it [L]og' })

local toggle = require('snacks').toggle
toggle.inlay_hints():map('<leader>uh')
toggle.diagnostics():map('<leader>ud')
