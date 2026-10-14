vim.keymap.set(
    'n',
    '<leader>la',
    '<cmd>call ledger#align_commodity_buffer()<CR>',
    { buffer = true, desc = 'Align [L]edger Commodities' }
)

-- vim-ledger treats the current file as the whole ledger, and builds its
-- completion commands once from whichever buffer loaded it first; point every
-- buffer at the ledger's main.journal instead, so completion and `:make` see
-- the declarations and included files (e.g. a journals/YYYY.journal that is
-- included from main.journal)
local root = vim.fs.root(0, 'main.journal')
local main = root and vim.fs.joinpath(root, 'main.journal')
    or vim.api.nvim_buf_get_name(0)
vim.b.ledger_main = main

if vim.b.ledger_bin and vim.b.ledger_bin ~= 0 then
    local file = vim.b.ledger_bin .. ' -f ' .. vim.fn.shellescape(main)
    if vim.b.ledger_is_hledger == 1 then
        -- skip accounts declared with a `closed:` tag
        vim.b.ledger_accounts_cmd = file
            .. ' accounts --forecast not:tag:closed'
        vim.b.ledger_descriptions_cmd = file .. ' descriptions'
        -- in a main.journal ledger, match its pre-commit check: declared
        -- accounts/commodities only
        if root then
            vim.b.ledger_extra_options = '--strict'
        end
    else
        vim.b.ledger_accounts_cmd = file .. ' accounts --add-budget'
        vim.b.ledger_descriptions_cmd = file .. ' payees'
    end
    -- the compiler bakes b:ledger_main into makeprg, so reload it
    vim.cmd.compiler('ledger')
end

-- diagnostics from the ledger's checks on open and save (see lua/me/ledger.lua)
if root and vim.b.ledger_bin and vim.b.ledger_bin ~= 0 then
    require('me.ledger').attach(vim.api.nvim_get_current_buf(), root)
end
