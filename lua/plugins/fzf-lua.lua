local fzf = require("fzf-lua")
fzf.setup()

vim.keymap.set("n", "<leader>sf", fzf.files, { desc = "Search files" })
vim.keymap.set("n", "<leader>sg", fzf.grep_project, { desc = "Grep files" })
