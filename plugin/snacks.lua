local pack = require('pack')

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
    -- render-markdown handles LaTeX math; snacks rendering it too conflicts
    image = { enabled = true, math = { enabled = false } },
    notifier = { enabled = true },
})

-- LSP progress via the notifier, replacing fidget.nvim
vim.api.nvim_create_autocmd('LspProgress', {
    group = vim.api.nvim_create_augroup('me_lsp_progress', { clear = true }),
    callback = function(ev)
        local spinner = {
            '⠋',
            '⠙',
            '⠹',
            '⠸',
            '⠼',
            '⠴',
            '⠦',
            '⠧',
            '⠇',
            '⠏',
        }
        vim.notify(vim.lsp.status(), 'info', {
            id = 'lsp_progress',
            title = 'LSP Progress',
            opts = function(notif)
                notif.icon = ev.data.params.value.kind == 'end' and ' '
                    or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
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

-- toggles
local toggle = require('snacks').toggle
toggle.inlay_hints():map('<leader>uh')
toggle.diagnostics():map('<leader>ud')
toggle
    .new({
        name = 'Format on Save (global)',
        get = function()
            return not vim.g.disable_autoformat
        end,
        set = function(state)
            vim.g.disable_autoformat = not state
        end,
    })
    :map('<leader>uf')
toggle
    .new({
        name = 'Format on Save (buffer)',
        get = function()
            return not vim.b.disable_autoformat
        end,
        set = function(state)
            vim.b.disable_autoformat = not state
        end,
    })
    :map('<leader>uF')
