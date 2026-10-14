-- remove the default `gr*` LSP maps so the buffer-local `gr` (references)
-- below fires immediately; pcall in case a future release drops any of them
for _, map in ipairs({
    { { 'n', 'x' }, 'gra' },
    { 'n', 'grn' },
    { 'n', 'grr' },
    { 'n', 'gri' },
    { 'n', 'grt' },
    { 'n', 'grx' },
}) do
    pcall(vim.keymap.del, map[1], map[2])
end

vim.diagnostic.config({
    severity_sort = true,
    float = { source = 'if_many' },
    underline = { severity = vim.diagnostic.severity.ERROR },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
        },
    },
    virtual_text = { source = 'if_many', spacing = 2 },
})

-- created once: recreating these with `clear = true` on every attach would
-- wipe the buffer-local autocmds of previously attached buffers
local lsp_augroup = vim.api.nvim_create_augroup('me_lsp', { clear = true })
local highlight_augroup =
    vim.api.nvim_create_augroup('me_lsp_highlight', { clear = true })

vim.api.nvim_create_autocmd('LspAttach', {
    group = lsp_augroup,
    callback = function(ev)
        local bufnr = ev.buf
        local client_id = ev.data.client_id or 0
        local client = vim.lsp.get_client_by_id(client_id)
        if not client then
            return
        end

        local function opts(desc)
            ---@type vim.keymap.set.Opts
            return {
                buffer = bufnr,
                desc = desc,
                nowait = true,
                silent = true,
                noremap = true,
            }
        end

        vim.keymap.set('n', 'gd', function()
            require('snacks').picker.lsp_definitions()
        end, opts('[G]o to LSP [D]efinition'))
        -- `gy`/`gI` rather than `gt`/`gi`, which would shadow the builtin
        -- next-tab and insert-at-last-insert-position
        vim.keymap.set('n', 'gy', function()
            require('snacks').picker.lsp_type_definitions()
        end, opts('[G]o to LSP T[y]pe Definition'))
        vim.keymap.set('n', 'gD', function()
            require('snacks').picker.lsp_declarations()
        end, opts('[G]o to LSP [D]eclaration'))
        vim.keymap.set('n', 'gI', function()
            require('snacks').picker.lsp_implementations()
        end, opts('[G]o to [I]mplementation'))
        vim.keymap.set('n', 'gr', function()
            require('snacks').picker.lsp_references()
        end, opts('[G]o to [R]eferences'))
        vim.keymap.set(
            'n',
            '<leader>rn',
            vim.lsp.buf.rename,
            opts('LSP [R]e[n]ame')
        )
        vim.keymap.set(
            { 'n', 'x' },
            '<leader>ca',
            vim.lsp.buf.code_action,
            opts('Show LSP [C]ode [A]ctions')
        )
        vim.keymap.set('n', '<leader>d', function()
            vim.diagnostic.open_float(nil, {
                focusable = false,
                scope = 'cursor',
                close_events = { 'BufLeave', 'CursorMoved', 'InsertEnter' },
            })
        end, opts('Show [D]iagnostic in Float'))
        vim.keymap.set('n', '<leader>D', function()
            vim.diagnostic.setloclist()
        end, opts('Show all [D]iagnostics'))

        vim.keymap.set('n', '<leader>ss', function()
            require('snacks').picker.lsp_symbols()
        end, opts('[S]earch Document [S]ymbols'))
        vim.keymap.set('n', '<leader>sS', function()
            require('snacks').picker.lsp_workspace_symbols()
        end, opts('[S]earch Workspace [S]ymbols'))

        if client:supports_method('textDocument/inlayHint', bufnr) then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end

        if client:supports_method('textDocument/codeLens', bufnr) then
            vim.lsp.codelens.enable(true, { bufnr = bufnr })
            vim.keymap.set(
                'n',
                '<leader>cl',
                vim.lsp.codelens.run,
                opts('Run [C]ode[L]ens')
            )
        end

        -- fold with LSP folding ranges where treesitter isn't active
        if
            client:supports_method('textDocument/foldingRange', bufnr)
            and not vim.treesitter.highlighter.active[bufnr]
        then
            for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
                vim.wo[win][0].foldexpr = 'v:lua.vim.lsp.foldexpr()'
            end
        end

        if client:supports_method('textDocument/documentHighlight', bufnr) then
            vim.api.nvim_clear_autocmds({
                group = highlight_augroup,
                buffer = bufnr,
            })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                group = highlight_augroup,
                buffer = bufnr,
                callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                group = highlight_augroup,
                buffer = bufnr,
                callback = vim.lsp.buf.clear_references,
            })
        end
    end,
})

vim.api.nvim_create_autocmd('LspDetach', {
    group = lsp_augroup,
    callback = function(ev)
        -- keep document highlighting if another attached client provides it
        for _, other in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
            if
                other.id ~= ev.data.client_id
                and other:supports_method(
                    'textDocument/documentHighlight',
                    ev.buf
                )
            then
                return
            end
        end
        vim.lsp.util.buf_clear_references(ev.buf)
        vim.api.nvim_clear_autocmds({
            group = highlight_augroup,
            buffer = ev.buf,
        })
    end,
})

-- don't use a project-local `node_modules/.bin/yaml-language-server` (as the
-- upstream lsp/yamlls.lua does): opening a YAML file in an untrusted repo
-- would execute code from it
vim.lsp.config('yamlls', { cmd = { 'yaml-language-server', '--stdio' } })

-- servers whose binary isn't on $PATH are skipped (logged to `:LspLog`, not
-- shown), so they can all be enabled unconditionally
local servers = {
    'ansiblels',
    'autotools_ls',
    'bashls',
    'hyprls',
    'lua_ls',
    'marksman',
    'nixd',
    'pyright',
    'taplo',
    'texlab',
    'yamlls',
}

-- powershell_es builds its command from `bundle_path`, which the nix package
-- puts at $out/lib/powershell-editor-services (exe is
-- $out/bin/powershell-editor-services); only enable it when installed
local pwsh_es = vim.fn.exepath('powershell-editor-services')
if pwsh_es ~= '' then
    vim.lsp.config('powershell_es', {
        bundle_path = vim.fn.fnamemodify(pwsh_es, ':h:h')
            .. '/lib/powershell-editor-services',
    })
    table.insert(servers, 'powershell_es')
end

vim.lsp.enable(servers)
