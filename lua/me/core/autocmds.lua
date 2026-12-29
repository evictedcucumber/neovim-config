local no_cursor_filetypes = { "gitcommit", "gitrebase" }
vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("me_last_cursor", { clear = true }),
    callback = function(ev)
        local ft = vim.bo[ev.buf].filetype
        if vim.tbl_contains(no_cursor_filetypes, ft) then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(ev.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Treesitter and LSP skip buffers with this flag.
vim.api.nvim_create_autocmd("BufReadPre", {
    group = vim.api.nvim_create_augroup("me_large_file", { clear = true }),
    callback = function(ev)
        local stat = vim.uv.fs_stat(ev.match)
        vim.b[ev.buf].large_file = stat ~= nil and stat.size > 1024 * 1024
    end,
})

vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
    group = vim.api.nvim_create_augroup("me_highlight_op", { clear = true }),
    callback = function()
        vim.hl.hl_op({ timeout = 200 })
    end,
})

local secret_dirs = { "/tmp", "/var/tmp", "/dev/shm", "/run/user" }
local function in_secret_dir(path)
    for _, dir in ipairs(secret_dirs) do
        if path == dir or vim.startswith(path, dir .. "/") then
            return true
        end
    end
    return false
end
local tmpdir = vim.env.TMPDIR and vim.fs.normalize(vim.env.TMPDIR)
if tmpdir and tmpdir ~= "" and not in_secret_dir(tmpdir) then
    table.insert(secret_dirs, tmpdir)
end

local secret_patterns = {
    "*.gpg",
    "*.asc",
    "*.age",
    "*.pem",
    "*.key",
    "*.p12",
    "*.pfx",
    "*.env",
    ".env.*",
    ".envrc",
    "*.tfstate",
    "*.tfstate.*",
    ".git-credentials",
    ".netrc",
    ".npmrc",
    ".pgpass",
    ".pypirc",
    "*/.aws/*",
    "*/.azure/*",
    "*/.cargo/credentials*",
    "*/.claude/.credentials.json",
    "*/.config/age/*",
    "*/.config/gcloud/*",
    "*/.config/gh/hosts.yml",
    "*/.config/sops/*",
    "*/.docker/config.json",
    "*/.gnupg/*",
    "*/.kube/*",
    "*/.ssh/*",
    "*/.terraform.d/credentials.tfrc.json",
}
local shada_skip = {}
for _, dir in ipairs(secret_dirs) do
    table.insert(secret_patterns, dir .. "/*")
    table.insert(shada_skip, "r" .. dir .. "/")
end

vim.opt.backupskip:append(secret_patterns)

vim.o.shada = table.concat(
    vim.list_extend({ "!", "'100", "<50", "s10", "h" }, shada_skip),
    ","
)

vim.api.nvim_create_autocmd({
    "BufReadPre",
    "BufNewFile",
    "BufFilePost",
    "BufWritePre",
    "FileReadPre",
    "FileWritePre",
    "FileAppendPre",
}, {
    group = vim.api.nvim_create_augroup("me_secret_files", { clear = true }),
    pattern = secret_patterns,
    callback = function(ev)
        vim.bo[ev.buf].undofile = false
        vim.bo[ev.buf].swapfile = false
        -- ShaDa is global, so save nothing more this session. Zero limits in
        -- 'shada' would also erase the history that is already saved.
        vim.o.shadafile = "NONE"
    end,
})
