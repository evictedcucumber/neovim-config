if vim.fn.executable("hledger-fmt") == 1 then
    vim.bo.formatprg = "hledger-fmt - --no-diff --exit-zero-on-changes"
end
