---@brief
---
--- https://github.com/microsoft/pyright
---
--- `pyright`, a static type checker and language server for python
---
--- Tagged hints (unreachable/unused/deprecated) are disabled as too noisy: https://github.com/neovim/neovim/issues/30444

local function set_python_path(command)
    local path = command.args
    local clients = vim.lsp.get_clients({
        bufnr = vim.api.nvim_get_current_buf(),
        name = 'pyright',
    })
    for _, client in ipairs(clients) do
        if client.settings then
            client.settings.python = vim.tbl_deep_extend(
                'force',
                client.settings.python or {},
                { pythonPath = path }
            )
        else
            client.config.settings = vim.tbl_deep_extend(
                'force',
                client.config.settings or {},
                { python = { pythonPath = path } }
            )
        end
        client:notify('workspace/didChangeConfiguration', { settings = nil })
    end
end

---@type vim.lsp.Config
return {
    cmd = { 'pyright-langserver', '--stdio' },
    filetypes = { 'python' },
    -- runs the project's python to find search paths
    root_dir = require('me.trust').lsp_root({
        'pyrightconfig.json',
        'pyproject.toml',
        'setup.py',
        'setup.cfg',
        'requirements.txt',
        'Pipfile',
        '.git',
    }),
    ---@type lspconfig.settings.pyright
    settings = {
        pyright = {
            disableTaggedHints = true,
        },
        python = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = 'openFilesOnly',
            },
        },
    },
    on_attach = function(client, bufnr)
        vim.api.nvim_buf_create_user_command(
            bufnr,
            'LspPyrightOrganizeImports',
            function()
                local params = {
                    command = 'pyright.organizeimports',
                    arguments = { vim.uri_from_bufnr(bufnr) },
                }

                -- Using client.request() directly because "pyright.organizeimports" is private
                -- (not advertised via capabilities), which client:exec_cmd() refuses to call.
                client:request('workspace/executeCommand', params, nil, bufnr)
            end,
            {
                desc = 'Organize Imports',
            }
        )
        vim.api.nvim_buf_create_user_command(
            bufnr,
            'LspPyrightSetPythonPath',
            set_python_path,
            {
                desc = 'Reconfigure pyright with the provided python path',
                nargs = 1,
                complete = 'file',
            }
        )
    end,
}
