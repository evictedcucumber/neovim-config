vim.diagnostic.config({
    severity_sort = true,
    float = { source = "if_many" },
    underline = { severity = vim.diagnostic.severity.ERROR },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
        },
    },
    virtual_text = { source = "if_many", spacing = 2 },
})

local augroup = vim.api.nvim_create_augroup("me_diagnostics", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
    group = augroup,
    callback = function(ev)
        vim.diagnostic.enable(false, { bufnr = ev.buf })
    end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
    group = augroup,
    callback = function(ev)
        vim.diagnostic.enable(true, { bufnr = ev.buf })
    end,
})
