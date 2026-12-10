-- servers with a `cmd` table whose binary isn't on $PATH are skipped (logged
-- to `:LspLog`, not shown), so they can all be enabled unconditionally
local servers = {
    'ansiblels',
    'autotools_ls',
    'bashls',
    'hledger_lsp',
    'hyprls',
    'lua_ls',
    'marksman',
    'nixd',
    'pyright',
    'taplo',
    'texlab',
    'yamlls',
}

-- powershell_es needs `bundle_path`, which the nix package puts at
-- $out/lib/powershell-editor-services; enable it only when installed
local pwsh_es = vim.fn.exepath('powershell-editor-services')
if pwsh_es ~= '' and vim.fn.executable('pwsh') == 1 then
    vim.lsp.config('powershell_es', {
        bundle_path = vim.fn.fnamemodify(vim.uv.fs_realpath(pwsh_es), ':h:h')
            .. '/lib/powershell-editor-services',
    })
    table.insert(servers, 'powershell_es')
end

vim.lsp.enable(servers)
