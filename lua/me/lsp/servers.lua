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
    local cmd = vim.lsp.config[name].cmd
    if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
    end
end
