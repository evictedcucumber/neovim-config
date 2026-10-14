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
