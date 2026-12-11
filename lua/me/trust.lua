-- Gate for anything that runs code a project ships (scripts, formatter and
-- build configs, language servers that load project settings). Trust is
-- asked once per directory with `vim.secure.read` and persisted in its trust
-- database (`:trust`, `:trust ++deny`, `:trust ++remove`).

local M = {}

---@type table<string, boolean> answers this session, so "ignore" asks once
local decided = {}

---@param dir string
---@return boolean
function M.dir(dir)
    if decided[dir] == nil then
        decided[dir] = vim.secure.read(dir) == true
    end
    return decided[dir]
end

--- The directory whose trust covers `bufnr`: its git root, else its directory.
--- A dotfiles repo at `$HOME` or `/` doesn't count as a project root.
---@param bufnr integer
---@return string?
local function project(bufnr)
    local name = vim.api.nvim_buf_get_name(bufnr)
    if name == '' then
        return nil
    end
    local git = vim.fs.root(bufnr, '.git')
    if git == vim.uv.os_homedir() or git == '/' then
        git = nil
    end
    return git or vim.fs.dirname(name)
end

---@param bufnr integer
---@return boolean
function M.buf(bufnr)
    local dir = project(bufnr)
    return dir ~= nil and M.dir(dir)
end

--- `root_dir` for `vim.lsp.config`: start the server only in trusted projects.
--- Servers load config from the marker root, so that root is what must be
--- trusted when it lies outside the project.
---@param markers (string|fun(name: string): boolean)[]
---@return fun(bufnr: integer, on_dir: fun(root?: string))
function M.lsp_root(markers)
    return function(bufnr, on_dir)
        local dir = project(bufnr)
        if not dir then
            return
        end
        local root = vim.fs.root(bufnr, markers) or dir
        if not vim.fs.relpath(dir, root) then
            dir = root
        end
        if M.dir(dir) then
            on_dir(root)
        end
    end
end

return M
