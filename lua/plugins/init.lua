vim.cmd.packadd("nvim.undotree")

local ok, err = pcall(vim.pack.add, {
    "https://github.com/evictedcucumber/dracula-neovim",
    "https://github.com/evictedcucumber/harpoon",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-mini/mini.statusline",
    "https://github.com/nvim-treesitter/nvim-treesitter",
}, { confirm = false })
if not ok then
    vim.notify(tostring(err), vim.log.levels.WARN)
end

for _, mod in ipairs({
    "plugins.colourscheme",
    "plugins.treesitter",
    "plugins.harpoon",
    "plugins.fzf-lua",
    "plugins.statusline",
}) do
    local loaded, load_err = pcall(require, mod)
    if not loaded then
        vim.notify(tostring(load_err), vim.log.levels.WARN)
    end
end
