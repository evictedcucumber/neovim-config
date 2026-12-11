-- Inline diagnostics for hledger ledgers.
--
-- In a ledger with a `main.journal`, opening or saving a file runs
-- `hledger check --strict` on the whole ledger and, when the ledger has one,
-- `scripts/check-amounts.sh` on the file, the same checks as its pre-commit
-- hook. What they report shows up as diagnostics; hledger stops at its first
-- error, so at most one of its errors shows at a time.

local M = {}

local TIMEOUT_MS = 30000

-- separate namespaces: a diagnostic set replaces the namespace's whole set
local ns = {
    hledger = vim.api.nvim_create_namespace('me.ledger'),
    amounts = vim.api.nvim_create_namespace('me.ledger.amounts'),
}

---@type table<string, integer> latest run per `spawn` key, to drop stale ones
local generations = {}

---@type table<string, vim.SystemObj> process of the latest run per key
local running = {}

-- buffers the last run of each source set diagnostics on: by root for
-- hledger (it checks the whole ledger), by checked buffer for the amounts
---@type table<'hledger'|'amounts', table<string|integer, integer[]>>
local shown = { hledger = {}, amounts = {} }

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

---@param line string
---@return string? file, integer? lnum, integer? col
local function parse_header(line)
    for _, pattern in ipairs({
        '^(/.*):(%d+):(%d+):%s*$',
        '^(/.*):(%d+)%-%d+:%s*$',
        '^(/.*):(%d+):%s*$',
    }) do
        local file, lnum, col = line:match(pattern)
        if file then
            return file, tonumber(lnum), tonumber(col) or 1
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
            local file, lnum, col = parse_header(line)
            if file and not line:find('included from', 1, true) then
                problem = { file = file, lnum = lnum, col = col }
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
        local file, lnum, message = line:match('^(.*):(%d+): (.*)$')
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

-- hledger columns count characters, diagnostics bytes
---@param buf integer
---@param lnum integer 0-based
---@param col integer 1-based character column
---@return integer
local function byte_col(buf, lnum, col)
    local line = vim.api.nvim_buf_get_lines(buf, lnum, lnum + 1, false)[1]
    if not line then
        return col - 1
    end
    return vim.str_byteindex(line, 'utf-32', col - 1, false)
end

---@param source 'hledger'|'amounts'
---@param key string|integer what the source's previous buffers are tracked by
---@param bufnr integer the buffer that was opened or saved
---@param root string the ledger root
---@param problems me.LedgerProblem[]
local function show(source, key, bufnr, root, problems)
    for _, buf in ipairs(shown[source][key] or {}) do
        if vim.api.nvim_buf_is_valid(buf) then
            vim.diagnostic.reset(ns[source], buf)
        end
    end
    ---@type table<integer, vim.Diagnostic[]>
    local by_buf = {}
    for _, p in ipairs(problems) do
        local buf, lnum, message = loaded_buf(p.file), p.lnum - 1, p.message
        local col = 0
        if buf then
            col = byte_col(buf, lnum, p.col)
        else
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
            col = col,
            message = message,
            severity = vim.diagnostic.severity.ERROR,
            source = source,
        })
    end
    shown[source][key] = vim.tbl_keys(by_buf)
    for buf, diagnostics in pairs(by_buf) do
        vim.diagnostic.set(ns[source], buf, diagnostics)
    end
end

---@param bufnr integer
---@return string? root directory holding the ledger's main.journal
M.root = function(bufnr)
    local name = vim.api.nvim_buf_get_name(bufnr)
    if name == '' then
        return
    end
    local found = vim.fs.find('main.journal', {
        upward = true,
        path = vim.fs.dirname(name),
        stop = vim.env.HOME,
    })[1]
    return found and vim.fs.dirname(found)
end

---@param output string
---@param code integer
---@return string
local function failure_message(output, code)
    output = vim.trim(output)
    if output ~= '' then
        return output
    end
    return code == 124 and 'timed out' or ('exited with code %d'):format(code)
end

---@param bufnr integer
---@param root string
local function check(bufnr, root)
    local name = vim.api.nvim_buf_get_name(bufnr)

    -- a new run with the same key replaces the previous one: hledger checks
    -- the whole ledger (key: root), the amounts script one file (key: buffer)
    ---@param key string
    ---@param cmd string[]
    ---@param on_done fun(result: vim.SystemCompleted, output: string)
    local function spawn(key, cmd, on_done)
        local generation = (generations[key] or 0) + 1
        generations[key] = generation
        if running[key] then
            pcall(running[key].kill, running[key], 'sigterm')
            running[key] = nil
        end
        local ok, obj = pcall(
            vim.system,
            cmd,
            { cwd = root, text = true, timeout = TIMEOUT_MS, stdin = false },
            vim.schedule_wrap(function(result)
                if
                    generations[key] == generation
                    and vim.api.nvim_buf_is_valid(bufnr)
                then
                    on_done(
                        result,
                        (result.stderr or '') .. (result.stdout or '')
                    )
                end
            end)
        )
        if ok then
            running[key] = obj
        else
            vim.notify('ledger: ' .. obj, vim.log.levels.WARN)
        end
    end

    spawn('hledger:' .. root, {
        'hledger',
        '-f',
        vim.fs.joinpath(root, 'main.journal'),
        'check',
        '--strict',
    }, function(result, output)
        local problems = {}
        if result.code ~= 0 then
            problems[1] = parse_hledger(output)
                or {
                    file = name,
                    lnum = 1,
                    col = 1,
                    message = failure_message(output, result.code),
                }
        end
        show('hledger', root, bufnr, root, problems)
    end)

    local script = vim.fs.joinpath(root, 'scripts', 'check-amounts.sh')
    if
        vim.fn.filereadable(script) == 1
        and vim.fn.executable('bash') == 1
        and require('me.trust').dir(root)
    then
        spawn(
            'amounts:' .. bufnr,
            { 'bash', script, name },
            function(result, output)
                local problems = {}
                if result.code ~= 0 then
                    problems = parse_amounts(output, root)
                    if #problems == 0 then
                        problems[1] = {
                            file = name,
                            lnum = 1,
                            col = 1,
                            message = failure_message(output, result.code),
                        }
                    end
                end
                show('amounts', bufnr, bufnr, root, problems)
            end
        )
    end
end

---@param bufnr integer
---@param root string directory holding the ledger's main.journal
M.attach = function(bufnr, root)
    if vim.fn.executable('hledger') ~= 1 then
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

M._parse_hledger = parse_hledger
M._parse_amounts = parse_amounts
M._failure_message = failure_message

return M
