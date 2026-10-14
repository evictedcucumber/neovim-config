---@brief
---
--- https://github.com/latex-lsp/texlab
---
--- A completion engine built from scratch for (La)TeX.
---
--- Building is done by plugin/filetype/tex.lua (plain `latexmk` from the
--- project root, so the project's `.latexmkrc` decides everything) rather than
--- texlab's own build command; texlab still reads the resulting logs from the
--- aux directory it gets from `latexmk -dir-report-only`.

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
