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
    virtual_text = { source = "if_many", spacing = 2, current_line = false },
    virtual_lines = { current_line = true },
    jump = {
        on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor" })
        end,
    },
})

local augroup = vim.api.nvim_create_augroup("me_diagnostics", { clear = true })

-- ModeChanged, unlike InsertLeave, also fires when <C-c> leaves insert mode.
vim.api.nvim_create_autocmd("ModeChanged", {
    group = augroup,
    callback = function(ev)
        local was_insert = vim.startswith(vim.v.event.old_mode, "i")
        local is_insert = vim.startswith(vim.v.event.new_mode, "i")
        if was_insert ~= is_insert then
            vim.diagnostic.enable(not is_insert, { bufnr = ev.buf })
        end
    end,
})
