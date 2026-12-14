vim.pack.add({
    "https://github.com/evictedcucumber/dracula-neovim",
    "https://github.com/echasnovski/mini.icons",
    "https://github.com/nvim-treesitter/nvim-treesitter",
}, { confirm = false })

require("plugins.colourscheme")
require("plugins.icons")
require("plugins.treesitter")
