---@type vim.lsp.Config
return {
    cmd = { "bash-language-server", "start" },
    filetypes = { "bash", "bats", "sh" },
    root_markers = { ".git" },
}
