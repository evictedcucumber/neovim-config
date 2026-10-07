-- restore last cursor position when reopening a file
vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('LastCursorGroup', { clear = true }),
    callback = function(ev)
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

-- highlight the yanked text for 200ms
local highlight_yank_group =
    vim.api.nvim_create_augroup('HighlightYank', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
    group = highlight_yank_group,
    pattern = '*',
    callback = function()
        vim.hl.on_yank({
            higroup = 'IncSearch',
            timeout = 200,
        })
    end,
})

-- plugin install/update auto executes
vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('PackChangedHook', { clear = true }),
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind

        if name == 'nvim-treesitter' and kind == 'update' then
            if not ev.data.active then
                vim.cmd.packadd('nvim-treesitter')
            end
            require('nvim-treesitter').update():wait()
        end
    end,
})

-- treat `-` as part of a word only where it's an identifier character
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('DashKeyword', { clear = true }),
    pattern = {
        'bash',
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
        'yaml.ansible',
        'zsh',
    },
    callback = function()
        vim.opt_local.iskeyword:append('-')
    end,
})

-- don't persist undo history, swapfiles or registers (shada) for files that
-- are likely to hold secrets: pass/gopass/sops temp files, encrypted files
local secret_patterns = {
    '/tmp/*',
    '/dev/shm/*',
    '/run/user/*',
    '*.gpg',
    '*.asc',
    '*.age',
}
if vim.env.TMPDIR and not vim.startswith(vim.env.TMPDIR, '/tmp') then
    table.insert(secret_patterns, vim.fs.joinpath(vim.env.TMPDIR, '*'))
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
