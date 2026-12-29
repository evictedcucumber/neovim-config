vim.cmd.packadd("nvim.undotree")

local specs = {
    "https://github.com/evictedcucumber/dracula-neovim",
    "https://github.com/evictedcucumber/harpoon",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-mini/mini.statusline",
    "https://github.com/nvim-treesitter/nvim-treesitter",
}

---Sources of the plugins in the lock file that aren't on disk.
---@return string[]
local function missing_pinned()
    local lockfile = vim.o.packlockfile
    if not vim.uv.fs_stat(lockfile) then
        return {}
    end
    local dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site/pack/core/opt")
    local lock = vim.json.decode(vim.fn.readblob(lockfile))
    local missing = {}
    for name, plugin in pairs(lock.plugins) do
        if not vim.uv.fs_stat(vim.fs.joinpath(dir, name)) then
            table.insert(missing, plugin.src)
        end
    end
    return missing
end

local ok, err = pcall(function()
    -- An empty add only installs what the lock file pins. Adding a plugin that
    -- failed there would retry it unpinned and overwrite its pin.
    vim.pack.add({}, { confirm = false })
    local missing = missing_pinned()
    if #missing > 0 then
        vim.notify(
            "Could not install these plugins, restart Neovim to retry:\n"
                .. table.concat(missing, "\n"),
            vim.log.levels.WARN
        )
    end
    vim.pack.add(
        vim.tbl_filter(function(src)
            return not vim.list_contains(missing, src)
        end, specs),
        { confirm = false }
    )
end)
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
