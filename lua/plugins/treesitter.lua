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

-- Install one parser at a time: nvim-treesitter blocks the editor when two
-- installs need the same parser, including a shared dependency.
local install_queue = {}
local on_installed = {} ---@type table<string, fun()[]|false>

local function install_next()
    local lang = install_queue[1]
    if not lang then
        return
    end
    ts.install(lang):await(vim.schedule_wrap(function()
        table.remove(install_queue, 1)
        local callbacks = on_installed[lang] or {}
        -- Don't retry a failed install until Neovim restarts.
        on_installed[lang] = false
        install_next()
        for _, callback in ipairs(callbacks) do
            callback()
        end
    end))
end

---@param lang string
---@param callback fun()
local function install(lang, callback)
    if on_installed[lang] then
        table.insert(on_installed[lang], callback)
    elseif on_installed[lang] == nil then
        on_installed[lang] = { callback }
        table.insert(install_queue, lang)
        if #install_queue == 1 then
            install_next()
        end
    end
end

vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    callback = function(ev)
        if vim.b[ev.buf].large_file then
            -- Some of Neovim's own ftplugins start Treesitter.
            vim.treesitter.stop(ev.buf)
            for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
                vim.wo[win][0].foldexpr = "0"
            end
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
                    vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
                end
                -- The async install can finish while the buffer is hidden.
                if #wins == 0 then
                    vim.api.nvim_create_autocmd("BufWinEnter", {
                        buf = ev.buf,
                        once = true,
                        callback = function()
                            vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
                        end,
                    })
                end
                if vim.treesitter.query.get(lang, "indents") then
                    vim.bo[ev.buf].indentexpr =
                        'v:lua.require"nvim-treesitter".indentexpr()'
                end
            end
        end

        if vim.list_contains(ts.get_installed(), lang) then
            start()
        elseif has_cli and vim.list_contains(available, lang) then
            install(lang, start)
        end
    end,
})
