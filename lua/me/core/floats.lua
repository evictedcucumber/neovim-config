---@param buf integer
---@return integer win
local function open_centred_float(buf)
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.8)
    return vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
    })
end

---Return a function that shows `get_buf()` in a centred float, or hides the
---float if it is open.
---@param get_buf fun(): integer
---@param on_open? fun()
---@return fun()
local function float_toggle(get_buf, on_open)
    local win
    return function()
        if win and vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_hide(win)
            return
        end
        win = open_centred_float(get_buf())
        if on_open then
            on_open()
        end
    end
end

local scratch_buf
local toggle_scratch = float_toggle(function()
    if not (scratch_buf and vim.api.nvim_buf_is_valid(scratch_buf)) then
        scratch_buf = vim.api.nvim_create_buf(false, true)
        vim.bo[scratch_buf].filetype = "markdown"
    end
    return scratch_buf
end)

local term_buf
local toggle_term
toggle_term = float_toggle(function()
    if not (term_buf and vim.api.nvim_buf_is_valid(term_buf)) then
        term_buf = vim.api.nvim_create_buf(false, false)
    end
    return term_buf
end, function()
    if vim.bo.buftype ~= "terminal" then
        vim.fn.jobstart(vim.o.shell, { term = true })
        vim.keymap.set("t", "<C-q>", toggle_term, {
            buffer = true,
            desc = "Hide Terminal",
        })
    end
    vim.cmd.startinsert()
end)

vim.keymap.set(
    "n",
    "<leader>ts",
    toggle_scratch,
    { desc = "[T]oggle [S]cratch" }
)
vim.keymap.set("n", "<leader>tt", toggle_term, { desc = "[T]oggle [T]erminal" })
