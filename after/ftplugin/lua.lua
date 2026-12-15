vim.bo.formatprg = "stylua --search-parent-directories --stdin-filepath "
    .. vim.fn.shellescape(vim.api.nvim_buf_get_name(0), true)
    .. " -"
