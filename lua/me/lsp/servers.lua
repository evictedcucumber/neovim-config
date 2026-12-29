local servers = {
    "bashls",
    "hledger_lsp",
    "html",
    "jsonls",
    "just",
    "lua_ls",
    "nixd",
    "ruff",
    "rumdl",
    "rust_analyzer",
    "tombi",
    "ty",
    "yamlls",
}

for _, name in ipairs(servers) do
    local config = vim.lsp.config[name]
    local cmd = config.cmd
    if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
        local root_dir = config.root_dir
            or function(bufnr, on_dir)
                on_dir(vim.fs.root(bufnr, config.root_markers))
            end
        vim.lsp.config(name, {
            -- A server only starts once on_dir is called.
            root_dir = function(bufnr, on_dir)
                if not vim.b[bufnr].large_file then
                    root_dir(bufnr, on_dir)
                end
            end,
        })
        vim.lsp.enable(name)
    end
end
