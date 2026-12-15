---@type table<string, string> LSP name to the formatter it relies on
local servers = {
    lua_ls = "stylua",
    nixd = "alejandra",
}

local function warn_missing(exe, what)
    vim.notify(("%s not found: %s"):format(exe, what), vim.log.levels.WARN)
end

for name, formatter in pairs(servers) do
    local cmd = vim.lsp.config[name].cmd
    if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
    else
        warn_missing(cmd[1], name .. " is disabled")
    end
    if vim.fn.executable(formatter) == 0 then
        warn_missing(formatter, "formatting with it will fail")
    end
end
