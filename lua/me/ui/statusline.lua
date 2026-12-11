local M = {}

local palette

-- mode -> { label, dracula palette key }
local mode_map = {
    n = { 'NORMAL', 'pink' },
    i = { 'INSERT', 'green' },
    v = { 'VISUAL', 'purple' },
    V = { 'V-LINE', 'purple' },
    ['\22'] = { 'V-BLOCK', 'purple' },
    s = { 'SELECT', 'purple' },
    S = { 'S-LINE', 'purple' },
    R = { 'REPLACE', 'orange' },
    c = { 'COMMAND', 'red' },
    t = { 'TERMINAL', 'red' },
}

-- dracula may not be loaded yet (redraws during vim.pack installs); return
-- false and retry on the next render()
local function init()
    if palette then
        return true
    end
    -- only available once the colorscheme has loaded
    local p = require('me.ui.dracula').palette()
    if not p then
        return false
    end
    palette = p

    vim.api.nvim_set_hl(
        0,
        'MeStatusC',
        { bg = palette.bgdark, fg = palette.fg }
    )

    -- one A/B group pair per mode colour, defined up front so render() only
    -- switches group names instead of calling nvim_set_hl mid-redraw
    local colour_keys = { pink = true }
    for _, entry in pairs(mode_map) do
        colour_keys[entry[2]] = true
    end
    for key in pairs(colour_keys) do
        local colour = palette[key]
        vim.api.nvim_set_hl(
            0,
            'MeStatusModeA_' .. key,
            { bg = colour, fg = palette.bg, bold = true }
        )
        vim.api.nvim_set_hl(
            0,
            'MeStatusModeB_' .. key,
            { bg = palette.selection, fg = colour }
        )
    end
    return true
end

local function mode_info()
    local m = vim.fn.mode()
    local entry = mode_map[m] or mode_map[m:sub(1, 1)]
    if not entry then
        return { name = m:upper(), key = 'pink' }
    end
    return { name = entry[1], key = entry[2] }
end

-- `:colorscheme` clears custom highlight groups; re-create them on next render
vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('MeStatuslineColors', { clear = true }),
    callback = function()
        palette = nil
    end,
})

-- the statusline isn't always redrawn on mode changes (e.g. entering the
-- cmdline), so force it to keep the mode segment accurate
vim.api.nvim_create_autocmd('ModeChanged', {
    group = vim.api.nvim_create_augroup('MeStatuslineMode', { clear = true }),
    callback = function()
        vim.cmd.redrawstatus()
    end,
})

-- git branch, cached per directory (avoids reading .git/HEAD on every redraw)
local branch_cache = {}

local function resolve_git_dir(start_dir)
    local dot_git = vim.fs.find('.git', { path = start_dir, upward = true })[1]
    if not dot_git then
        return nil
    end
    local stat = vim.uv.fs_stat(dot_git)
    if stat and stat.type == 'directory' then
        return dot_git
    end
    -- worktrees/submodules: `.git` is a file containing "gitdir: <path>"
    local ok, lines = pcall(vim.fn.readfile, dot_git, '', 1)
    local first_line = ok and lines[1]
    local gitdir = first_line and first_line:match('^gitdir:%s*(.+)$')
    if not gitdir then
        return nil
    end
    if not vim.startswith(gitdir, '/') then
        gitdir = vim.fs.joinpath(vim.fs.dirname(dot_git), gitdir)
    end
    return gitdir
end

local function read_branch(dir)
    local git_dir = resolve_git_dir(dir)
    if not git_dir then
        return nil
    end
    local ok, lines =
        pcall(vim.fn.readfile, vim.fs.joinpath(git_dir, 'HEAD'), '', 1)
    local head = ok and lines[1]
    if not head then
        return nil
    end
    return head:match('^ref:%s*refs/heads/(.+)$') or head:sub(1, 7)
end

local function refresh_branch()
    branch_cache[vim.fn.getcwd()] = read_branch(vim.fn.getcwd()) or false
end

vim.api.nvim_create_autocmd({
    'VimEnter',
    'DirChanged',
    'FocusGained',
    'BufWritePost',
    'TermClose',
    'ShellCmdPost',
}, {
    group = vim.api.nvim_create_augroup('MeStatuslineBranch', { clear = true }),
    callback = refresh_branch,
})

local function branch()
    local dir = vim.fn.getcwd()
    if branch_cache[dir] == nil then
        refresh_branch()
    end
    local b = branch_cache[dir]
    return b and (' ' .. b:gsub('%%', '%%%%') .. ' ') or ' '
end

local diagnostic_severities = {
    vim.diagnostic.severity.ERROR,
    vim.diagnostic.severity.WARN,
    vim.diagnostic.severity.INFO,
    vim.diagnostic.severity.HINT,
}

-- sign icons configured in me.lsp.diagnostics, cached to keep render() cheap
local icons = {}

vim.api.nvim_create_autocmd('DiagnosticChanged', {
    group = vim.api.nvim_create_augroup('MeStatuslineDiag', { clear = true }),
    callback = function()
        local signs = vim.diagnostic.config().signs
        icons = type(signs) == 'table' and signs.text or {}
        vim.cmd.redrawstatus()
    end,
})

local function diagnostics(bufnr)
    local counts = vim.diagnostic.count(bufnr)
    local parts = {}
    for _, severity in ipairs(diagnostic_severities) do
        local count = counts[severity]
        if count and count > 0 then
            table.insert(parts, (icons[severity] or '') .. count)
        end
    end
    return #parts > 0 and (' ' .. table.concat(parts, ' ') .. ' ') or ''
end

function M.render()
    if not init() then
        return ' %f %m%=%y  %l:%c %p%% '
    end

    local mode = mode_info()
    local hl_a = '%#MeStatusModeA_' .. mode.key .. '#'
    local hl_b = '%#MeStatusModeB_' .. mode.key .. '#'

    return table.concat({
        hl_a,
        ' ',
        mode.name,
        ' ',
        hl_b,
        branch(),
        '%#MeStatusC# %f %m',
        '%=',
        '%#MeStatusC#',
        diagnostics(0),
        hl_b,
        ' %y ',
        hl_a,
        ' %l:%c %p%% ',
    })
end

vim.o.statusline = '%!v:lua.require("me.ui.statusline").render()'

return M
