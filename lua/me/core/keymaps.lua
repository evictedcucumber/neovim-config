vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set("n", "n", "nzzzv", { desc = "[N]ext Search Result" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous Search Result" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll [D]own Half-Page" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll [U]p Half-Page" })

vim.keymap.set("x", "<", "<gv", { desc = "Indent Left" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent Right" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "[J]oin Line Below" })
