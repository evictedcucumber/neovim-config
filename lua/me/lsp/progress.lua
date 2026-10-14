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
        vim.notify(vim.lsp.status(), vim.log.levels.INFO, {
            id = 'lsp_progress',
            title = 'LSP Progress',
            opts = function(notif)
                notif.icon = ev.data.params.value.kind == 'end' and ' '
                    or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
})
