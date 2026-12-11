-- LaTeX building and viewing with latexmk.
--
-- In a project with a trusted `.latexmkrc` (not the user-level one in $HOME),
-- latexmk runs from that directory with no file arguments, exactly like
-- typing `latexmk` in a shell there, so the rc file decides the engine,
-- output dir, TEXINPUTS and which documents to build (`@default_files`).
-- Otherwise the current file is built in its own directory. Errors show up as
-- texlab diagnostics (it reads the build log).

---@class me.LatexJob
---@field id integer
---@field watch boolean
---@field stopping boolean
---@field output string[]

---@class me.LatexProject
---@field root string
---@field key string identifies the build: the rc root, else the file
---@field cmd string[]

---@type table<string, me.LatexJob>
local jobs = {}

local OUTPUT_LIMIT = 2000

---@param bufnr integer
---@return me.LatexProject?
local function project(bufnr)
    local file = vim.api.nvim_buf_get_name(bufnr)
    if file == '' then
        vim.notify('latexmk: buffer has no file', vim.log.levels.WARN)
        return
    end
    local rc_root = vim.fs.root(bufnr, { '.latexmkrc', 'latexmkrc' })
    if
        rc_root
        and rc_root ~= vim.uv.os_homedir()
        and require('me.trust').dir(rc_root)
    then
        return { root = rc_root, key = rc_root, cmd = { 'latexmk' } }
    end
    local root = vim.fs.dirname(file)
    -- latexmk reads an rc in its cwd on its own
    if rc_root == root and rc_root ~= vim.uv.os_homedir() then
        vim.notify(
            'latexmk: .latexmkrc here is not trusted (see :trust)',
            vim.log.levels.WARN
        )
        return
    end
    return {
        root = root,
        key = file,
        cmd = {
            'latexmk',
            '-pdf',
            '-interaction=nonstopmode',
            '-file-line-error',
            '-synctex=1',
            './' .. vim.fs.basename(file),
        },
    }
end

---@param key string
---@return boolean
local function is_running(key)
    local job = jobs[key]
    return job ~= nil and vim.fn.jobwait({ job.id }, 0)[1] == -1
end

---@return boolean
local function has_latexmk()
    if vim.fn.executable('latexmk') == 1 then
        return true
    end
    vim.notify(
        'latexmk: not on $PATH (start nvim from the project dev shell)',
        vim.log.levels.ERROR
    )
    return false
end

---@param path string
local function open(path)
    local _, err = vim.ui.open(path)
    if err then
        vim.notify('latexmk: ' .. err, vim.log.levels.ERROR)
    end
end

--- An on_stdout/on_stderr handler calling `on_line` per complete line, joining
--- lines split across chunks.
---@param on_line fun(line: string)
local function line_handler(on_line)
    local partial = ''
    return function(_, data)
        local eof = #data == 1 and data[1] == ''
        data[1] = partial .. data[1]
        partial = eof and '' or table.remove(data)
        if eof then
            partial = ''
            on_line(data[1])
            return
        end
        for _, line in ipairs(data) do
            on_line(line)
        end
    end
end

---@param key string
local function show_output(key)
    local job = jobs[key]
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
    local p = project(bufnr)
    if not p then
        return
    end
    local previous = jobs[p.key]
    if is_running(p.key) and not previous.stopping then
        if previous.watch and watch then
            previous.stopping = true
            vim.fn.jobstop(previous.id)
            vim.notify('latexmk: stopped watching ' .. p.root)
        else
            vim.notify(
                ('latexmk: already %s'):format(
                    previous.watch and 'watching' or 'building'
                ),
                vim.log.levels.WARN
            )
        end
        return
    end
    if not has_latexmk() then
        return
    end

    if watch then
        -- `-view=none`: otherwise -pvc launches latexmk's own PDF previewer
        table.insert(p.cmd, 2, '-pvc')
        table.insert(p.cmd, 3, '-view=none')
    end

    ---@type me.LatexJob
    local job = { id = 0, watch = watch, stopping = false, output = {} }
    local function on_line(line)
        if line == '' then
            return
        end
        table.insert(job.output, line)
        if #job.output > OUTPUT_LIMIT then
            job.output =
                vim.list_slice(job.output, #job.output - OUTPUT_LIMIT + 1)
        end
        -- -pvc keeps running after a failed rebuild, so failures are only
        -- visible in its output
        if watch and line:match('^Latexmk: Errors') then
            vim.notify(
                'latexmk: build failed (<leader>lo for output)',
                vim.log.levels.ERROR
            )
        end
    end

    job.id = vim.fn.jobstart(p.cmd, {
        cwd = p.root,
        stdin = 'null',
        on_stdout = line_handler(on_line),
        on_stderr = line_handler(on_line),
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
    jobs[p.key] = job
    vim.notify(
        ('latexmk: %s %s'):format(watch and 'watching' or 'building', p.root)
    )
end

---@param bufnr integer
local function view(bufnr)
    local p = project(bufnr)
    if not p then
        return
    end
    -- prefer the PDF named after this file (a document root), else any PDF,
    -- the shallowest first, in the project's top two levels (e.g. ./build),
    -- skipping nix `result` links and dot dirs such as .direnv
    local want = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':t:r')
        .. '.pdf'
    ---@type { path: string, depth: integer, named: boolean }[]
    local pdfs = {}
    for name, type in
        vim.fs.dir(p.root, {
            depth = 2,
            skip = function(dir)
                return not (
                    dir:match('^%.')
                    or dir:match('^result$')
                    or dir:match('^result%-')
                )
            end,
        })
    do
        if type == 'file' and name:match('%.pdf$') then
            table.insert(pdfs, {
                path = vim.fs.joinpath(p.root, name),
                depth = select(2, name:gsub('/', '')),
                named = vim.fs.basename(name) == want,
            })
        end
    end
    if #pdfs == 0 then
        vim.notify('latexmk: no PDF found, build first', vim.log.levels.WARN)
        return
    end

    local named = vim.tbl_filter(function(pdf)
        return pdf.named
    end, pdfs)
    local pool = #named > 0 and named or pdfs
    local depth = math.min(unpack(vim.tbl_map(function(pdf)
        return pdf.depth
    end, pool)))
    local paths = vim.tbl_map(
        function(pdf)
            return pdf.path
        end,
        vim.tbl_filter(function(pdf)
            return pdf.depth == depth
        end, pool)
    )
    if #paths == 1 then
        open(paths[1])
        return
    end
    table.sort(paths)
    vim.ui.select(paths, {
        prompt = 'Open PDF',
        format_item = function(path)
            return vim.fs.relpath(p.root, path) or path
        end,
    }, function(choice)
        if choice then
            open(choice)
        end
    end)
end

---@param bufnr integer
local function clean(bufnr)
    local p = project(bufnr)
    if not p then
        return
    end
    if is_running(p.key) then
        vim.notify(
            'latexmk: a build is running, stop it first',
            vim.log.levels.WARN
        )
        return
    end
    if not has_latexmk() then
        return
    end
    table.insert(p.cmd, 2, '-c')
    vim.system(
        p.cmd,
        { cwd = p.root, text = true, stdin = false },
        function(res)
            vim.schedule(function()
                if res.code == 0 then
                    vim.notify('latexmk: cleaned aux files')
                    return
                end
                local tail = vim.list_slice(
                    vim.split(vim.trim(res.stderr or ''), '\n'),
                    -4
                )
                vim.notify(
                    'latexmk: clean failed\n' .. table.concat(tail, '\n'),
                    vim.log.levels.ERROR
                )
            end)
        end
    )
end

local M = {}

--- Set the buffer-local latexmk maps (and which-key group) on `bufnr`.
---@param bufnr integer
function M.attach(bufnr)
    ---@param lhs string
    ---@param fn fun(bufnr: integer)
    ---@param desc string
    local function map(lhs, fn, desc)
        vim.keymap.set('n', lhs, function()
            fn(bufnr)
        end, { buffer = bufnr, desc = desc })
    end
    map('<leader>ll', function(buf)
        run(buf, true)
    end, '[L]aTeX Toggle Continuous Bui[l]d')
    map('<leader>lb', function(buf)
        run(buf, false)
    end, '[L]aTeX [B]uild Once')
    map('<leader>lv', view, '[L]aTeX [V]iew PDF')
    map('<leader>lo', function(buf)
        local p = project(buf)
        if p then
            show_output(p.key)
        end
    end, '[L]aTeX Build [O]utput')
    map('<leader>lc', clean, '[L]aTeX [C]lean Aux Files')

    local ok, wk = pcall(require, 'which-key')
    if ok then
        wk.add({ { '<leader>l', group = '[L]aTeX', buffer = bufnr } })
    end
end

return M
