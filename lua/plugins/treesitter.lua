local ts = require("nvim-treesitter")
local available = ts.get_available()

vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function()
        ts.update()
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("Treesitter", { clear = true }),
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then
            return
        end

        local function start()
            if
                vim.api.nvim_buf_is_valid(ev.buf)
                and pcall(vim.treesitter.start, ev.buf, lang)
            then
                for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
                    vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                end
                vim.bo[ev.buf].indentexpr =
                    'v:lua.require"nvim-treesitter".indentexpr()'
            end
        end

        if vim.list_contains(ts.get_installed(), lang) then
            start()
        elseif vim.list_contains(available, lang) then
            ts.install(lang):await(vim.schedule_wrap(start))
        end
    end,
})
