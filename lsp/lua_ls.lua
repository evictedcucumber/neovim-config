local root_markers = {
    { ".emmyrc.json", ".luarc.json", ".luarc.jsonc" },
    {
        ".luacheckrc",
        ".stylua.toml",
        "stylua.toml",
        "selene.toml",
        "selene.yml",
    },
    { ".git" },
}

---@type vim.lsp.Config
return {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_dir = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, root_markers)
        for _, name in ipairs(root_markers[1]) do
            local path = root and vim.fs.joinpath(root, name)
            if path and vim.uv.fs_stat(path) and not vim.secure.read(path) then
                return
            end
        end
        on_dir(root)
    end,
    on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
        local root = client.workspace_folders
            and client.workspace_folders[1].name
        if not root or not vim.uv.fs_stat(root .. "/lua") then
            return
        end
        client.config.settings.Lua =
            vim.tbl_deep_extend("force", client.config.settings.Lua, {
                runtime = {
                    version = "LuaJIT",
                    path = { "lua/?.lua", "lua/?/init.lua" },
                },
                workspace = {
                    checkThirdParty = false,
                    library = { vim.env.VIMRUNTIME },
                },
            })
    end,
    settings = {
        Lua = {
            format = { enable = false },
            hint = { enable = true, semicolon = "Disable" },
        },
    },
}
