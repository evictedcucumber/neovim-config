local pack = require('pack')

if not pack.add('stevearc', 'conform.nvim') then
    return
end

---@type conform.FormatOpts
local conform_format_opts = { lsp_format = 'fallback', timeout_ms = 1000 }
require('conform').setup({
    formatters_by_ft = {
        lua = { 'stylua' },
        markdown = { 'prettierd' },
        make = { 'bake' },
        toml = { 'taplo' },
        yaml = { 'yamlfix' },
        ['yaml.ansible'] = { 'yamlfix' },
        json = { 'prettierd' },
        jsonc = { 'prettierd' },
        rust = { 'rustfmt' },
        nix = { lsp_format = 'first' },
        ps1 = { lsp_format = 'first' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        ['_'] = { 'trim_whitespace' },
    },
    -- disable with `vim.g.disable_autoformat` (all buffers) or
    -- `vim.b.disable_autoformat` (one buffer), e.g. via `<leader>uf`/`<leader>uF`
    format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
        end
        return conform_format_opts
    end,
})
vim.keymap.set('n', '<leader>fm', function()
    require('conform').format(conform_format_opts)
end, { desc = '[F]or[m]at Buffer' })
