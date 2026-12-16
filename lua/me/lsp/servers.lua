---@type table<string, string[]> LSP name to the tools it relies on
local servers = {
    bashls = { "shellcheck", "shfmt" },
    hledger_lsp = { "hledger-fmt" },
    html = {},
    jsonls = {},
    just = { "just" },
    lua_ls = { "stylua" },
    nixd = { "alejandra" },
    ruff = {},
    rumdl = {},
    rust_analyzer = { "cargo", "rustfmt", "cargo-clippy" },
    tombi = {},
    ty = {},
    yamlls = {},
}

local function warn_missing(exe, what)
    vim.notify(("%s not found: %s"):format(exe, what), vim.log.levels.WARN)
end

for name, tools in pairs(servers) do
    local cmd = vim.lsp.config[name].cmd
    if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
    else
        warn_missing(cmd[1], name .. " is disabled")
    end
    for _, tool in ipairs(tools) do
        if vim.fn.executable(tool) == 0 then
            warn_missing(tool, name .. " relies on it")
        end
    end
end
