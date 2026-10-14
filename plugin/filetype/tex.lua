-- LaTeX building and viewing with latexmk.
--
-- In a project with a `.latexmkrc`, latexmk runs from that directory with no
-- file arguments, exactly like typing `latexmk` in a shell there, so the rc
-- file decides the engine, output dir, TEXINPUTS and which documents to build
-- (`@default_files`). Without one, the current file is built in its own
-- directory. Errors show up as texlab diagnostics (it reads the build log).

---@class me.LatexJob
---@field id integer
---@field watch boolean
---@field output string[]

---@type table<string, me.LatexJob> keyed by project root
local jobs = {}

local OUTPUT_LIMIT = 2000

---@param bufnr integer
---@return string root, string[] cmd
local function project(bufnr)
    local rc_root = vim.fs.root(bufnr, { '.latexmkrc', 'latexmkrc' })
    if rc_root then
        return rc_root, { 'latexmk' }
    end
    local file = vim.api.nvim_buf_get_name(bufnr)
    return vim.fs.dirname(file),
        {
            'latexmk',
            '-pdf',
            '-interaction=nonstopmode',
            '-file-line-error',
            '-synctex=1',
            vim.fs.basename(file),
        }
end

---@param root string
local function show_output(root)
    local job = jobs[root]
    if not job then
        vim.notify('latexmk: nothing has run here yet', vim.log.levels.WARN)
        return
    end
    vim.cmd('botright 15split')
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'wipe'
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, job.output)
    vim.bo[buf].modifiable = false
    vim.api.nvim_win_set_buf(0, buf)
    vim.cmd('normal! G')
    vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = buf })
end

---@param bufnr integer
---@param watch boolean `latexmk -pvc`: rebuild on every save until stopped
local function run(bufnr, watch)
    local root, cmd = project(bufnr)
    local running = jobs[root] and vim.fn.jobwait({ jobs[root].id }, 0)[1] == -1
    if running then
        if jobs[root].watch and watch then
            vim.fn.jobstop(jobs[root].id)
            vim.notify('latexmk: stopped watching ' .. root)
        else
            vim.notify(
                ('latexmk: already %s'):format(
                    jobs[root].watch and 'watching' or 'building'
                ),
                vim.log.levels.WARN
            )
        end
        return
    end
    if vim.fn.executable('latexmk') == 0 then
        vim.notify(
            'latexmk: not on $PATH (start nvim from the project dev shell)',
            vim.log.levels.ERROR
        )
        return
    end

    if watch then
        -- `-view=none`: otherwise -pvc launches latexmk's own PDF previewer
        table.insert(cmd, 2, '-pvc')
        table.insert(cmd, 3, '-view=none')
    end

    ---@type me.LatexJob
    local job = { id = 0, watch = watch, output = {} }
    local function on_output(_, data)
        for _, line in ipairs(data) do
            if line ~= '' then
                table.insert(job.output, line)
                -- -pvc keeps running after a failed rebuild, so failures
                -- are only visible in its output
                if watch and line:match('^Latexmk: Errors') then
                    vim.schedule(function()
                        vim.notify(
                            'latexmk: build failed (<leader>lo for output)',
                            vim.log.levels.ERROR
                        )
                    end)
                end
            end
        end
        if #job.output > OUTPUT_LIMIT then
            job.output = vim.list_slice(job.output, #job.output - OUTPUT_LIMIT)
        end
    end

    job.id = vim.fn.jobstart(cmd, {
        cwd = root,
        on_stdout = on_output,
        on_stderr = on_output,
        on_exit = function(_, code)
            -- a stopped -pvc exits non-zero, so only report one-off builds
            if not watch then
                vim.notify(
                    code == 0 and 'latexmk: build finished'
                        or 'latexmk: build failed (<leader>lo for output)',
                    code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
                )
            end
        end,
    })
    if job.id <= 0 then
        vim.notify('latexmk: failed to start', vim.log.levels.ERROR)
        return
    end
    jobs[root] = job
    vim.notify(
        ('latexmk: %s %s'):format(watch and 'watching' or 'building', root)
    )
end

---@param bufnr integer
local function view(bufnr)
    local root = project(bufnr)
    -- prefer the PDF named after this file (a document root), then any PDF
    -- in the project's top two levels (e.g. ./build), skipping nix `result`
    -- links and dot dirs such as .direnv
    local want = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':t:r')
        .. '.pdf'
    local pdfs = {}
    for name, type in
        vim.fs.dir(root, {
            depth = 2,
            skip = function(dir)
                return not (dir:match('^%.') or dir:match('^result'))
            end,
        })
    do
        if type == 'file' and name:match('%.pdf$') then
            local path = vim.fs.joinpath(root, name)
            if vim.fs.basename(name) == want then
                vim.ui.open(path)
                return
            end
            table.insert(pdfs, path)
        end
    end
    if #pdfs == 0 then
        vim.notify('latexmk: no PDF found, build first', vim.log.levels.WARN)
    elseif #pdfs == 1 then
        vim.ui.open(pdfs[1])
    else
        table.sort(pdfs)
        vim.ui.select(pdfs, {
            prompt = 'Open PDF',
            format_item = function(path)
                return vim.fs.relpath(root, path) or path
            end,
        }, function(choice)
            if choice then
                vim.ui.open(choice)
            end
        end)
    end
end

---@param bufnr integer
local function clean(bufnr)
    local root, cmd = project(bufnr)
    table.insert(cmd, 2, '-c')
    vim.system(cmd, { cwd = root }, function(res)
        vim.schedule(function()
            vim.notify(
                res.code == 0 and 'latexmk: cleaned aux files'
                    or 'latexmk: clean failed',
                res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
            )
        end)
    end)
end

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('me_latex', { clear = true }),
    pattern = { 'tex', 'plaintex' },
    callback = function(ev)
        local function map(lhs, fn, desc)
            vim.keymap.set('n', lhs, function()
                fn(ev.buf)
            end, { buffer = ev.buf, desc = desc })
        end
        map('<leader>ll', function(buf)
            run(buf, true)
        end, '[L]aTeX Toggle Continuous Bui[l]d')
        map('<leader>lb', function(buf)
            run(buf, false)
        end, '[L]aTeX [B]uild Once')
        map('<leader>lv', view, '[L]aTeX [V]iew PDF')
        map('<leader>lo', function(buf)
            show_output((project(buf)))
        end, '[L]aTeX Build [O]utput')
        map('<leader>lc', clean, '[L]aTeX [C]lean Aux Files')

        local ok, wk = pcall(require, 'which-key')
        if ok then
            wk.add({ { '<leader>l', group = '[L]aTeX', buffer = ev.buf } })
        end
    end,
})

-- don't leave `latexmk -pvc` running after nvim exits
vim.api.nvim_create_autocmd('VimLeavePre', {
    group = vim.api.nvim_create_augroup('me_latex_exit', { clear = true }),
    callback = function()
        for _, job in pairs(jobs) do
            pcall(vim.fn.jobstop, job.id)
        end
    end,
})
