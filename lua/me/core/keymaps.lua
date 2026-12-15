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
