local M = {}

--- The dracula palette as `{ name = hex }`, or nil until the colorscheme has
--- loaded (dracula/vim's autoload script sets `vim.g['dracula#palette']`).
---@return table<string, string>?
function M.palette()
    local p = vim.g['dracula#palette']
    if not p then
        return nil
    end
    -- entries are `{ hex, cterm }` pairs, so keep just the hex
    local palette = {}
    for k, v in pairs(p) do
        palette[k] = type(v) == 'table' and v[1] or v
    end
    return palette
end

return M
