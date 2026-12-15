local ts = require("nvim-treesitter")
local available = ts.get_available()
local augroup = vim.api.nvim_create_augroup("me_treesitter", { clear = true })

local has_cli = vim.fn.executable("tree-sitter") == 1
if not has_cli then
    vim.notify(
        "tree-sitter not found: parsers will not be installed",
        vim.log.levels.WARN
    )
end

vim.api.nvim_create_autocmd("UIEnter", {
    group = augroup,
    once = true,
    callback = function()
        ts.update()
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    callback = function(ev)
        if vim.b[ev.buf].large_file then
            return
        end
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then
            return
        end

        local function start()
            if
                vim.api.nvim_buf_is_valid(ev.buf)
                and pcall(vim.treesitter.start, ev.buf, lang)
            then
                local wins = vim.fn.win_findbuf(ev.buf)
                for _, win in ipairs(wins) do
                    vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                end
                -- The async install can finish while the buffer is hidden.
                if #wins == 0 then
                    vim.api.nvim_create_autocmd("BufWinEnter", {
                        buffer = ev.buf,
                        once = true,
                        callback = function()
                            vim.wo[0][0].foldexpr =
                                "v:lua.vim.treesitter.foldexpr()"
                        end,
                    })
                end
                vim.bo[ev.buf].indentexpr =
                    'v:lua.require"nvim-treesitter".indentexpr()'
            end
        end

        if vim.list_contains(ts.get_installed(), lang) then
            start()
        elseif has_cli and vim.list_contains(available, lang) then
            ts.install(lang):await(vim.schedule_wrap(start))
        end
    end,
})
