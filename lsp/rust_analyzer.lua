---Whether `path` is the source of a dependency or the standard library.
---@param path string
---@return boolean
local function is_dependency(path)
    local cargo_home = vim.fs.normalize(vim.env.CARGO_HOME or "~/.cargo")
    return vim.fs.relpath(cargo_home, path) ~= nil
        or path:find("/rustlib/src/", 1, true) ~= nil
end

---Ask to trust the repo holding `dir`, as rust-analyzer can run its build
---scripts and macros.
---@param dir string
---@return boolean
local function is_trusted(dir)
    return vim.secure.read(vim.fs.root(dir, ".git") or dir) ~= nil
end

---@type vim.lsp.Config
return {
    cmd = { "rust-analyzer" },
    filetypes = { "rust" },
    root_dir = function(bufnr, on_dir)
        local clients = vim.lsp.get_clients({ name = "rust_analyzer" })
        if #clients > 0 and is_dependency(vim.api.nvim_buf_get_name(bufnr)) then
            on_dir(clients[#clients].root_dir)
            return
        end

        local crate = vim.fs.root(bufnr, { "Cargo.toml", ".git" })
        if not crate then
            on_dir()
            return
        end
        -- Ask before running cargo too, as it reads the project's config.
        if not is_trusted(crate) then
            return
        end
        if vim.fn.executable("cargo") == 0 then
            on_dir(crate)
            return
        end
        vim.system(
            {
                "cargo",
                "locate-project",
                "--workspace",
                "--message-format=plain",
            },
            { cwd = crate, text = true, timeout = 10000 },
            vim.schedule_wrap(function(result)
                local manifest = vim.trim(result.stdout or "")
                local root = crate
                if result.code == 0 and manifest ~= "" then
                    root = vim.fs.dirname(vim.fs.normalize(manifest))
                end
                -- The workspace can be outside the crate's own repo.
                if is_trusted(root) then
                    on_dir(root)
                end
            end)
        )
    end,
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
}
