vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('LastCursorGroup', { clear = true }),
    callback = function(ev)
        if vim.api.nvim_win_get_buf(0) ~= ev.buf then
            return
        end
        local ft = vim.bo[ev.buf].filetype
        if ft == 'gitcommit' or ft == 'gitrebase' then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(ev.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
    group = vim.api.nvim_create_augroup('HighlightYank', { clear = true }),
    callback = function()
        vim.hl.on_yank({ timeout = 200 })
    end,
})

-- treat `-` as part of a word only where it's an identifier character
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('DashKeyword', { clear = true }),
    pattern = {
        'clojure',
        'css',
        'fennel',
        'fish',
        'html',
        'less',
        'lisp',
        'nix',
        'scheme',
        'scss',
        'sh',
        'toml',
        'yaml',
        'zsh',
    },
    callback = function()
        vim.opt_local.iskeyword:append('-')
    end,
})

-- don't persist undo history, swapfiles or registers (shada) for files that
-- are likely to hold secrets: pass/gopass/sops temp files, encrypted files
local secret_patterns = {
    '/tmp/pass*',
    '/dev/shm/*',
    '/run/user/*',
    '*.gpg',
    '*.asc',
    '*.age',
}
if vim.env.TMPDIR and not vim.startswith(vim.env.TMPDIR, '/tmp') then
    table.insert(secret_patterns, vim.fs.joinpath(vim.env.TMPDIR, 'pass*'))
end
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
    group = vim.api.nvim_create_augroup('SecretFiles', { clear = true }),
    pattern = secret_patterns,
    callback = function(ev)
        vim.bo[ev.buf].undofile = false
        vim.bo[ev.buf].swapfile = false
        -- 'shada' is global: once a secret file is opened, don't write
        -- registers/history from this session to disk
        vim.o.shada = ''
    end,
})
