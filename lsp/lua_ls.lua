---@brief
---
--- https://github.com/luals/lua-language-server

---@type vim.lsp.Config
return {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    -- a project `.luarc.json` can load a Lua plugin
    root_dir = require('me.trust').lsp_root({
        '.luarc.json',
        '.luarc.jsonc',
        '.luacheckrc',
        '.stylua.toml',
        'stylua.toml',
        'selene.toml',
        'selene.yml',
        '.git',
    }),
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            workspace = { checkThirdParty = false },
            codeLens = { enable = true },
            completion = { callSnippet = 'Replace' },
            doc = { privateName = { '^_' } },
            hint = {
                enable = true,
                setType = false,
                paramType = true,
                paramName = 'Disable',
                semicolon = 'Disable',
                arrayIndex = 'Disable',
            },
            telemetry = { enable = false },
        },
    },
}
