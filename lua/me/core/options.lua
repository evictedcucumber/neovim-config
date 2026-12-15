vim.o.number = true
vim.o.relativenumber = true

vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.sidescrolloff = 10
vim.o.wrap = false

vim.o.termguicolors = true
vim.o.signcolumn = "yes"
vim.o.colorcolumn = "80"
vim.o.showmode = false
vim.o.laststatus = 3
vim.o.winborder = "rounded"
vim.o.pumheight = 10
vim.o.redrawtime = 10000
vim.o.maxmempattern = 20000
vim.o.synmaxcol = 300
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.o.writebackup = false
vim.o.swapfile = true
vim.o.undofile = true
vim.o.updatetime = 300
vim.o.timeoutlen = 500

vim.opt.diffopt:append("vertical")
vim.opt.diffopt:append("algorithm:patience")
vim.opt.diffopt:append("linematch:60")

vim.o.autocomplete = true
vim.o.complete = "o,.,w"
vim.o.completeopt = "menuone,noinsert,noselect,popup,fuzzy"

vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.expandtab = true

vim.o.smartindent = true
vim.o.breakindent = false

vim.o.grepprg = "rg --vimgrep"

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

vim.o.foldmethod = "expr"
vim.o.foldlevel = 99
