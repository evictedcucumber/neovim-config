-- Markdown, PHP and other ftplugins also load this file.
if vim.bo.filetype == "html" and vim.fn.executable("prettier") == 1 then
    vim.bo.formatprg = "prettier --parser=html"
end
