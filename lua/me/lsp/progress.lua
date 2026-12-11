local spinner =
    { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }

-- LSP progress via the notifier
vim.api.nvim_create_autocmd('LspProgress', {
    group = vim.api.nvim_create_augroup('me_lsp_progress', { clear = true }),
    callback = function(ev)
        local status = vim.lsp.status()
        if status == '' then
            return
        end
        local value = ev.data.params.value
        local done = type(value) == 'table' and value.kind == 'end'
        vim.notify(status, vim.log.levels.INFO, {
            id = 'lsp_progress',
            title = 'LSP Progress',
            opts = function(notif)
                notif.icon = done and ' '
                    or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
})
