-- line numbers
vim.o.number = true
vim.o.relativenumber = true

-- cursor
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.sidescrolloff = 10
vim.o.wrap = false

-- visuals
vim.o.termguicolors = true
vim.o.signcolumn = 'yes'
vim.o.colorcolumn = '80'
vim.o.showmode = false
vim.o.laststatus = 3
vim.o.winborder = 'rounded'
vim.o.pumheight = 10
vim.o.redrawtime = 10000
vim.o.maxmempattern = 20000
vim.o.synmaxcol = 300
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- file handling
vim.o.writebackup = false
vim.o.swapfile = true -- keep swapfiles (in stdpath('state')/swap) for crash recovery
vim.o.undofile = true
vim.o.updatetime = 300
vim.o.timeoutlen = 500

-- diffing
vim.opt.diffopt:append('vertical')
vim.opt.diffopt:append('algorithm:patience')
vim.opt.diffopt:append('linematch:60')

-- completion
vim.o.completeopt = 'menuone,noinsert,noselect'

-- tabs
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.expandtab = true

-- indentation
vim.o.smartindent = true -- smart auto indenting (overridden by treesitter indentexpr)
vim.o.breakindent = false

-- grep
vim.o.grepprg = 'rg --vimgrep' -- ripgrep, respecting .gitignore (nvim's default adds `-uu`)

-- search
vim.o.ignorecase = true
vim.o.smartcase = true -- match exact case if starts with capital letter
vim.o.hlsearch = false
vim.o.inccommand = 'split'

-- behaviour
vim.o.mouse = ''
vim.o.wildmode = 'longest:full,full'
vim.o.wildignorecase = true
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.confirm = true -- shows confirm dialog on certain action failures

-- folding
vim.o.foldmethod = 'expr'
vim.o.foldlevel = 99 -- open all folds on startup
