---@brief
---
--- https://github.com/Freed-Wu/autotools-language-server

---@type vim.lsp.Config
return {
    cmd = { 'autotools-language-server' },
    filetypes = { 'config', 'automake', 'make' },
    root_markers = {
        'configure.ac',
        'Makefile',
        'Makefile.am',
        function(name)
            return name:match('%.mk$') ~= nil
        end,
    },
}
