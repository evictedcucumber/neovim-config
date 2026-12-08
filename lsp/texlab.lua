---@brief
---
--- https://github.com/latex-lsp/texlab
---
--- Builds are run by lua/me/latex.lua (plain `latexmk`), not texlab's build command.

---@type vim.lsp.Config
return {
    cmd = { 'texlab' },
    filetypes = { 'tex', 'plaintex', 'bib' },
    root_markers = {
        '.latexmkrc',
        'latexmkrc',
        '.texlabroot',
        'texlabroot',
        'Tectonic.toml',
        '.git',
    },
    settings = {
        texlab = {
            -- formatting is conform's job (tex-fmt via treefmt)
            latexFormatter = 'none',
            bibtexFormatter = 'none',
            chktex = { onOpenAndSave = false, onEdit = false },
            diagnosticsDelay = 300,
        },
    },
}
