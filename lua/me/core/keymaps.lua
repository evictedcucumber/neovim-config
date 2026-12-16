vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set("n", "n", "nzzzv", { desc = "Next Search Result" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous Search Result" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll Down Half-Page" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll Up Half-Page" })

vim.keymap.set("x", "<", "<gv", { desc = "Indent Left" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent Right" })

vim.keymap.set("n", "J", function()
    local view = vim.fn.winsaveview()
    vim.cmd("normal! " .. vim.v.count1 .. "J")
    vim.fn.winrestview(view)
end, { desc = "Join Lines Below" })

vim.keymap.set(
    { "n", "x" },
    "<leader>y",
    '"+y',
    { desc = "[Y]ank Selection to Clipboard" }
)
vim.keymap.set("n", "<leader>Y", '"+Y', { desc = "[Y]ank Line to Clipboard" })
vim.keymap.set(
    { "n", "x" },
    "<leader>p",
    '"+p',
    { desc = "[P]aste from Clipboard" }
)

-- Formatting lives in the LSP where it can; a formatter the LSP can't run is
-- set as 'formatprg' in after/ftplugin, only if it formats a range for `gq`.
-- Without either, trailing whitespace and blank lines go and line endings
-- become the OS default: CRLF on Windows, LF elsewhere (WSL included).
vim.keymap.set("n", "<leader>f", function()
    local bufnr = vim.api.nvim_get_current_buf()
    if vim.bo[bufnr].buftype ~= "" then
        return
    end
    local method = "textDocument/formatting"
    if #vim.lsp.get_clients({ bufnr = bufnr, method = method }) > 0 then
        vim.lsp.buf.format({ bufnr = bufnr })
        return
    end

    local prg = vim.bo[bufnr].formatprg
    if prg == "" then
        local view = vim.fn.winsaveview()
        vim.cmd([[keeppatterns %s/\s\+$//e]])
        vim.cmd([[keeppatterns %s/\n\+\%$//e]])
        vim.bo[bufnr].fileformat = vim.fn.has("win32") == 1 and "dos" or "unix"
        vim.fn.winrestview(view)
        return
    end
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, true)
    local result = vim.system({ vim.o.shell, vim.o.shellcmdflag, prg }, {
        stdin = lines,
        text = true,
    }):wait()
    if result.code ~= 0 then
        vim.notify(result.stderr or result.stdout, vim.log.levels.ERROR)
        return
    end
    local formatted = vim.split(result.stdout:gsub("\n$", ""), "\n")
    if vim.deep_equal(formatted, lines) then
        return
    end
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, true, formatted)
    vim.fn.winrestview(view)
end, { desc = "[F]ormat File" })
