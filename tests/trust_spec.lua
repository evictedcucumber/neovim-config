-- nvim --clean --headless -l tests/trust_spec.lua
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
package.path = root .. '/lua/?.lua;' .. package.path

local base = vim.fs.normalize(vim.fn.tempname())
for _, dir in ipairs({ 'repo/.git', 'repo/sub', 'out/inner' }) do
    vim.fn.mkdir(vim.fs.joinpath(base, dir), 'p')
end
for _, file in ipairs({ 'repo/sub/a.lua', 'out/pyproject.toml' }) do
    vim.fn.writefile({}, vim.fs.joinpath(base, file))
end

local asked = {}
---@diagnostic disable-next-line: duplicate-set-field
vim.secure.read = function(path)
    table.insert(asked, path)
    return vim.endswith(path, '/repo') or nil
end

local trust = require('me.trust')

---@param file string
---@param markers string[]
---@return string?
local function lsp_root(file, markers)
    vim.cmd.edit(vim.fs.joinpath(base, file))
    local got
    trust.lsp_root(markers)(0, function(dir)
        got = dir
    end)
    return got
end

-- trust is decided by the git root, not the file's directory
assert(lsp_root('repo/sub/a.lua', { '.luarc.json', '.git' }) == base .. '/repo')
assert(asked[#asked] == base .. '/repo')

-- a marker root above the file's directory is what must be trusted
assert(lsp_root('out/inner/b.py', { 'pyproject.toml' }) == nil)
assert(asked[#asked] == base .. '/out')

-- answers are cached for the session
local n = #asked
assert(trust.dir(base .. '/out') == false and #asked == n)

assert(trust.buf(vim.api.nvim_create_buf(false, true)) == false)

vim.fn.delete(base, 'rf')
print('ok')
