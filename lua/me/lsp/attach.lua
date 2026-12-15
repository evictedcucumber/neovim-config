local lsp_augroup = vim.api.nvim_create_augroup("me_lsp", { clear = true })
local highlight_augroup =
    vim.api.nvim_create_augroup("me_lsp_highlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
    group = lsp_augroup,
    callback = function(ev)
        local bufnr = ev.buf
        local client_id = ev.data.client_id or 0
        local client = vim.lsp.get_client_by_id(client_id)
        if not client then
            return
        end

        local function opts(desc)
            ---@type vim.keymap.set.Opts
            return {
                buffer = bufnr,
                desc = desc,
                nowait = true,
                silent = true,
                noremap = true,
            }
        end

        vim.keymap.set("n", "grd", function()
            vim.diagnostic.open_float(nil, {
                focusable = false,
                scope = "cursor",
                close_events = { "BufLeave", "CursorMoved", "InsertEnter" },
            })
        end, opts("Show [D]iagnostic in Float"))
        vim.keymap.set("n", "grD", function()
            vim.diagnostic.setloclist()
        end, opts("Show all [D]iagnostics"))

        if client:supports_method("textDocument/inlayHint", bufnr) then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end

        if
            client:supports_method("textDocument/foldingRange", bufnr)
            and not vim.treesitter.highlighter.active[bufnr]
        then
            for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
                vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
            end
        end

        if client:supports_method("textDocument/documentHighlight", bufnr) then
            vim.api.nvim_clear_autocmds({
                group = highlight_augroup,
                buffer = bufnr,
            })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                group = highlight_augroup,
                buffer = bufnr,
                callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                group = highlight_augroup,
                buffer = bufnr,
                callback = vim.lsp.buf.clear_references,
            })
        end

        if client:supports_method("textDocument/completion", bufnr) then
            vim.lsp.completion.enable(
                true,
                client.id,
                bufnr,
                { autotrigger = true }
            )
        end
    end,
})

vim.api.nvim_create_autocmd("LspDetach", {
    group = lsp_augroup,
    callback = function(ev)
        for _, other in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
            if
                other.id ~= ev.data.client_id
                and other:supports_method(
                    "textDocument/documentHighlight",
                    ev.buf
                )
            then
                return
            end
        end
        vim.lsp.util.buf_clear_references(ev.buf)
        vim.api.nvim_clear_autocmds({
            group = highlight_augroup,
            buffer = ev.buf,
        })
    end,
})
