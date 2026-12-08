---@brief
---
--- https://github.com/bash-lsp/bash-language-server

---@type vim.lsp.Config
return {
    cmd = { 'bash-language-server', 'start' },
    ---@type lspconfig.settings.bashls
    settings = {
        bashIde = {
            -- non-recursive, so opening a file in ~ doesn't scan all of it
            -- (upstream: `**/*@(.sh|.inc|.bash|.command)`); $GLOB_PATTERN overrides
            globPattern = vim.env.GLOB_PATTERN or '*@(.sh|.inc|.bash|.command)',
        },
    },
    filetypes = { 'bash', 'sh' },
    root_markers = { '.git' },
}
