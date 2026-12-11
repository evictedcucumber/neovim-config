---@brief
---
--- https://taplo.tamasfe.dev/cli/usage/language-server.html

---@type vim.lsp.Config
return {
    cmd = { 'taplo', 'lsp', 'stdio' },
    filetypes = { 'toml' },
    -- fetches schema URLs named in the file
    root_dir = require('me.trust').lsp_root({
        '.taplo.toml',
        'taplo.toml',
        '.git',
    }),
}
