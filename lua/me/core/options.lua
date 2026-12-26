vim.o.number = true
vim.o.relativenumber = true

vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.scrolloffpad = 1
vim.o.sidescrolloff = 10
vim.o.wrap = false

vim.o.signcolumn = "yes"
vim.o.colorcolumn = "80"
vim.o.laststatus = 3
vim.o.winborder = "rounded"
vim.o.pumheight = 10
vim.o.redrawtime = 10000
vim.o.maxmempattern = 20000
vim.o.list = true
vim.opt.listchars = {
    tab = "» ",
    trail = "·",
    nbsp = "␣",
    extends = "›",
    precedes = "‹",
}

vim.o.modeline = false
vim.o.undofile = true
vim.o.updatetime = 300
vim.o.timeoutlen = 500

vim.opt.diffopt:remove("linematch:40")
vim.opt.diffopt:append({ "vertical", "algorithm:patience", "linematch:60" })

vim.o.autocomplete = true
vim.o.complete = "o,.,w"
vim.o.completeopt = "menuone,noinsert,noselect,popup,fuzzy"

vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = -1
vim.o.expandtab = true

if vim.fn.executable("rg") == 1 then
    vim.o.grepprg = "rg --vimgrep"
else
    vim.notify("rg not found: :grep uses grep", vim.log.levels.WARN)
end

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = false
vim.o.inccommand = "split"

vim.o.mouse = ""
vim.o.wildmode = "longest:full,full"
vim.o.wildignorecase = true
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.confirm = true
vim.o.jumpoptions = "clean,view"

vim.o.foldmethod = "expr"
vim.o.foldlevel = 99
vim.o.foldtext = ""

-- Without WSLg, Neovim finds no clipboard tool: it looks for clip and
-- powershell, but WSL only has clip.exe and powershell.exe.
if
    vim.fn.has("wsl") == 1
    and not vim.env.WAYLAND_DISPLAY
    and vim.fn.executable("win32yank.exe") == 0
    and vim.fn.executable("clip.exe") == 1
then
    local paste = {
        "powershell.exe",
        "-NoProfile",
        "-NoLogo",
        "-Command",
        '[Console]::Out.Write((Get-Clipboard -Raw).Replace("`r", ""))',
    }
    vim.g.clipboard = {
        name = "wsl-clip",
        copy = { ["+"] = "clip.exe", ["*"] = "clip.exe" },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end

-- No remote plugins use these, so skip loading them and their health warnings.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
