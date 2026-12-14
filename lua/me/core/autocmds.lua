local no_cursor_filetypes = { "gitcommit", "gitrebase" }
vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("me_last_cursor", { clear = true }),
    callback = function(ev)
        local ft = vim.bo[ev.buf].filetype
        if vim.tbl_contains(no_cursor_filetypes, ft) then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(ev.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("me_highlight_yank", { clear = true }),
    pattern = "*",
    callback = function()
        vim.hl.on_yank({
            higroup = "IncSearch",
            timeout = 200,
        })
    end,
})

local secret_patterns = {
    "/tmp/*",
    "/dev/shm/*",
    "/run/user/*",
    "*.gpg",
    "*.asc",
    "*.age",
}
if vim.env.TMPDIR and not vim.startswith(vim.env.TMPDIR, "/tmp") then
    table.insert(secret_patterns, vim.fs.joinpath(vim.env.TMPDIR, "*"))
end
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("me_secret_files", { clear = true }),
    pattern = secret_patterns,
    callback = function(ev)
        vim.bo[ev.buf].undofile = false
        vim.bo[ev.buf].swapfile = false
        vim.o.shada = ""
    end,
})
