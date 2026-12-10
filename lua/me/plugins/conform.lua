local pack = require('me.pack')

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
        ledger = { 'hledger-fmt' },
        tex = { 'treefmt', 'tex-fmt', stop_after_first = true },
        plaintex = { 'treefmt', 'tex-fmt', stop_after_first = true },
        nix = { lsp_format = 'first' },
        ps1 = { lsp_format = 'first' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        ['_'] = { 'trim_whitespace' },
    },
    formatters = {
        -- run as `nix fmt` does: a project's treefmt (e.g. from a direnv dev
        -- shell) carries its own formatter list and settings, which bare
        -- tex-fmt wouldn't see
        treefmt = {
            command = 'treefmt',
            args = { '--quiet', '--stdin', '$FILENAME' },
            stdin = true,
            cwd = require('conform.util').root_file({
                'treefmt.toml',
                '.treefmt.toml',
                'flake.nix',
            }),
            require_cwd = true,
        },
        -- aligns amounts and trailing comments, directives included; hledger
        -- only, so limit it to ledgers with a main.journal (hledger journals)
        ['hledger-fmt'] = {
            command = 'hledger-fmt',
            -- exits 2 whenever it changes something
            args = { '--no-diff', '--exit-zero-on-changes', '-' },
            stdin = true,
            condition = function(_, ctx)
                return require('me.ledger').root(ctx.buf) ~= nil
            end,
        },
    },
    -- disable with `vim.g.disable_autoformat` (all buffers) or
    -- `vim.b.disable_autoformat` (one buffer), e.g. via `<leader>uf`/`<leader>uF`
    -- (`<leader>fm` ignores both); untrusted projects aren't formatted
    format_on_save = function(bufnr)
        if
            vim.g.disable_autoformat
            or vim.b[bufnr].disable_autoformat
            or not require('me.trust').buf(bufnr)
        then
            return
        end
        return conform_format_opts
    end,
})
vim.keymap.set('n', '<leader>fm', function()
    if not require('me.trust').buf(0) then
        vim.notify(
            'not formatting: project not trusted (see :trust)',
            vim.log.levels.WARN
        )
        return
    end
    require('conform').format(conform_format_opts)
end, { desc = '[F]or[m]at Buffer' })

local has_snacks, snacks = pcall(require, 'snacks')
if has_snacks then
    local toggle = snacks.toggle
    toggle
        .new({
            name = 'Format on Save (global)',
            get = function()
                return not vim.g.disable_autoformat
            end,
            set = function(state)
                vim.g.disable_autoformat = not state
            end,
        })
        :map('<leader>uf')
    toggle
        .new({
            name = 'Format on Save (buffer)',
            get = function()
                return not vim.b.disable_autoformat
            end,
            set = function(state)
                vim.b.disable_autoformat = not state
            end,
        })
        :map('<leader>uF')
end
