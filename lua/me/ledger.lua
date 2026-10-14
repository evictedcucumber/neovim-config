-- Inline diagnostics for hledger ledgers.
--
-- In a ledger with a `main.journal`, opening or saving a file runs
-- `hledger check --strict` on the whole ledger and, when the ledger has one,
-- `scripts/check-amounts.sh` on the file, the same checks as its pre-commit
-- hook. What they report shows up as diagnostics; hledger stops at its first
-- error, so at most one of its errors shows at a time.

local M = {}

local ns = vim.api.nvim_create_namespace('me.ledger')

---@type table<string, integer> latest run per ledger root, to drop stale ones
local generations = {}

---@class me.LedgerProblem
---@field file string absolute path
---@field lnum integer 1-based
---@field col integer 1-based
---@field message string

---@param path string
---@return integer? bufnr
local function loaded_buf(path)
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if
            vim.api.nvim_buf_is_loaded(buf)
            and vim.api.nvim_buf_get_name(buf) == path
        then
            return buf
        end
    end
end

-- hledger reports one error: a `FILE:LINE[:COL|-LINE]:` header (after any
-- "in file included from" lines), an excerpt whose lines contain `|`, then
-- the message
---@param output string
---@return me.LedgerProblem?
local function parse_hledger(output)
    local lines = vim.split(output, '\n')
    local problem
    for i, line in ipairs(lines) do
        line = line:gsub('^hledger: Error: ', '')
        if not problem then
            local file, lnum, rest = line:match('^(/.-):(%d+)(.*)$')
            if file and not line:find('included from', 1, true) then
                problem = {
                    file = file,
                    lnum = tonumber(lnum),
                    col = tonumber(rest:match('^:(%d+):')) or 1,
                }
            end
        elseif line ~= '' and not line:match('^%s*%d*%s|') then
            -- the first paragraph on one line, any hints below it
            local first, rest = {}, {}
            for j = i, #lines do
                if #rest == 0 and lines[j] ~= '' then
                    table.insert(first, lines[j])
                else
                    table.insert(rest, lines[j])
                end
            end
            problem.message = vim.trim(
                table.concat(first, ' ') .. '\n' .. table.concat(rest, '\n')
            )
            return problem
        end
    end
    if problem then
        problem.message = 'hledger check failed'
    end
    return problem
end

-- check-amounts.sh prints `FILE:LINE: MESSAGE` per bad amount
---@param output string
---@param root string
---@return me.LedgerProblem[]
local function parse_amounts(output, root)
    local problems = {}
    for line in vim.gsplit(output, '\n') do
        local file, lnum, message = line:match('^(.-):(%d+): (.*)$')
        if file then
            if not vim.startswith(file, '/') then
                file = vim.fs.joinpath(root, file)
            end
            table.insert(problems, {
                file = vim.fs.normalize(file),
                lnum = tonumber(lnum),
                col = 1,
                message = message,
            })
        end
    end
    return problems
end

---@param bufnr integer the buffer that was opened or saved
---@param root string the ledger root
---@param problems me.LedgerProblem[]
local function show(bufnr, root, problems)
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.startswith(vim.api.nvim_buf_get_name(buf), root .. '/') then
            vim.diagnostic.reset(ns, buf)
        end
    end
    ---@type table<integer, vim.Diagnostic[]>
    local by_buf = {}
    for _, p in ipairs(problems) do
        local buf, lnum, message = loaded_buf(p.file), p.lnum - 1, p.message
        if not buf then
            -- the problem is in a file that isn't open: show it on line 1 of
            -- this buffer, naming the file
            buf, lnum = bufnr, 0
            message = ('%s:%d: %s'):format(
                vim.fs.relpath(root, p.file) or p.file,
                p.lnum,
                p.message
            )
        end
        by_buf[buf] = by_buf[buf] or {}
        table.insert(by_buf[buf], {
            lnum = lnum,
            col = p.col - 1,
            message = message,
            severity = vim.diagnostic.severity.ERROR,
            source = 'hledger',
        })
    end
    for buf, diagnostics in pairs(by_buf) do
        vim.diagnostic.set(ns, buf, diagnostics)
    end
end

---@param bufnr integer
---@param root string
local function check(bufnr, root)
    local generation = (generations[root] or 0) + 1
    generations[root] = generation

    ---@type table<string, string[]>
    local jobs = {
        hledger = {
            vim.b[bufnr].ledger_bin,
            '-f',
            vim.fs.joinpath(root, 'main.journal'),
            'check',
            '--strict',
        },
    }
    local script = vim.fs.joinpath(root, 'scripts', 'check-amounts.sh')
    if vim.fn.filereadable(script) == 1 then
        jobs.amounts = { 'bash', script, vim.api.nvim_buf_get_name(bufnr) }
    end

    local problems, pending = {}, vim.tbl_count(jobs)
    for name, cmd in pairs(jobs) do
        vim.system(
            cmd,
            { cwd = root, text = true },
            vim.schedule_wrap(function(result)
                if result.code ~= 0 then
                    local output = (result.stderr or '')
                        .. (result.stdout or '')
                    if name == 'hledger' then
                        table.insert(problems, parse_hledger(output) or {
                            file = vim.api.nvim_buf_get_name(bufnr),
                            lnum = 1,
                            col = 1,
                            message = vim.trim(output),
                        })
                    else
                        vim.list_extend(problems, parse_amounts(output, root))
                    end
                end
                pending = pending - 1
                if
                    pending == 0
                    and generations[root] == generation
                    and vim.api.nvim_buf_is_valid(bufnr)
                then
                    show(bufnr, root, problems)
                end
            end)
        )
    end
end

---@param bufnr integer
---@param root string directory holding the ledger's main.journal
M.attach = function(bufnr, root)
    if vim.b[bufnr].ledger_is_hledger ~= 1 then
        return
    end
    local group = vim.api.nvim_create_augroup(
        'me.ledger.check.' .. bufnr,
        { clear = true }
    )
    vim.api.nvim_create_autocmd('BufWritePost', {
        group = group,
        buffer = bufnr,
        callback = function()
            check(bufnr, root)
        end,
    })
    check(bufnr, root)
end

return M
