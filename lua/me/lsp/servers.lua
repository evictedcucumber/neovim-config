local servers = { "lua_ls" }

for _, name in ipairs(servers) do
    local cmd = vim.lsp.config[name].cmd
    if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
    else
        vim.notify(
            ("%s not found: %s is disabled"):format(cmd[1], name),
            vim.log.levels.WARN
        )
    end
end
