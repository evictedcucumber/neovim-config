---@type vim.lsp.Config
return {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },
    root_markers = { ".git" },
    -- The server only offers formatting when the client asks for it.
    init_options = { provideFormatter = true },
}
